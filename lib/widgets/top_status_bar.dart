import 'package:flutter/material.dart';
import '../core/game_manager.dart';
import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/widgets/app_badge.dart';
import '../core/widgets/app_button.dart';
import '../core/widgets/miraiku_logo.dart';

enum _TopStatType { streak, hearts, xp }

class TopStatusBar extends StatelessWidget {
  const TopStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color barBg = theme.scaffoldBackgroundColor;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color xpAccentColor =
        isDark ? AppColors.accentDark : AppColors.accentLight;

    return ValueListenableBuilder<String>(
      valueListenable: globalLanguage,
      builder: (context, _, _) {
        return Container(
          decoration: BoxDecoration(
            color: barBg,
            border: Border(
              bottom: BorderSide(
                color: borderColor.withValues(alpha: isDark ? 0.55 : 0.65),
                width: 1,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: AppSpacing.xxs),
                    child: MiraikuLogo(fontSize: 24.0),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Container(
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      border: Border.all(
                        color: borderColor.withValues(
                          alpha: isDark ? 0.95 : 0.9,
                        ),
                      ),
                      boxShadow: AppShadows.card(isDark),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Material(
                      type: MaterialType.transparency,
                      child: ValueListenableBuilder<int>(
                        valueListenable: globalStreak,
                        builder: (context, streak, _) {
                          return ValueListenableBuilder<int>(
                            valueListenable: globalHearts,
                            builder: (context, hearts, _) {
                              return ValueListenableBuilder<int>(
                                valueListenable: globalXP,
                                builder: (context, xp, _) {
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _StatCapsuleSegment(
                                        semanticLabel: AppLocalizations
                                            .topBarStreakSemantics(streak),
                                        icon:
                                            Icons.local_fire_department_rounded,
                                        iconColor: AppColors.streakFlame,
                                        iconSize: 19,
                                        valueText: '$streak',
                                        textColor: textColor,
                                        padding: const EdgeInsets.fromLTRB(
                                          AppSpacing.md,
                                          AppSpacing.xs,
                                          AppSpacing.sm + 2,
                                          AppSpacing.xs,
                                        ),
                                        onTap: () => _showStatPopup(
                                          context,
                                          _TopStatType.streak,
                                        ),
                                      ),
                                      _CapsuleDivider(color: borderColor),
                                      _StatCapsuleSegment(
                                        semanticLabel: AppLocalizations
                                            .topBarHeartsSemantics(
                                          hearts,
                                          GameManager.maxHearts,
                                        ),
                                        icon: Icons.favorite_rounded,
                                        iconColor: AppColors.heartCrimson,
                                        iconSize: 18,
                                        valueText: '$hearts',
                                        textColor: textColor,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm + 2,
                                          vertical: AppSpacing.xs,
                                        ),
                                        onTap: () => _showStatPopup(
                                          context,
                                          _TopStatType.hearts,
                                        ),
                                      ),
                                      _CapsuleDivider(color: borderColor),
                                      Semantics(
                                        button: true,
                                        label: AppLocalizations
                                            .topBarXpSemantics(xp),
                                        child: InkWell(
                                          onTap: () => _showStatPopup(
                                            context,
                                            _TopStatType.xp,
                                          ),
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              minHeight: 40,
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                AppSpacing.sm + 2,
                                                AppSpacing.xs,
                                                AppSpacing.md,
                                                AppSpacing.xs,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.bolt_rounded,
                                                    color: xpAccentColor,
                                                    size: 19,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  TweenAnimationBuilder<int>(
                                                    tween: IntTween(
                                                      begin: xp,
                                                      end: xp,
                                                    ),
                                                    duration: MediaQuery
                                                            .disableAnimationsOf(
                                                      context,
                                                    )
                                                        ? Duration.zero
                                                        : const Duration(
                                                            milliseconds: 400,
                                                          ),
                                                    curve: Curves.easeOutCubic,
                                                    builder: (
                                                      context,
                                                      animatedXp,
                                                      _,
                                                    ) {
                                                      return Text(
                                                        '$animatedXp',
                                                        style: AppTextStyles
                                                            .labelLarge
                                                            .copyWith(
                                                          color: textColor,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          fontFeatures: const [
                                                            FontFeature
                                                                .tabularFigures(),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showStatPopup(BuildContext context, _TopStatType type) {
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppLocalizations.topBarCloseSemantics(),
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, _) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: _TopStatPopupCard(type: type),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        if (disableAnimations) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _StatCapsuleSegment extends StatelessWidget {
  final String semanticLabel;
  final IconData icon;
  final Color iconColor;
  final double iconSize;
  final String valueText;
  final Color textColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback onTap;

  const _StatCapsuleSegment({
    required this.semanticLabel,
    required this.icon,
    required this.iconColor,
    required this.iconSize,
    required this.valueText,
    required this.textColor,
    required this.padding,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: iconColor, size: iconSize),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  valueText,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

class _CapsuleDivider extends StatelessWidget {
  final Color color;

  const _CapsuleDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 18,
      color: color.withValues(alpha: 0.85),
    );
  }
}

class _TopStatPopupCard extends StatefulWidget {
  final _TopStatType type;

  const _TopStatPopupCard({required this.type});

  @override
  State<_TopStatPopupCard> createState() => _TopStatPopupCardState();
}

class _TopStatPopupCardState extends State<_TopStatPopupCard> {
  static const int _heartCostXp = 150;
  bool _isConfirmingBuy = false;
  bool _isPurchasing = false;

  Future<void> _confirmHeartPurchase() async {
    if (_isPurchasing) return;
    setState(() => _isPurchasing = true);
    try {
      await GameManager.buyHeartWithXP();
    } finally {
      if (mounted) {
        setState(() {
          _isPurchasing = false;
          _isConfirmingBuy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color insetSurface = isDark
        ? AppColors.surfaceVariantDark
        : AppColors.backgroundLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
    final Color successColor =
        isDark ? AppColors.successDark : AppColors.successLight;
    final Color xpAccentColor =
        isDark ? AppColors.accentDark : AppColors.accentLight;

    final IconData headerIcon;
    final Color headerAccent;
    final String headerTitle;
    switch (widget.type) {
      case _TopStatType.streak:
        headerIcon = Icons.local_fire_department_rounded;
        headerAccent = AppColors.streakFlame;
        headerTitle = AppLocalizations.topBarStreakTitle();
      case _TopStatType.hearts:
        headerIcon = Icons.favorite_rounded;
        headerAccent = AppColors.heartCrimson;
        headerTitle = AppLocalizations.topBarHeartsTitle();
      case _TopStatType.xp:
        headerIcon = Icons.bolt_rounded;
        headerAccent = xpAccentColor;
        headerTitle = AppLocalizations.topBarXpTitle();
    }

    return Material(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
          border: Border.all(color: borderColor),
          boxShadow: AppShadows.card(isDark),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean Header: Tinted Icon Badge + Title + 48dp Close Button
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: headerAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(headerIcon, color: headerAccent, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      headerTitle,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: AppLocalizations.topBarCloseSemantics(),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: subTextColor,
                        size: 22,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: AppSpacing.minTapTarget,
                        minHeight: AppSpacing.minTapTarget,
                      ),
                      tooltip: AppLocalizations.topBarCloseSemantics(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              if (widget.type == _TopStatType.streak)
                _buildStreakBody(
                  insetSurface: insetSurface,
                  borderColor: borderColor,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  secondaryColor: secondaryColor,
                  xpAccentColor: xpAccentColor,
                ),
              if (widget.type == _TopStatType.hearts)
                _buildHeartsBody(
                  isDark: isDark,
                  insetSurface: insetSurface,
                  borderColor: borderColor,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  successColor: successColor,
                  xpAccentColor: xpAccentColor,
                ),
              if (widget.type == _TopStatType.xp)
                _buildXpBody(
                  insetSurface: insetSurface,
                  borderColor: borderColor,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  primaryColor: primaryColor,
                  successColor: successColor,
                  xpAccentColor: xpAccentColor,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakBody({
    required Color insetSurface,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color secondaryColor,
    required Color xpAccentColor,
  }) {
    return ValueListenableBuilder<int>(
      valueListenable: globalStreak,
      builder: (context, streak, _) {
        return ValueListenableBuilder<int>(
          valueListenable: globalStreakShields,
          builder: (context, shields, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Primary Stat Readout
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: insetSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: AppColors.streakFlame.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.topBarStreakDays(streak),
                        style: AppTextStyles.headlineLarge.copyWith(
                          fontSize: 28,
                          color: textColor,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        AppLocalizations.topBarStreakSubtitle(),
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: subTextColor,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Streak Shield (Omamori) Status Row
                _PopupInfoRow(
                  icon: Icons.shield_rounded,
                  accentColor: secondaryColor,
                  title: AppLocalizations.topBarStreakShieldTitle(),
                  trailingBadge: AppBadge(
                    label: '$shields / ${GameManager.maxStreakShields}',
                    color: secondaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 3,
                    ),
                  ),
                  body: AppLocalizations.topBarStreakShieldHint(),
                  textColor: textColor,
                  subTextColor: subTextColor,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Divider(height: 1, color: borderColor),
                ),

                // Daily Bonus Info Row
                _PopupInfoRow(
                  icon: Icons.card_giftcard_rounded,
                  accentColor: xpAccentColor,
                  title: AppLocalizations.topBarStreakBonusTitle(),
                  body: AppLocalizations.topBarStreakBonusHint(),
                  textColor: textColor,
                  subTextColor: subTextColor,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildHeartsBody({
    required bool isDark,
    required Color insetSurface,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color successColor,
    required Color xpAccentColor,
  }) {
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ValueListenableBuilder<int>(
      valueListenable: globalHearts,
      builder: (context, currentHearts, _) {
        return ValueListenableBuilder<int>(
          valueListenable: globalXP,
          builder: (context, currentXp, _) {
            final bool isFull = currentHearts >= GameManager.maxHearts;
            final bool hasEnoughXp = currentXp >= _heartCostXp;
            final bool canBuy = !isFull && hasEnoughXp;
            final bool showConfirm = _isConfirmingBuy && canBuy;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Visual 5-Heart Meter & Live Status Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: insetSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: AppColors.heartCrimson.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(GameManager.maxHearts, (index) {
                          final bool filled = index < currentHearts;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              filled
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: filled
                                  ? AppColors.heartCrimson
                                  : subTextColor.withValues(alpha: 0.4),
                              size: 28,
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xxs,
                        children: [
                          Text(
                            '$currentHearts / ${GameManager.maxHearts}',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: textColor,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (isFull)
                            AppBadge(
                              label: AppLocalizations.topBarHeartsStatusFull(),
                              icon: Icons.check_circle_rounded,
                              color: successColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 3,
                              ),
                            )
                          else
                            ValueListenableBuilder<String>(
                              valueListenable: globalTimerText,
                              builder: (context, timerText, _) {
                                return AppBadge(
                                  label: AppLocalizations
                                      .topBarHeartsNextRecovery(timerText),
                                  icon: Icons.schedule_rounded,
                                  color: AppColors.heartCrimson,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: 3,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppLocalizations.topBarHeartsRule(),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: subTextColor,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Inline 2-step Refill Action (Zero stacked dialogs)
                AnimatedSwitcher(
                  duration: disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: showConfirm
                      ? Container(
                          key: const ValueKey('confirm_buy_heart'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: insetSurface,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusLg),
                            border: Border.all(
                              color: xpAccentColor.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.topBarHeartsConfirmPrompt(
                                  _heartCostXp,
                                ),
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: textColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppLocalizations.topBarHeartsConfirmRemaining(
                                  currentXp - _heartCostXp,
                                ),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: subTextColor,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.1,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppButton(
                                      label:
                                          AppLocalizations.topBarCancelAction(),
                                      variant: AppButtonVariant.secondary,
                                      height: AppSpacing.minTapTarget,
                                      borderRadius: AppSpacing.radiusMd,
                                      borderColor: borderColor,
                                      foregroundColor: subTextColor,
                                      onPressed: _isPurchasing
                                          ? null
                                          : () => setState(
                                                () => _isConfirmingBuy = false,
                                              ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: AppButton(
                                      label: AppLocalizations
                                          .topBarHeartsConfirmAction(),
                                      height: AppSpacing.minTapTarget,
                                      borderRadius: AppSpacing.radiusMd,
                                      isLoading: _isPurchasing,
                                      onPressed: _confirmHeartPurchase,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      : AppButton(
                          key: const ValueKey('refill_heart_cta'),
                          label: isFull
                              ? AppLocalizations.topBarHeartsFullCta()
                              : (!hasEnoughXp
                                  ? AppLocalizations.topBarHeartsNeedXpCta(
                                      _heartCostXp,
                                    )
                                  : AppLocalizations.topBarHeartsRefillCta()),
                          height: AppSpacing.minTapTarget,
                          borderRadius: AppSpacing.radiusMd,
                          backgroundColor: canBuy
                              ? (isDark
                                  ? AppColors.bannerPrimaryDark
                                  : AppColors.primaryLight)
                              : null,
                          foregroundColor:
                              canBuy ? AppColors.onBannerPrimary : null,
                          onPressed: canBuy
                              ? () => setState(() => _isConfirmingBuy = true)
                              : null,
                          customChild: canBuy
                              ? FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.favorite_rounded,
                                        color: AppColors.onBannerPrimary,
                                        size: 18,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Text(
                                        AppLocalizations
                                            .topBarHeartsRefillCta(),
                                        style: AppTextStyles.labelLarge
                                            .copyWith(
                                          color: AppColors.onBannerPrimary,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.xs,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.onBannerPrimary
                                              .withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusPill,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.bolt_rounded,
                                              color: AppColors.onBannerPrimary,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              '$_heartCostXp XP',
                                              style: AppTextStyles.labelSmall
                                                  .copyWith(
                                                color:
                                                    AppColors.onBannerPrimary,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : null,
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildXpBody({
    required Color insetSurface,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required Color successColor,
    required Color xpAccentColor,
  }) {
    return ValueListenableBuilder<int>(
      valueListenable: globalXP,
      builder: (context, currentXp, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Primary XP Readout
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: insetSurface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(
                  color: xpAccentColor.withValues(alpha: 0.32),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.bolt_rounded, color: xpAccentColor, size: 30),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      '$currentXp XP',
                      style: AppTextStyles.headlineLarge.copyWith(
                        fontSize: 28,
                        color: textColor,
                        fontWeight: FontWeight.w900,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // How to earn
            _PopupInfoRow(
              icon: Icons.trending_up_rounded,
              accentColor: successColor,
              title: AppLocalizations.topBarXpEarnTitle(),
              body: AppLocalizations.topBarXpEarnBody(),
              textColor: textColor,
              subTextColor: subTextColor,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Divider(height: 1, color: borderColor),
            ),

            // What it unlocks
            _PopupInfoRow(
              icon: Icons.auto_awesome_rounded,
              accentColor: primaryColor,
              title: AppLocalizations.topBarXpUseTitle(),
              body: AppLocalizations.topBarXpUseBody(),
              textColor: textColor,
              subTextColor: subTextColor,
            ),
          ],
        );
      },
    );
  }
}

class _PopupInfoRow extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final Widget? trailingBadge;
  final String body;
  final Color textColor;
  final Color subTextColor;

  const _PopupInfoRow({
    required this.icon,
    required this.accentColor,
    required this.title,
    this.trailingBadge,
    required this.body,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Icon(icon, color: accentColor, size: 18),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (trailingBadge != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    trailingBadge!,
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: subTextColor,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
