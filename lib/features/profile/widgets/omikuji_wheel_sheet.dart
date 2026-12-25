import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/game_manager.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/omikuji_models.dart';
import '../../../core/repository/omikuji_repository.dart';
import '../../../core/sound_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../login/widgets/japanese_auth_ornaments.dart';
import 'omikuji_wheel.dart';

/// Modal bottom sheet hosting the Daily Omikuji spinning wheel, odds info,
/// and server-authoritative spin sequence.
class OmikujiWheelSheet extends StatefulWidget {
  final OmikujiRepository? repository;
  final void Function(OmikujiClaimRecord record)? onResultReady;

  const OmikujiWheelSheet({
    super.key,
    this.repository,
    this.onResultReady,
  });

  /// Shows the Daily Omikuji wheel bottom sheet and returns the resulting
  /// [OmikujiClaimRecord] if a spin completed (or `null` if dismissed before spin).
  static Future<OmikujiClaimRecord?> show(
    BuildContext context, {
    OmikujiRepository? repository,
  }) {
    return showModalBottomSheet<OmikujiClaimRecord>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => OmikujiWheelSheet(
        repository: repository,
        onResultReady: (record) {
          if (sheetCtx.mounted) {
            Navigator.of(sheetCtx).pop(record);
          }
        },
      ),
    );
  }

  @override
  State<OmikujiWheelSheet> createState() => _OmikujiWheelSheetState();
}

class _OmikujiWheelSheetState extends State<OmikujiWheelSheet>
    with SingleTickerProviderStateMixin {
  late final OmikujiRepository _repo;
  late final AnimationController _spinController;
  Animation<double>? _rotationAnimation;

  final ValueNotifier<double> _rotationNotifier = ValueNotifier<double>(0.0);
  final ValueNotifier<int> _pointerTickNotifier = ValueNotifier<int>(0);
  double _currentRotationRad = 0.0;
  double _labelOrientationRad = 0.0;
  int? _winningSliceIndex;
  int _lastTickSliceIndex = 0;
  bool _isCallingServer = false;
  bool _isSpinning = false;
  bool _hasFinishedSpin = false;
  int? _pendingNewXp;
  bool _xpCommittedByCaller = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? OmikujiRepository.instance;
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
    _spinController.addListener(_onSpinTick);
  }

  @override
  void dispose() {
    _spinController.removeListener(_onSpinTick);
    _spinController.dispose();
    _rotationNotifier.dispose();
    _pointerTickNotifier.dispose();
    // Crash/dismiss safety: if user closed sheet mid-spin, ensure XP is committed
    if (!_xpCommittedByCaller && _pendingNewXp != null) {
      _repo.commitDisplayXp(_pendingNewXp!);
    }
    super.dispose();
  }

  void _onSpinTick() {
    final Animation<double>? anim = _rotationAnimation;
    if (anim == null) return;
    final double angle = anim.value;
    _currentRotationRad = angle;
    _rotationNotifier.value = angle;

    final int currentSlice = OmikujiWheelConfig.sliceIndexAtRotation(angle);
    if (currentSlice != _lastTickSliceIndex) {
      _lastTickSliceIndex = currentSlice;
      _pointerTickNotifier.value = _pointerTickNotifier.value + 1;
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _handleSpinPressed() async {
    if (_isCallingServer || _isSpinning || _hasFinishedSpin) return;

    final String lang = globalLanguage.value;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    setState(() {
      _isCallingServer = true;
    });

    final OmikujiClaimResult result = await _repo.claimDailyOmikuji(
      applyXpImmediately: false,
    );

    if (!mounted) return;

    if (!result.isSuccess || result.record == null) {
      setState(() {
        _isCallingServer = false;
      });
      _showFriendlyError(result.errorCode, lang);
      return;
    }

    final OmikujiClaimRecord record = result.record!;
    _pendingNewXp = record.newXp;

    // If server reports already claimed today (e.g., from another device),
    // do not replay the spin animation; inform the user and close cleanly.
    if (record.alreadyClaimed) {
      setState(() {
        _isCallingServer = false;
        _hasFinishedSpin = true;
      });
      _xpCommittedByCaller = true;
      _repo.commitDisplayXp(record.newXp);
      AppSnackbar.showWarning(
        context,
        AppLocalizations.omikujiAlreadyClaimedToday(lang),
        position: AppSnackbarPosition.bottom,
      );
      if (widget.onResultReady != null) {
        widget.onResultReady!(record);
      }
      return;
    }

    // Choose a slice matching the server-authoritative tier
    final math.Random rng = math.Random();
    final int targetSliceIndex = OmikujiWheelConfig.pickSliceIndexForTier(
      record.tier,
      random: rng,
    );

    // Respect reduce-motion: skip spin animation and show result immediately
    if (reduceMotion) {
      final double finalAngle = OmikujiWheelConfig.targetRotationRad(
        targetSliceIndex,
        fullSpins: 0,
        jitterFraction: 0.0,
      );
      _rotationNotifier.value = finalAngle;
      setState(() {
        _isCallingServer = false;
        _isSpinning = false;
        _hasFinishedSpin = true;
        _currentRotationRad = finalAngle;
        _labelOrientationRad = finalAngle;
        _winningSliceIndex = targetSliceIndex;
      });
      SoundManager.playSound(
        record.tier == OmikujiTier.daikichi ? 'victory.mp3' : 'benar.mp3',
      );
      _xpCommittedByCaller = true;
      widget.onResultReady?.call(record);
      return;
    }

    // Smooth 4-second easeOutCubic spin (5 full turns + exact landing slice)
    final double jitter = (rng.nextDouble() * 0.44) - 0.22; // safe within [-0.22, +0.22]
    final double targetAngle = OmikujiWheelConfig.targetRotationRad(
      targetSliceIndex,
      fullSpins: 5,
      jitterFraction: jitter,
    );

    _lastTickSliceIndex = OmikujiWheelConfig.sliceIndexAtRotation(
      _currentRotationRad,
    );
    _rotationAnimation = Tween<double>(
      begin: _currentRotationRad,
      end: targetAngle,
    ).animate(
      CurvedAnimation(
        parent: _spinController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Pre-orient labels for targetAngle once before spin starts so
    // OmikujiWheelPainter never repaints during the 4-second rotation
    // and every slice label rests right-side-up when the wheel stops.
    setState(() {
      _isCallingServer = false;
      _isSpinning = true;
      _labelOrientationRad = targetAngle;
      _winningSliceIndex = null;
    });

    _spinController.reset();
    await _spinController.forward();

    if (!mounted) return;

    _rotationNotifier.value = targetAngle;
    setState(() {
      _isSpinning = false;
      _hasFinishedSpin = true;
      _currentRotationRad = targetAngle;
      _winningSliceIndex = targetSliceIndex;
    });

    HapticFeedback.mediumImpact();
    SoundManager.playSound(
      record.tier == OmikujiTier.daikichi ? 'victory.mp3' : 'benar.mp3',
    );

    // Brief celebratory pause so user clearly sees the winning slice highlight
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    _xpCommittedByCaller = true;
    widget.onResultReady?.call(record);
  }

  void _showFriendlyError(OmikujiErrorCode? code, String lang) {
    final String message = switch (code) {
      OmikujiErrorCode.offline => AppLocalizations.omikujiErrorOffline(lang),
      OmikujiErrorCode.sessionExpired =>
        AppLocalizations.omikujiErrorSessionExpired(lang),
      OmikujiErrorCode.networkTimeout =>
        AppLocalizations.omikujiErrorNetwork(lang),
      OmikujiErrorCode.serverError ||
      OmikujiErrorCode.unknown ||
      OmikujiErrorCode.alreadyInProgress ||
      null =>
        AppLocalizations.omikujiErrorServer(lang),
    };

    AppSnackbar.showWarning(
      context,
      message,
      position: AppSnackbarPosition.bottom,
    );
  }

  void _showOddsDialog(String lang, bool isDark) {
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    final List<OmikujiTier> sortedTiers = List<OmikujiTier>.of(
      OmikujiTier.values,
    )..sort((a, b) => b.xpReward.compareTo(a.xpReward));

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
              border: Border.all(color: borderColor),
              boxShadow: AppShadows.dialog(isDark),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppLocalizations.omikujiOddsDialogTitle(lang),
                  style: AppTextStyles.titleLarge.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < sortedTiers.length; i++) ...[
                          _buildRewardRow(
                            tier: sortedTiers[i],
                            lang: lang,
                            isDark: isDark,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            borderColor: borderColor,
                          ),
                          if (i < sortedTiers.length - 1)
                            const SizedBox(height: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: Alignment.centerRight,
                  child: AppButton(
                    label: AppLocalizations.omikujiOddsCloseCta(lang),
                    variant: AppButtonVariant.secondary,
                    expand: false,
                    height: AppSpacing.minTapTarget,
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRewardRow({
    required OmikujiTier tier,
    required String lang,
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
    required Color borderColor,
  }) {
    final List<Color> sliceGrad = OmikujiTierVisuals.sliceGradientColors(tier);
    final Color sliceFg = OmikujiTierVisuals.sliceForeground(tier);
    final Color badgeAccent = OmikujiTierVisuals.badgeAccent(tier, isDark);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceVariantDark
            : AppColors.surfaceVariantLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: tier == OmikujiTier.daikichi
              ? badgeAccent.withValues(alpha: 0.55)
              : borderColor,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: sliceGrad,
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: sliceFg.withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              tier.kanji,
              style: AppTextStyles.titleMedium.copyWith(
                fontFamily: AppTextStyles.fontFamilyJP,
                color: sliceFg,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tier.reading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  AppLocalizations.omikujiTierMeaning(tier.code, lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: subTextColor,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '+${tier.xpReward} XP',
            style: AppTextStyles.titleMedium.copyWith(
              color: badgeAccent,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color sheetStartColor = isDark
        ? AppColors.omikujiSheetBgStartDark
        : AppColors.omikujiSheetBgStartLight;
    final Color sheetEndColor = isDark
        ? AppColors.omikujiSheetBgEndDark
        : AppColors.omikujiSheetBgEndLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color sakuraColor =
        isDark ? AppColors.omikujiSakuraDark : AppColors.omikujiSakuraLight;

    return ValueListenableBuilder<String>(
      valueListenable: globalLanguage,
      builder: (context, lang, _) {
        final Size screenSize = MediaQuery.sizeOf(context);
        final double wheelSize = math
            .min(screenSize.width - 72.0, screenSize.height * 0.42)
            .clamp(220.0, 310.0);
        final double glowDiameter = wheelSize * 1.18;

        return PopScope(
          canPop: !_isSpinning && !_isCallingServer,
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusXxl),
                ),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[sheetStartColor, sheetEndColor],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppSpacing.radiusXxl),
                    ),
                    border: Border(
                      top: BorderSide(color: borderColor),
                    ),
                    boxShadow: AppShadows.dialog(isDark),
                  ),
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      // Low-opacity traditional Seigaiha wave backdrop
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 260,
                        child: ExcludeSemantics(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: SeigaihaWavePainter(
                                waveColor: primaryColor.withValues(
                                  alpha: isDark ? 0.06 : 0.045,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      SingleChildScrollView(
                        padding: EdgeInsets.only(
                          left: AppSpacing.xl,
                          right: AppSpacing.xl,
                          top: AppSpacing.md,
                          bottom: MediaQuery.paddingOf(context).bottom +
                              AppSpacing.xl,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Drag handle
                            Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: borderColor,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),

                            // Header row: Short Title + Close icon button (48x48 tap target)
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    AppLocalizations.omikujiWheelTitle(lang),
                                    style:
                                        AppTextStyles.headlineMedium.copyWith(
                                      color: textColor,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: AppLocalizations.omikujiCloseSemantics(
                                    lang,
                                  ),
                                  child: SizedBox(
                                    width: AppSpacing.minTapTarget,
                                    height: AppSpacing.minTapTarget,
                                    child: IconButton(
                                      onPressed: (_isSpinning ||
                                              _isCallingServer)
                                          ? null
                                          : () => Navigator.of(context).pop(),
                                      icon: Icon(
                                        Icons.close_rounded,
                                        color: subTextColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: AppSpacing.lg),

                            // Soft radial glow + faint decorative 運 watermark behind the wheel
                            Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                ExcludeSemantics(
                                  child: IgnorePointer(
                                    child: Container(
                                      width: glowDiameter,
                                      height: glowDiameter,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: <Color>[
                                            AppColors.omikujiDaikichiEnd
                                                .withValues(
                                              alpha: isDark ? 0.22 : 0.24,
                                            ),
                                            sakuraColor.withValues(
                                              alpha: isDark ? 0.12 : 0.18,
                                            ),
                                            sheetEndColor.withValues(
                                              alpha: 0.0,
                                            ),
                                          ],
                                          stops: const <double>[0.0, 0.58, 1.0],
                                        ),
                                      ),
                                      child: Text(
                                        '運',
                                        style: AppTextStyles.displayLarge
                                            .copyWith(
                                          fontFamily:
                                              AppTextStyles.fontFamilyJP,
                                          fontSize: wheelSize * 0.92,
                                          fontWeight: FontWeight.w900,
                                          height: 1.0,
                                          color: primaryColor.withValues(
                                            alpha: isDark ? 0.055 : 0.045,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                // Spinning 8-slice Omikuji Wheel (center "PUTAR" / "SPIN" hub is the sole spin trigger)
                                OmikujiWheel(
                                  rotationRad: _currentRotationRad,
                                  rotationListenable: _rotationNotifier,
                                  labelOrientationRad: _labelOrientationRad,
                                  pointerTickListenable: _pointerTickNotifier,
                                  winningSliceIndex: _winningSliceIndex,
                                  size: wheelSize,
                                  isSpinning: _isSpinning,
                                  isLoading: _isCallingServer,
                                  isDisabled: _hasFinishedSpin,
                                  onSpinPressed: _handleSpinPressed,
                                  langCode: lang,
                                ),
                              ],
                            ),

                            const SizedBox(height: AppSpacing.md),

                            // Single small text link: "Info peluang" / "Odds"
                            AppButton(
                              label:
                                  AppLocalizations.omikujiOddsInfoButton(lang),
                              variant: AppButtonVariant.text,
                              icon: Icons.info_outline_rounded,
                              expand: false,
                              height: AppSpacing.minTapTarget,
                              onPressed: (_isSpinning || _isCallingServer)
                                  ? null
                                  : () => _showOddsDialog(lang, isDark),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
