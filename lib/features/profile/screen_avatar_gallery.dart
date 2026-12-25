import 'dart:async';
import 'dart:math' as math;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/models/avatar_item.dart';
import '../../core/repository/avatar_repository.dart';
import '../../core/sound_manager.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_badge.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/user_avatar.dart';

/// Full-screen Collectible Avatar Gallery (Core Drives 2, 3, 4, 6).
///
/// - Displays user's live XP balance in the header
/// - 2-column SliverGrid of 6 mascot avatars ordered from cheapest to rarest
/// - Supports free claim (`free1`), XP purchase (`premium1`–`premium5`),
///   large image preview, subtle tier accent styling, and "Use initials" reset
/// - Purchases & claims execute immediately on the server via [AvatarRepository];
///   selecting an owned avatar (or initials) returns the chosen `avatarId` to
///   `EditProfileScreen` so draft + Save Changes + unsaved-changes guard remain intact.
class AvatarGalleryScreen extends StatefulWidget {
  /// Currently selected (draft) avatar ID from EditProfileScreen (`null` = initials).
  final String? selectedAvatarId;

  /// Optional repository override for widget testing.
  final AvatarRepository? repository;

  /// Optional offline override for widget testing.
  final bool? isOfflineOverride;

  const AvatarGalleryScreen({
    super.key,
    this.selectedAvatarId,
    this.repository,
    this.isOfflineOverride,
  });

  @override
  State<AvatarGalleryScreen> createState() => _AvatarGalleryScreenState();
}

class _AvatarGalleryScreenState extends State<AvatarGalleryScreen> {
  late final AvatarRepository _repo;
  late List<AvatarItem> _catalog;
  String? _draftSelectedId;
  bool _isLoading = true;
  bool _isOffline = false;
  bool _isAllUnitsCompleted = false;
  String? _processingAvatarId;
  String? _justUnlockedAvatarId;
  bool _didPrecache = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AvatarRepository.instance;
    _catalog = _repo.currentCatalog;
    _draftSelectedId = widget.selectedAvatarId;
    _initConnectivity();
    _loadAvatars();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPrecache) {
      _didPrecache = true;
      _precacheGalleryAssets();
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  void _precacheGalleryAssets() {
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final int cachePx = (160 * dpr).round().clamp(160, 512);
    for (final item in _catalog) {
      if (item.assetPath.isEmpty) continue;
      unawaited(
        precacheImage(
          ResizeImage(
            AssetImage(item.assetPath),
            width: cachePx,
            height: cachePx,
          ),
          context,
        ).catchError((_) {}),
      );
    }
  }

  Future<void> _initConnectivity() async {
    if (widget.isOfflineOverride != null) {
      _isOffline = widget.isOfflineOverride!;
      return;
    }
    try {
      final results = await Connectivity().checkConnectivity();
      if (mounted) {
        setState(() {
          _isOffline = results.every((r) => r == ConnectivityResult.none);
        });
      }
      _connectivitySub = Connectivity().onConnectivityChanged.listen((res) {
        if (!mounted) return;
        final bool offlineNow = res.every((r) => r == ConnectivityResult.none);
        if (offlineNow != _isOffline) {
          setState(() => _isOffline = offlineNow);
          if (!offlineNow) {
            unawaited(_loadAvatars());
          }
        }
      });
    } catch (_) {
      // Headless / test environment without platform channel
    }
  }

  Future<void> _loadAvatars() async {
    final prefs = await SharedPreferences.getInstance();
    final bool allUnitsDone =
        AvatarRepository.hasCompletedAllLearningUnits(prefs);
    final state = await _repo.loadAvatarState(forceRefresh: true);
    if (!mounted) return;
    setState(() {
      _catalog = state.catalog;
      _isAllUnitsCompleted = allUnitsDone;
      _isLoading = false;
    });
  }

  void _selectAndReturn(String? avatarId) {
    if (_processingAvatarId != null) return;
    if (avatarId != null && !globalOwnedAvatarIds.value.contains(avatarId)) {
      AppSnackbar.showError(context, AppLocalizations.avatarErrorNotOwned());
      return;
    }
    SoundManager.playSound('benar.mp3');
    setState(() => _draftSelectedId = avatarId);
    Navigator.pop<Map<String, dynamic>>(context, {
      'changed': true,
      'avatarId': avatarId,
    });
  }

  Future<void> _handleClaimFree(AvatarItem item) async {
    if (_processingAvatarId != null || _isLoading) return;
    if (_isOffline) {
      AppSnackbar.showWarning(context, AppLocalizations.avatarErrorOffline());
      return;
    }

    setState(() => _processingAvatarId = item.id);
    final result = await _repo.acquireAvatar(item.id);
    if (!mounted) return;

    setState(() => _processingAvatarId = null);

    if (result.isSuccess) {
      SoundManager.playSound('benar.mp3');
      setState(() => _justUnlockedAvatarId = item.id);
      AppSnackbar.showSuccess(
        context,
        AppLocalizations.avatarClaimSuccessSnackbar(),
        position: AppSnackbarPosition.bottom,
      );
      await _showUnlockedPrompt(item, isFreeClaim: true);
    } else {
      _showAcquireError(result, item);
    }
  }

  Future<void> _handleBuyPressed(AvatarItem item) async {
    if (_processingAvatarId != null || _isLoading) return;
    if (_isOffline) {
      AppSnackbar.showWarning(context, AppLocalizations.avatarErrorOffline());
      return;
    }

    final int currentXp = globalXP.value;
    if (currentXp < item.priceXp) {
      AppSnackbar.showWarning(
        context,
        AppLocalizations.avatarErrorInsufficientXp(item.priceXp - currentXp),
      );
      return;
    }

    final bool confirmed = await _showPurchaseConfirmationDialog(
      item: item,
      remainingXp: currentXp - item.priceXp,
    );
    if (!confirmed || !mounted) return;

    setState(() => _processingAvatarId = item.id);
    final result = await _repo.acquireAvatar(item.id);
    if (!mounted) return;

    setState(() => _processingAvatarId = null);

    if (result.isSuccess) {
      SoundManager.playSound('victory.mp3');
      setState(() => _justUnlockedAvatarId = item.id);
      final String avatarName = item.localizedName(globalLanguage.value);
      AppSnackbar.showSuccess(
        context,
        AppLocalizations.avatarPurchaseSuccessSnackbar(avatarName),
        position: AppSnackbarPosition.bottom,
      );
      await _showUnlockedPrompt(item, isFreeClaim: false);
    } else {
      _showAcquireError(result, item);
    }
  }

  void _showAcquireError(AvatarAcquireResult result, AvatarItem item) {
    if (result.errorCode == AvatarErrorCode.insufficientXp) {
      final int required = result.requiredXp ?? item.priceXp;
      final int available = result.availableXp ?? globalXP.value;
      final int diff = math.max(1, required - available);
      AppSnackbar.showWarning(
        context,
        AppLocalizations.avatarErrorInsufficientXp(diff),
      );
      return;
    }

    if (result.errorCode == AvatarErrorCode.miraiAchievementRequired) {
      AppSnackbar.showWarning(
        context,
        AppLocalizations.avatarErrorMiraiNotCompleted(),
      );
      return;
    }

    if (result.errorCode == AvatarErrorCode.alreadyOwned) {
      AppSnackbar.showWarning(
        context,
        AppLocalizations.avatarErrorAlreadyOwned(),
      );
      return;
    }

    if (result.errorCode == AvatarErrorCode.offline) {
      AppSnackbar.showWarning(
        context,
        AppLocalizations.avatarErrorOffline(),
      );
      return;
    }

    final String message = switch (result.errorCode) {
      AvatarErrorCode.notOwned => AppLocalizations.avatarErrorNotOwned(),
      AvatarErrorCode.sessionExpired =>
        AppLocalizations.avatarErrorSessionExpired(),
      AvatarErrorCode.devSessionUnavailable =>
        AppLocalizations.avatarErrorDevSession(),
      AvatarErrorCode.network => AppLocalizations.avatarErrorNetwork(),
      AvatarErrorCode.serverError => AppLocalizations.avatarErrorServer(),
      _ => AppLocalizations.avatarErrorGeneric(),
    };
    AppSnackbar.showError(
      context,
      message,
      position: AppSnackbarPosition.bottom,
    );
  }

  Future<bool> _showPurchaseConfirmationDialog({
    required AvatarItem item,
    required int remainingXp,
  }) async {
    final bool isDark = globalDarkMode.value;
    final String lang = globalLanguage.value;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color accentColor =
        isDark ? AppColors.accentDark : AppColors.accentLight;
    final Color accentBg = isDark
        ? AppColors.accentContainerDark
        : AppColors.accentContainerLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    final String avatarName = item.localizedName(lang);

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        titlePadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
          0,
        ),
        contentPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        title: Column(
          children: [
            Icon(
              Icons.shopping_cart_rounded,
              color: primaryColor,
              size: 38,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '本当ですか?',
              style: AppTextStyles.labelSmall.copyWith(
                fontFamily: AppTextStyles.fontFamilyJP,
                color: primaryColor,
                letterSpacing: 2,
              ),
            ),
            Text(
              AppLocalizations.avatarConfirmTitle(lang),
              style: AppTextStyles.headlineMedium.copyWith(
                color: textColor,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UserAvatar(
              avatarId: item.id,
              assetPathOverride: item.assetPath,
              displayName: avatarName,
              isDark: isDark,
              size: 96,
              borderColor: _tierAccentColor(item.tier, isDark),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppLocalizations.avatarConfirmBuyBody(
                avatarName,
                item.priceXp,
                lang,
              ),
              textAlign: TextAlign.center,
              style: AppTextStyles.titleMedium.copyWith(
                color: textColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: accentBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt_rounded, size: 16, color: accentColor),
                  const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    child: Text(
                      AppLocalizations.avatarConfirmRemainingXp(
                        remainingXp,
                        lang,
                      ),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: textColor,
                        letterSpacing: 0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: AppLocalizations.avatarConfirmCancelCta(lang),
                  variant: AppButtonVariant.secondary,
                  height: AppSpacing.minTapTarget,
                  borderRadius: AppSpacing.radiusMd,
                  borderColor: borderColor,
                  foregroundColor: subTextColor,
                  onPressed: () => Navigator.pop(dialogContext, false),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: AppLocalizations.avatarConfirmSureCta(lang),
                  height: AppSpacing.minTapTarget,
                  borderRadius: AppSpacing.radiusMd,
                  onPressed: () => Navigator.pop(dialogContext, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return result == true;
  }

  Future<void> _showUnlockedPrompt(
    AvatarItem item, {
    required bool isFreeClaim,
  }) async {
    final bool isDark = globalDarkMode.value;
    final String lang = globalLanguage.value;
    final String avatarName = item.localizedName(lang);
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color tierColor = _tierAccentColor(item.tier, isDark);

    final bool? useNow = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.xs),
            _SparkleCelebrationAvatar(
              assetPath: item.assetPath,
              accentColor: tierColor,
              size: 112,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppLocalizations.avatarPurchaseSuccessTitle(lang),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium.copyWith(color: textColor),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppLocalizations.avatarPurchaseSuccessBody(avatarName, lang),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: subTextColor),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.avatarLaterCta(lang),
                    variant: AppButtonVariant.secondary,
                    height: AppSpacing.minTapTarget,
                    borderRadius: AppSpacing.radiusMd,
                    onPressed: () => Navigator.pop(dialogContext, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.avatarUseNowCta(lang),
                    height: AppSpacing.minTapTarget,
                    borderRadius: AppSpacing.radiusMd,
                    onPressed: () => Navigator.pop(dialogContext, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;
    if (useNow == true) {
      _selectAndReturn(item.id);
    }
  }

  Future<void> _showPreviewDialog(AvatarItem item) async {
    final bool isDark = globalDarkMode.value;
    final String lang = globalLanguage.value;
    final bool isOwned = globalOwnedAvatarIds.value.contains(item.id);
    final bool isSelected = _draftSelectedId == item.id;
    final int xp = globalXP.value;
    final int xpDiff = math.max(0, item.priceXp - xp);
    final bool canAfford = xp >= item.priceXp;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color tierColor = _tierAccentColor(item.tier, isDark);

    final String? action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl,
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.all(AppSpacing.xxl),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
            boxShadow: AppShadows.dialog(isDark),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tier pill (star/sparkle accent exclusively for Mirai tier; plain text for others)
              AppBadge(
                label: AppLocalizations.avatarTierLabel(item.tier.name, lang),
                backgroundColor: _tierBadgeBackground(item.tier, isDark),
                color: tierColor,
                icon: item.tier == AvatarTier.mirai
                    ? Icons.auto_awesome_rounded
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),

              // Large 1:1 preview using the unified EditProfileScreen avatar frame
              UserAvatar(
                avatarId: item.id,
                assetPathOverride: item.assetPath,
                displayName: item.localizedName(lang),
                isDark: isDark,
                size: 204,
                borderColor: tierColor,
                borderGradient: item.tier == AvatarTier.mirai
                    ? const LinearGradient(
                        colors: [
                          AppColors.primaryLight,
                          AppColors.streakFlame,
                          AppColors.accentDark,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),

              Text(
                item.localizedName(lang),
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineMedium.copyWith(color: textColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isSelected
                    ? AppLocalizations.avatarGalleryInUseLabel(lang)
                    : isOwned
                        ? AppLocalizations.avatarGalleryUseCta(lang)
                        : item.isMiraiAchievementReward
                            ? AppLocalizations
                                .avatarGalleryMiraiUnlockRequirement(lang)
                            : item.isFree
                                ? AppLocalizations.avatarGalleryFreeLabel(lang)
                                : '${item.priceXp} XP',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: subTextColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              if (isSelected)
                AppButton(
                  label: AppLocalizations.avatarGalleryInUseLabel(lang),
                  icon: Icons.check_circle_rounded,
                  height: AppSpacing.minTapTarget,
                  onPressed: null,
                )
              else if (isOwned)
                AppButton(
                  label: AppLocalizations.avatarGalleryUseCta(lang),
                  icon: Icons.check_rounded,
                  height: AppSpacing.minTapTarget,
                  onPressed: () => Navigator.pop(dialogContext, 'use'),
                )
              else if (item.isMiraiAchievementReward)
                AppButton(
                  label: _isAllUnitsCompleted
                      ? AppLocalizations.avatarGalleryClaimCta(lang)
                      : AppLocalizations.avatarGalleryMiraiLockedCta(lang),
                  icon: _isAllUnitsCompleted
                      ? Icons.emoji_events_rounded
                      : Icons.lock_outline_rounded,
                  height: AppSpacing.minTapTarget,
                  onPressed: (_isAllUnitsCompleted && !_isOffline)
                      ? () => Navigator.pop(dialogContext, 'claim')
                      : null,
                )
              else if (item.isFree)
                AppButton(
                  label: AppLocalizations.avatarGalleryClaimCta(lang),
                  icon: Icons.card_giftcard_rounded,
                  height: AppSpacing.minTapTarget,
                  onPressed: _isOffline
                      ? null
                      : () => Navigator.pop(dialogContext, 'claim'),
                )
              else if (canAfford)
                AppButton(
                  label: '${item.priceXp} XP',
                  icon: Icons.bolt_rounded,
                  height: AppSpacing.minTapTarget,
                  onPressed: _isOffline
                      ? null
                      : () => Navigator.pop(dialogContext, 'buy'),
                )
              else
                AppButton(
                  label: AppLocalizations.avatarGalleryNeedMoreXp(xpDiff, lang),
                  icon: Icons.lock_outline_rounded,
                  height: AppSpacing.minTapTarget,
                  onPressed: null,
                ),

              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: AppLocalizations.avatarGalleryCloseCta(lang),
                variant: AppButtonVariant.text,
                height: AppSpacing.minTapTarget,
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || action == null) return;
    if (action == 'use') {
      _selectAndReturn(item.id);
    } else if (action == 'claim') {
      await _handleClaimFree(item);
    } else if (action == 'buy') {
      await _handleBuyPressed(item);
    }
  }

  static Color _tierAccentColor(AvatarTier tier, bool isDark) {
    return switch (tier) {
      // Common: soft green (Matcha)
      AvatarTier.common =>
        isDark ? AppColors.successDark : AppColors.successLight,
      // Rare: indigo blue (Ai-iro)
      AvatarTier.rare =>
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight,
      // Epic: heritage purple (WCAG AA in both light and dark)
      AvatarTier.epic =>
        isDark ? AppColors.kanjiPurpleDark : AppColors.kanjiPurple,
      // Mirai: signature orange-gold (high-contrast ochre in light, Kin gold in dark)
      AvatarTier.mirai =>
        isDark ? AppColors.accentDark : AppColors.warningLight,
    };
  }

  static Color _tierBadgeBackground(AvatarTier tier, bool isDark) {
    return switch (tier) {
      AvatarTier.common => isDark
          ? AppColors.successContainerDark
          : AppColors.successContainerLight,
      AvatarTier.rare => isDark
          ? AppColors.secondaryContainerDark
          : AppColors.secondaryContainerLight,
      AvatarTier.epic =>
        (isDark ? AppColors.kanjiPurpleDark : AppColors.kanjiPurple)
            .withValues(alpha: isDark ? 0.18 : 0.12),
      AvatarTier.mirai => isDark
          ? AppColors.accentContainerDark
          : AppColors.accentContainerLight,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: globalDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<String>(
          valueListenable: globalLanguage,
          builder: (context, lang, _) {
            final Color bgColor =
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
            final Color textColor =
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
            final Color subTextColor = isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;
            final Color primaryColor =
                isDark ? AppColors.primaryDark : AppColors.primaryLight;
            final Color warningColor =
                isDark ? AppColors.warningDark : AppColors.warningLight;
            final Color warningBg = isDark
                ? AppColors.accentContainerDark
                : AppColors.accentContainerLight;
            final Color borderColor =
                isDark ? AppColors.borderDark : AppColors.borderLight;

            return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                backgroundColor: bgColor,
                elevation: 0,
                centerTitle: false,
                leading: Semantics(
                  button: true,
                  label: AppLocalizations.settingsBackSemantics(lang),
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: textColor,
                      size: 20,
                    ),
                    onPressed: _processingAvatarId != null
                        ? null
                        : () => Navigator.pop(context),
                  ),
                ),
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppLocalizations.avatarGalleryTitle(lang),
                    style: AppTextStyles.titleLarge.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.lg),
                    child: ValueListenableBuilder<int>(
                      valueListenable: globalXP,
                      builder: (context, xp, _) {
                        return _XpBalancePill(xp: xp, isDark: isDark);
                      },
                    ),
                  ),
                ],
              ),
              body: SafeArea(
                bottom: true,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: ValueListenableBuilder<int>(
                      valueListenable: globalXP,
                      builder: (context, currentXp, _) {
                        return ValueListenableBuilder<Set<String>>(
                          valueListenable: globalOwnedAvatarIds,
                          builder: (context, ownedIds, _) {
                            return CustomScrollView(
                              physics: const BouncingScrollPhysics(),
                              slivers: [
                                // Top info + "Use initials" option
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.xl,
                                    AppSpacing.sm,
                                    AppSpacing.xl,
                                    AppSpacing.md,
                                  ),
                                  sliver: SliverToBoxAdapter(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                AppLocalizations
                                                    .avatarGallerySubtitle(
                                                  lang,
                                                ),
                                                style: AppTextStyles.bodyMedium
                                                    .copyWith(
                                                  color: subTextColor,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                            _UseInitialsChip(
                                              isUsingInitials:
                                                  _draftSelectedId == null,
                                              isDark: isDark,
                                              lang: lang,
                                              borderColor: borderColor,
                                              primaryColor: primaryColor,
                                              textColor: textColor,
                                              subTextColor: subTextColor,
                                              onTap: _draftSelectedId == null
                                                  ? null
                                                  : () =>
                                                      _selectAndReturn(null),
                                            ),
                                          ],
                                        ),
                                        if (_isOffline) ...[
                                          const SizedBox(height: AppSpacing.md),
                                          Container(
                                            padding: const EdgeInsets.all(
                                              AppSpacing.md,
                                            ),
                                            decoration: BoxDecoration(
                                              color: warningBg,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppSpacing.radiusMd,
                                              ),
                                              border: Border.all(
                                                color: warningColor.withValues(
                                                  alpha: 0.4,
                                                ),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.wifi_off_rounded,
                                                  size: 18,
                                                  color: warningColor,
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    AppLocalizations
                                                        .avatarGalleryOfflineBanner(
                                                      lang,
                                                    ),
                                                    style: AppTextStyles
                                                        .labelMedium
                                                        .copyWith(
                                                      color: textColor,
                                                      letterSpacing: 0,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        if (_isLoading) ...[
                                          const SizedBox(height: AppSpacing.sm),
                                          LinearProgressIndicator(
                                            minHeight: 3,
                                            color: primaryColor,
                                            backgroundColor: borderColor,
                                            borderRadius: BorderRadius.circular(
                                              AppSpacing.radiusPill,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),

                                // 2-column Avatar Grid
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.xl,
                                    AppSpacing.xs,
                                    AppSpacing.xl,
                                    AppSpacing.xxxl,
                                  ),
                                  sliver: SliverGrid(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: AppSpacing.md,
                                      mainAxisSpacing: AppSpacing.md,
                                      childAspectRatio: 0.68,
                                    ),
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        final item = _catalog[index];
                                        final bool isOwned =
                                            ownedIds.contains(item.id);
                                        final bool isSelected =
                                            _draftSelectedId == item.id;
                                        final bool isBusy =
                                            _processingAvatarId == item.id;
                                        final bool anyBusy =
                                            _processingAvatarId != null;

                                        return _AvatarGridCard(
                                          item: item,
                                          isDark: isDark,
                                          lang: lang,
                                          currentXp: currentXp,
                                          isBalanceLoading: _isLoading,
                                          isAllUnitsCompleted:
                                              _isAllUnitsCompleted,
                                          isOwned: isOwned,
                                          isSelected: isSelected,
                                          isOffline: _isOffline,
                                          isBusy: isBusy,
                                          anyBusy: anyBusy || _isLoading,
                                          highlightUnlock:
                                              _justUnlockedAvatarId == item.id,
                                          tierColor: _tierAccentColor(
                                            item.tier,
                                            isDark,
                                          ),
                                          onPreview: () =>
                                              _showPreviewDialog(item),
                                          onClaim: () =>
                                              _handleClaimFree(item),
                                          onBuy: () => _handleBuyPressed(item),
                                          onUse: () =>
                                              _selectAndReturn(item.id),
                                        );
                                      },
                                      childCount: _catalog.length,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _XpBalancePill extends StatelessWidget {
  final int xp;
  final bool isDark;

  const _XpBalancePill({
    required this.xp,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final Color accentColor =
        isDark ? AppColors.accentDark : AppColors.accentLight;
    final Color accentBg = isDark
        ? AppColors.accentContainerDark
        : AppColors.accentContainerLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Semantics(
      label: '$xp XP',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: accentBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_rounded, size: 18, color: accentColor),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              '$xp XP',
              style: AppTextStyles.labelLarge.copyWith(
                color: textColor,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UseInitialsChip extends StatelessWidget {
  final bool isUsingInitials;
  final bool isDark;
  final String lang;
  final Color borderColor;
  final Color primaryColor;
  final Color textColor;
  final Color subTextColor;
  final VoidCallback? onTap;

  const _UseInitialsChip({
    required this.isUsingInitials,
    required this.isDark,
    required this.lang,
    required this.borderColor,
    required this.primaryColor,
    required this.textColor,
    required this.subTextColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color chipBg = isUsingInitials
        ? (isDark
            ? AppColors.primaryContainerDark
            : AppColors.primaryContainerLight)
        : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);

    return Semantics(
      button: true,
      selected: isUsingInitials,
      label: isUsingInitials
          ? AppLocalizations.avatarGalleryUsingInitials(lang)
          : AppLocalizations.avatarGalleryUseInitials(lang),
      child: Material(
        color: chipBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTapTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(
                color: isUsingInitials ? primaryColor : borderColor,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUsingInitials
                      ? Icons.check_circle_rounded
                      : Icons.text_fields_rounded,
                  size: 16,
                  color: isUsingInitials ? primaryColor : subTextColor,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  isUsingInitials
                      ? AppLocalizations.avatarGalleryUsingInitials(lang)
                      : AppLocalizations.avatarGalleryUseInitials(lang),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: isUsingInitials ? primaryColor : textColor,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarGridCard extends StatelessWidget {
  final AvatarItem item;
  final bool isDark;
  final String lang;
  final int currentXp;
  final bool isBalanceLoading;
  final bool isAllUnitsCompleted;
  final bool isOwned;
  final bool isSelected;
  final bool isOffline;
  final bool isBusy;
  final bool anyBusy;
  final bool highlightUnlock;
  final Color tierColor;
  final VoidCallback onPreview;
  final VoidCallback onClaim;
  final VoidCallback onBuy;
  final VoidCallback onUse;

  const _AvatarGridCard({
    required this.item,
    required this.isDark,
    required this.lang,
    required this.currentXp,
    required this.isBalanceLoading,
    required this.isAllUnitsCompleted,
    required this.isOwned,
    required this.isSelected,
    required this.isOffline,
    required this.isBusy,
    required this.anyBusy,
    required this.highlightUnlock,
    required this.tierColor,
    required this.onPreview,
    required this.onClaim,
    required this.onBuy,
    required this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color successColor =
        isDark ? AppColors.successDark : AppColors.successLight;

    final String name = item.localizedName(lang);
    final String tierText = AppLocalizations.avatarTierLabel(
      item.tier.name,
      lang,
    );
    final int xpDiff = math.max(0, item.priceXp - currentXp);
    final bool canAfford =
        item.isMiraiAchievementReward ? isAllUnitsCompleted : (currentXp >= item.priceXp);
    final bool isLocked = !isOwned && !item.isFree;

    final String statusSemantics = isSelected
        ? AppLocalizations.avatarGalleryInUseLabel(lang)
        : isOwned
            ? AppLocalizations.avatarGalleryUseCta(lang)
            : item.isMiraiAchievementReward
                ? (isAllUnitsCompleted
                    ? AppLocalizations.avatarGalleryClaimCta(lang)
                    : AppLocalizations.avatarGalleryMiraiLockedCta(lang))
                : item.isFree
                    ? AppLocalizations.avatarGalleryFreeLabel(lang)
                    : isBalanceLoading
                        ? AppLocalizations.avatarGalleryLoadingBalance(lang)
                        : canAfford
                            ? '${item.priceXp} XP'
                            : AppLocalizations.avatarGalleryNeedMoreXp(
                                xpDiff,
                                lang,
                              );

    final bool isMiraiTier = item.tier == AvatarTier.mirai;
    final Color badgeBg =
        _AvatarGalleryScreenState._tierBadgeBackground(item.tier, isDark);

    return Semantics(
      label: AppLocalizations.avatarCardSemantics(
        name,
        tierText,
        statusSemantics,
        lang,
      ),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        borderColor: isSelected
            ? primaryColor
            : (highlightUnlock
                ? successColor
                : (isMiraiTier
                    ? tierColor.withValues(alpha: 0.85)
                    : tierColor.withValues(alpha: 0.45))),
        borderWidth: isSelected || highlightUnlock
            ? 2.2
            : (isMiraiTier ? 1.8 : 1.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top subtle tier chip + status indicator
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      gradient: isMiraiTier
                          ? LinearGradient(
                              colors: isDark
                                  ? const [
                                      AppColors.primaryContainerDark,
                                      AppColors.accentContainerDark,
                                    ]
                                  : const [
                                      AppColors.primaryContainerLight,
                                      AppColors.accentContainerLight,
                                    ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isMiraiTier ? null : badgeBg,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusPill),
                      border: isMiraiTier
                          ? Border.all(
                              color: tierColor.withValues(alpha: 0.55),
                            )
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isMiraiTier) ...[
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 11,
                            color: tierColor,
                          ),
                          const SizedBox(width: 3),
                        ],
                        Flexible(
                          child: Text(
                            tierText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: tierColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: primaryColor,
                  )
                else if (item.isFree && !isOwned)
                  Text(
                    AppLocalizations.avatarGalleryFreeLabel(lang),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: successColor,
                      fontWeight: FontWeight.w900,
                    ),
                  )
                else if (isLocked)
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: subTextColor,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            // 1:1 Avatar Image (tap for large preview) — matches EditProfileScreen
            // border thickness (3px), inner padding (4px), and proportional radius.
            Expanded(
              child: Semantics(
                button: true,
                label: AppLocalizations.avatarPreviewSemantics(name, lang),
                child: GestureDetector(
                  onTap: onPreview,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final double side =
                              constraints.biggest.shortestSide.isFinite &&
                                      constraints.biggest.shortestSide > 0
                                  ? constraints.biggest.shortestSide
                                  : 120;
                          return UserAvatar(
                            avatarId: item.id,
                            assetPathOverride: item.assetPath,
                            displayName: name,
                            isDark: isDark,
                            size: side,
                            borderColor: tierColor,
                            borderGradient: isMiraiTier
                                ? const LinearGradient(
                                    colors: [
                                      AppColors.primaryLight,
                                      AppColors.streakFlame,
                                      AppColors.accentDark,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            dimmed: isLocked && !canAfford,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),

            // Avatar Display Name
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium.copyWith(
                color: textColor,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),

            // Action CTA (minimum 48dp height for accessibility)
            _buildActionButton(
              isOwned: isOwned,
              isSelected: isSelected,
              canAfford: canAfford,
              xpDiff: xpDiff,
              primaryColor: primaryColor,
              successColor: successColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required bool isOwned,
    required bool isSelected,
    required bool canAfford,
    required int xpDiff,
    required Color primaryColor,
    required Color successColor,
  }) {
    if (isSelected) {
      return AppButton(
        label: AppLocalizations.avatarGalleryInUseLabel(lang),
        icon: Icons.check_circle_rounded,
        variant: AppButtonVariant.secondary,
        height: AppSpacing.minTapTarget,
        borderRadius: AppSpacing.radiusMd,
        borderColor: primaryColor,
        foregroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        onPressed: null,
      );
    }

    if (isOwned) {
      return AppButton(
        label: AppLocalizations.avatarGalleryUseCta(lang),
        variant: AppButtonVariant.secondary,
        height: AppSpacing.minTapTarget,
        borderRadius: AppSpacing.radiusMd,
        borderColor: primaryColor,
        foregroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        onPressed: anyBusy ? null : onUse,
      );
    }

    if (item.isMiraiAchievementReward) {
      if (isAllUnitsCompleted) {
        return AppButton(
          label: AppLocalizations.avatarGalleryClaimCta(lang),
          icon: Icons.emoji_events_rounded,
          height: AppSpacing.minTapTarget,
          borderRadius: AppSpacing.radiusMd,
          backgroundColor: tierColor,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          isLoading: isBusy,
          onPressed: (anyBusy || isOffline) ? null : onClaim,
        );
      }

      final String miraiLockedText =
          AppLocalizations.avatarGalleryMiraiLockedCta(lang);
      return AppButton(
        label: miraiLockedText,
        height: AppSpacing.minTapTarget,
        borderRadius: AppSpacing.radiusMd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        customChild: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 14,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
              const SizedBox(width: 4),
              Text(
                miraiLockedText,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        onPressed: null,
      );
    }

    if (item.isFree) {
      return AppButton(
        label: AppLocalizations.avatarGalleryClaimCta(lang),
        icon: Icons.card_giftcard_rounded,
        height: AppSpacing.minTapTarget,
        borderRadius: AppSpacing.radiusMd,
        backgroundColor: successColor,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        isLoading: isBusy,
        onPressed: (anyBusy || isOffline) ? null : onClaim,
      );
    }

    if (isBalanceLoading) {
      return AppButton(
        label: '${item.priceXp} XP',
        icon: Icons.bolt_rounded,
        height: AppSpacing.minTapTarget,
        borderRadius: AppSpacing.radiusMd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        isLoading: true,
        onPressed: null,
      );
    }

    if (canAfford) {
      return AppButton(
        label: '${item.priceXp} XP',
        icon: Icons.bolt_rounded,
        height: AppSpacing.minTapTarget,
        borderRadius: AppSpacing.radiusMd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        isLoading: isBusy,
        onPressed: (anyBusy || isOffline) ? null : onBuy,
      );
    }

    final String needText = AppLocalizations.avatarGalleryNeedMoreXp(
      xpDiff,
      lang,
    );
    return AppButton(
      label: needText,
      height: AppSpacing.minTapTarget,
      borderRadius: AppSpacing.radiusMd,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      customChild: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          needText,
          style: AppTextStyles.labelMedium.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
            letterSpacing: 0,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      onPressed: null,
    );
  }
}

/// Lightweight celebratory sparkle ring displayed upon unlocking an avatar.
/// Respects `MediaQuery.disableAnimationsOf(context)` (reduce motion).
class _SparkleCelebrationAvatar extends StatefulWidget {
  final String assetPath;
  final Color accentColor;
  final double size;

  const _SparkleCelebrationAvatar({
    required this.assetPath,
    required this.accentColor,
    required this.size,
  });

  @override
  State<_SparkleCelebrationAvatar> createState() =>
      _SparkleCelebrationAvatarState();
}

class _SparkleCelebrationAvatarState extends State<_SparkleCelebrationAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppSpacing.animSlow,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.value = 1.0;
    } else if (!_controller.isAnimating && _controller.value == 0.0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = globalDarkMode.value;
    final double ringOuterRadius = UserAvatar.computeOuterRadius(
      size: widget.size + 14,
      borderWidth: 3,
      innerPadding: 4,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double t = Curves.easeOutBack.transform(
          _controller.value.clamp(0.0, 1.0),
        );
        final double ringScale = 0.85 + (0.25 * _controller.value);
        final double ringOpacity = (1.0 - _controller.value).clamp(0.0, 1.0);

        return SizedBox(
          width: widget.size + 28,
          height: widget.size + 28,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (ringOpacity > 0.01)
                Transform.scale(
                  scale: ringScale,
                  child: Container(
                    width: widget.size + 14,
                    height: widget.size + 14,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(ringOuterRadius),
                      border: Border.all(
                        color: widget.accentColor.withValues(
                          alpha: 0.65 * ringOpacity,
                        ),
                        width: 3,
                      ),
                    ),
                  ),
                ),
              Transform.scale(scale: 0.85 + (0.15 * t), child: child),
              Positioned(
                top: 4,
                right: 6,
                child: Opacity(
                  opacity: _controller.value.clamp(0.0, 1.0),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 22,
                    color: widget.accentColor,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: UserAvatar(
        avatarId: null,
        assetPathOverride: widget.assetPath,
        displayName: 'Mochi',
        isDark: isDark,
        size: widget.size,
        borderColor: widget.accentColor,
      ),
    );
  }
}
