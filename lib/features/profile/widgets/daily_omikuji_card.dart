import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/omikuji_models.dart';
import '../../../core/repository/omikuji_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import 'omikuji_wheel.dart';

/// Daily Omikuji card displayed on the Profile tab.
///
/// - **Unclaimed state**: Two concise lines — small label `"Omikuji Harian"` /
///   `"Daily Omikuji"` and title `"Putar Roda"` / `"Spin the Wheel"`, dice icon,
///   and subtle shimmer border glow (disabled under reduce-motion).
/// - **Claimed state**: Dimmed border without shimmer, small label
///   `"Omikuji Harian"`, today's result title `"大吉 +100 XP"`, and a 1-second
///   tabular countdown `"Reset dalam HH:MM:SS"` / `"Resets in HH:MM:SS"` toward
///   `00:00 UTC` driven by the server's `server_now` clock offset. Automatically
///   reloads status from the server when the countdown reaches `00:00:00`.
class DailyOmikujiCard extends StatefulWidget {
  final OmikujiTodayStatus? status;
  final String langCode;
  final VoidCallback onSpinTap;
  final OmikujiRepository? repository;

  const DailyOmikujiCard({
    super.key,
    required this.status,
    required this.langCode,
    required this.onSpinTap,
    this.repository,
  });

  @override
  State<DailyOmikujiCard> createState() => _DailyOmikujiCardState();
}

class _DailyOmikujiCardState extends State<DailyOmikujiCard>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  AnimationController? _shimmerController;
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;
  bool _hasPlayedEntranceShimmer = false;
  bool _isRefreshingOnZero = false;

  OmikujiRepository get _repo =>
      widget.repository ?? OmikujiRepository.instance;

  bool get _isClaimed => widget.status?.claimed == true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _recomputeRemainingAndSyncTimer(triggerRefreshOnZero: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncShimmerState();
  }

  @override
  void didUpdateWidget(covariant DailyOmikujiCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool claimedChanged =
        oldWidget.status?.claimed != widget.status?.claimed;
    final bool dateChanged =
        oldWidget.status?.serverDate != widget.status?.serverDate ||
        oldWidget.status?.nextResetAt != widget.status?.nextResetAt;

    if (claimedChanged) {
      _hasPlayedEntranceShimmer = false;
      _isRefreshingOnZero = false;
      _syncShimmerState();
    }
    if (claimedChanged || dateChanged) {
      _recomputeRemainingAndSyncTimer(triggerRefreshOnZero: false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _recomputeRemainingAndSyncTimer(triggerRefreshOnZero: true);
    }
  }

  void _recomputeRemainingAndSyncTimer({required bool triggerRefreshOnZero}) {
    if (!_isClaimed) {
      _stopCountdownTimer();
      _remaining = Duration.zero;
      return;
    }

    final Duration nextRemaining = _repo.remainingUntilNextReset(
      status: widget.status,
    );
    _remaining = nextRemaining;

    if (nextRemaining <= Duration.zero) {
      _stopCountdownTimer();
      if (triggerRefreshOnZero) {
        _triggerAutoRefreshOnReset();
      }
      return;
    }

    _startCountdownTimerIfNeeded();
  }

  void _startCountdownTimerIfNeeded() {
    if (_countdownTimer != null && _countdownTimer!.isActive) return;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isClaimed) {
        _stopCountdownTimer();
        return;
      }

      final Duration nextRemaining = _repo.remainingUntilNextReset(
        status: widget.status,
      );
      if (nextRemaining.inSeconds != _remaining.inSeconds) {
        setState(() {
          _remaining = nextRemaining;
        });
      }

      if (nextRemaining <= Duration.zero) {
        _stopCountdownTimer();
        _triggerAutoRefreshOnReset();
      }
    });
  }

  void _stopCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  Future<void> _triggerAutoRefreshOnReset() async {
    if (_isRefreshingOnZero || !mounted) return;
    _isRefreshingOnZero = true;
    try {
      await _repo.loadTodayStatus(forceRefresh: true);
    } finally {
      if (mounted) {
        _isRefreshingOnZero = false;
      }
    }
  }

  void _syncShimmerState() {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final controller = _shimmerController;
    if (controller == null) return;

    if (!_isClaimed && !reduceMotion) {
      if (!_hasPlayedEntranceShimmer) {
        _hasPlayedEntranceShimmer = true;
        controller.forward(from: 0.0);
      }
    } else {
      if (controller.isAnimating) {
        controller.stop();
      }
      controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCountdownTimer();
    _shimmerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color accentColor =
        isDark ? AppColors.accentDark : AppColors.accentLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    final bool claimed = _isClaimed;
    final OmikujiTier? claimedTier = widget.status?.tier;
    final int claimedXp =
        widget.status?.xpAwarded ?? claimedTier?.xpReward ?? 0;

    final String titleText = AppLocalizations.omikujiCardTitle(widget.langCode);
    final String primaryLine = claimed && claimedTier != null
        ? '${claimedTier.kanji} +$claimedXp XP'
        : AppLocalizations.omikujiSpinTheWheelCta(widget.langCode);
    final String countdownLine = claimed
        ? AppLocalizations.omikujiResetsInCountdown(
            OmikujiRepository.formatCountdownHhMmSs(_remaining),
            widget.langCode,
          )
        : '';

    // Stable, concise accessibility label (does not change every second)
    final String semanticsLabel = claimed && claimedTier != null
        ? '$titleText. ${AppLocalizations.omikujiResultSemantics(claimedTier.kanji, claimedXp, widget.langCode)}. ${AppLocalizations.omikujiResetCountdownSemantics(widget.langCode)}'
        : '$titleText. $primaryLine';

    return Semantics(
      button: !claimed,
      enabled: !claimed,
      excludeSemantics: true,
      label: semanticsLabel,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _shimmerController!,
          builder: (context, child) {
            // Smooth 2-wave entrance sheen that settles into a warm accent-tinted border
            final double wave =
                0.5 - 0.5 * math.cos(_shimmerController!.value * 4.0 * math.pi);
            final double blend = _shimmerController!.isAnimating
                ? (0.25 + wave * 0.75)
                : 0.35;
            final Color activeBorder = claimed
                ? borderColor
                : Color.lerp(primaryColor, accentColor, blend) ?? primaryColor;

            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                boxShadow: claimed
                    ? null
                    : [
                        BoxShadow(
                          color: activeBorder.withValues(alpha: 0.16),
                          blurRadius: 12,
                          spreadRadius: 0.5,
                        ),
                      ],
              ),
              child: AppCard(
                onTap: claimed ? null : widget.onSpinTap,
                borderColor: activeBorder,
                borderWidth: claimed ? 1.5 : 2.2,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: child!,
              ),
            );
          },
          child: Opacity(
            opacity: claimed ? 0.78 : 1.0,
            child: Row(
              children: [
                // Left Icon Badge
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (claimed && claimedTier != null
                            ? OmikujiTierVisuals.badgeAccent(
                                claimedTier,
                                isDark,
                              )
                            : (claimed ? subTextColor : primaryColor))
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                  child: claimed && claimedTier != null
                      ? Text(
                          claimedTier.kanji,
                          style: AppTextStyles.titleLarge.copyWith(
                            fontFamily: AppTextStyles.fontFamilyJP,
                            color: OmikujiTierVisuals.badgeAccent(
                              claimedTier,
                              isDark,
                            ),
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : Icon(
                          claimed
                              ? Icons.check_circle_rounded
                              : Icons.casino_rounded,
                          color: claimed ? subTextColor : primaryColor,
                          size: 30,
                        ),
                ),
                const SizedBox(width: AppSpacing.md),

                // Center Text Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titleText,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: subTextColor,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              primaryLine,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontFamily: claimed
                                    ? AppTextStyles.fontFamilyJP
                                    : AppTextStyles.fontFamilyUI,
                                color: textColor,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          if (!claimed) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.starGold,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.auto_awesome_rounded,
                                color: AppColors.textPrimaryLight,
                                size: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (claimed) ...[
                        const SizedBox(height: 2),
                        Text(
                          countdownLine,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: subTextColor,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Right Affordance Indicator
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  claimed
                      ? Icons.check_circle_outline_rounded
                      : Icons.chevron_right_rounded,
                  color: claimed ? subTextColor : primaryColor,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
