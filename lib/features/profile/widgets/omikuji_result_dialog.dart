import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/game_manager.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/omikuji_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import 'omikuji_wheel.dart';

/// Result dialog displayed after the Daily Omikuji wheel lands on a slice.
///
/// Features:
/// - Large authentic Kanji (`大吉` / `中吉` / `小吉` / `末吉`), reading, and localized meaning
/// - Count-up XP animation (`+100 XP`, `+85 XP`, `+70 XP`, `+50 XP`) respecting reduce-motion
/// - Lightweight custom confetti burst ONLY for `大吉` (no external package)
/// - Full `Semantics` and WCAG AA contrast in Light & Dark modes
class OmikujiResultDialog extends StatefulWidget {
  final OmikujiClaimRecord record;

  const OmikujiResultDialog({
    super.key,
    required this.record,
  });

  static Future<void> show(
    BuildContext context, {
    required OmikujiClaimRecord record,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => OmikujiResultDialog(record: record),
    );
  }

  @override
  State<OmikujiResultDialog> createState() => _OmikujiResultDialogState();
}

class _OmikujiResultDialogState extends State<OmikujiResultDialog>
    with SingleTickerProviderStateMixin {
  AnimationController? _confettiController;
  late final List<_ConfettiParticle> _particles;

  bool get _isDaikichi => widget.record.tier == OmikujiTier.daikichi;

  @override
  void initState() {
    super.initState();
    _particles = _isDaikichi ? _generateParticles() : const <_ConfettiParticle>[];
    if (_isDaikichi) {
      _confettiController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2200),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_isDaikichi &&
        !reduceMotion &&
        _confettiController != null &&
        !_confettiController!.isAnimating &&
        _confettiController!.value == 0.0) {
      _confettiController!.forward();
    }
  }

  @override
  void dispose() {
    _confettiController?.dispose();
    super.dispose();
  }

  List<_ConfettiParticle> _generateParticles() {
    final math.Random rng = math.Random(42);
    const List<Color> palette = <Color>[
      AppColors.omikujiDaikichiStart,
      AppColors.omikujiDaikichiEnd,
      AppColors.omikujiChukichiBase,
      AppColors.omikujiShokichiBase,
      AppColors.omikujiSuekichiBase,
      AppColors.omikujiSakuraLight,
    ];
    return List<_ConfettiParticle>.generate(26, (i) {
      return _ConfettiParticle(
        startX: 0.15 + rng.nextDouble() * 0.70,
        driftX: (rng.nextDouble() - 0.5) * 0.36,
        speed: 0.65 + rng.nextDouble() * 0.55,
        size: 5.0 + rng.nextDouble() * 5.0,
        rotationSpeed: (rng.nextDouble() - 0.5) * 8.0,
        delay: rng.nextDouble() * 0.25,
        color: palette[i % palette.length],
        isCircle: i % 3 == 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    final OmikujiTier tier = widget.record.tier;
    final List<Color> sliceGrad = OmikujiTierVisuals.sliceGradientColors(tier);
    final Color sliceFg = OmikujiTierVisuals.sliceForeground(tier);
    final Color badgeAccent = OmikujiTierVisuals.badgeAccent(tier, isDark);

    return ValueListenableBuilder<String>(
      valueListenable: globalLanguage,
      builder: (context, lang, _) {
        final String meaning =
            AppLocalizations.omikujiTierMeaning(tier.code, lang);
        final String semanticsLabel = AppLocalizations.omikujiResultSemantics(
          tier.kanji,
          widget.record.xpAwarded,
          lang,
        );

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xl,
          ),
          child: Semantics(
            label: semanticsLabel,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXxl),
                        border: Border.all(
                          color: _isDaikichi ? badgeAccent : borderColor,
                          width: _isDaikichi ? 2.0 : 1.0,
                        ),
                        boxShadow: AppShadows.dialog(isDark),
                      ),
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          // Tier-colored header glow at the top of the card
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 188,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[
                                      sliceGrad.first.withValues(
                                        alpha: isDark ? 0.24 : 0.20,
                                      ),
                                      sliceGrad.last.withValues(
                                        alpha: isDark ? 0.10 : 0.08,
                                      ),
                                      surfaceColor.withValues(alpha: 0.0),
                                    ],
                                    stops: const <double>[0.0, 0.55, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.xxl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Subtitle header or Daikichi pill badge
                                if (_isDaikichi)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                      vertical: AppSpacing.xxs,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          badgeAccent.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPill,
                                      ),
                                      border: Border.all(
                                        color: badgeAccent.withValues(
                                          alpha: 0.6,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      AppLocalizations
                                          .omikujiResultDaikichiBadge(
                                        lang,
                                      ),
                                      style: AppTextStyles.labelMedium.copyWith(
                                        color: badgeAccent,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    AppLocalizations.omikujiResultTitle(lang),
                                    style: AppTextStyles.labelLarge.copyWith(
                                      color: subTextColor,
                                    ),
                                  ),

                                const SizedBox(height: AppSpacing.lg),

                                // Large Kanji Emblem with Tier Gradient, Double Ring, & Sheen
                                Container(
                                  width: 120,
                                  height: 120,
                                  padding: const EdgeInsets.all(3.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: _isDaikichi
                                          ? const <Color>[
                                              AppColors.omikujiDaikichiStart,
                                              AppColors.omikujiRimEnd,
                                            ]
                                          : <Color>[
                                              sliceGrad.first,
                                              badgeAccent,
                                            ],
                                    ),
                                    boxShadow: AppShadows.card(isDark),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(3.0),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isDark
                                          ? AppColors.surfaceDark
                                          : AppColors.surfaceLight,
                                    ),
                                    child: ClipOval(
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: sliceGrad,
                                              ),
                                            ),
                                          ),
                                          // Subtle diagonal gloss highlight across the emblem
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topLeft,
                                                    end:
                                                        Alignment.bottomRight,
                                                    colors: <Color>[
                                                      AppColors.onPrimaryLight
                                                          .withValues(
                                                        alpha: 0.24,
                                                      ),
                                                      AppColors.onPrimaryLight
                                                          .withValues(
                                                        alpha: 0.0,
                                                      ),
                                                    ],
                                                    stops: const <double>[
                                                      0.0,
                                                      0.55,
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Text(
                                            tier.kanji,
                                            style: AppTextStyles.displayLarge
                                                .copyWith(
                                              fontFamily:
                                                  AppTextStyles.fontFamilyJP,
                                              color: sliceFg,
                                              fontSize: 42,
                                              fontWeight: FontWeight.w900,
                                              height: 1.0,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: AppSpacing.lg),

                                // Reading + Localized Meaning
                                Text(
                                  tier.reading,
                                  textAlign: TextAlign.center,
                                  style:
                                      AppTextStyles.headlineMedium.copyWith(
                                    color: textColor,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  meaning,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: subTextColor,
                                  ),
                                ),

                                const SizedBox(height: AppSpacing.lg),

                                // Animated Count-up XP Pill
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xl,
                                    vertical: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.accentContainerDark
                                        : AppColors.accentContainerLight,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                    border: Border.all(
                                      color:
                                          badgeAccent.withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.bolt_rounded,
                                        color: isDark
                                            ? AppColors.accentDark
                                            : AppColors.accentLight,
                                        size: 24,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      TweenAnimationBuilder<int>(
                                        tween: IntTween(
                                          begin: reduceMotion
                                              ? widget.record.xpAwarded
                                              : 0,
                                          end: widget.record.xpAwarded,
                                        ),
                                        duration: reduceMotion
                                            ? Duration.zero
                                            : const Duration(
                                                milliseconds: 700,
                                              ),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, animatedXp, _) {
                                          return Text(
                                            '+$animatedXp XP',
                                            style: AppTextStyles.headlineMedium
                                                .copyWith(
                                              color: isDark
                                                  ? AppColors
                                                      .onAccentContainerDark
                                                  : AppColors
                                                      .onAccentContainerLight,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: AppSpacing.xl),

                                // Claim / Done button
                                AppButton(
                                  label: widget.record.alreadyClaimed
                                      ? AppLocalizations.omikujiResultDoneCta(
                                          lang,
                                        )
                                      : AppLocalizations.omikujiResultClaimCta(
                                          lang,
                                        ),
                                  onPressed: () =>
                                      Navigator.of(context).pop(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Lightweight confetti celebration ONLY for 大吉 (respects reduce-motion)
                    if (_isDaikichi &&
                        !reduceMotion &&
                        _confettiController != null)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: RepaintBoundary(
                            child: AnimatedBuilder(
                              animation: _confettiController!,
                              builder: (context, _) {
                                return CustomPaint(
                                  painter: _DaikichiConfettiPainter(
                                    progress: _confettiController!.value,
                                    particles: _particles,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ConfettiParticle {
  final double startX;
  final double driftX;
  final double speed;
  final double size;
  final double rotationSpeed;
  final double delay;
  final Color color;
  final bool isCircle;

  const _ConfettiParticle({
    required this.startX,
    required this.driftX,
    required this.speed,
    required this.size,
    required this.rotationSpeed,
    required this.delay,
    required this.color,
    required this.isCircle,
  });
}

class _DaikichiConfettiPainter extends CustomPainter {
  final double progress;
  final List<_ConfettiParticle> particles;

  const _DaikichiConfettiPainter({
    required this.progress,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final Paint paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final double t = ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0.0) continue;

      final double opacity = (1.0 - math.pow(t, 2.2)).clamp(0.0, 1.0).toDouble();
      if (opacity <= 0.01) continue;

      final double x =
          (p.startX + p.driftX * t) * size.width;
      final double y =
          (-0.05 + (t * p.speed * 1.15)) * size.height;

      paint.color = p.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * p.rotationSpeed);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DaikichiConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
