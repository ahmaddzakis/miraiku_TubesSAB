import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

/// Subtle Japanese background backdrop combining a full-screen low-opacity
/// traditional Seigaiha (青海波) wave pattern with 5 gently drifting sakura
/// petals (automatically paused when reduce-motion is enabled or when the
/// route is not visible).
class JapaneseAuthBackdrop extends StatefulWidget {
  final bool isDark;

  const JapaneseAuthBackdrop({
    super.key,
    required this.isDark,
  });

  @override
  State<JapaneseAuthBackdrop> createState() => _JapaneseAuthBackdropState();
}

class _JapaneseAuthBackdropState extends State<JapaneseAuthBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _petalController;

  static const List<_SakuraPetalSpec> _petals = [
    _SakuraPetalSpec(
      startXFactor: 0.14,
      startYFactor: 0.04,
      driftX: 22.0,
      fallDistance: 170.0,
      size: 11.0,
      phase: 0.0,
      rotationRange: 0.45,
    ),
    _SakuraPetalSpec(
      startXFactor: 0.36,
      startYFactor: 0.10,
      driftX: -18.0,
      fallDistance: 155.0,
      size: 9.5,
      phase: 0.25,
      rotationRange: -0.35,
    ),
    _SakuraPetalSpec(
      startXFactor: 0.68,
      startYFactor: 0.05,
      driftX: 16.0,
      fallDistance: 185.0,
      size: 10.5,
      phase: 0.52,
      rotationRange: 0.40,
    ),
    _SakuraPetalSpec(
      startXFactor: 0.86,
      startYFactor: 0.12,
      driftX: -20.0,
      fallDistance: 160.0,
      size: 9.0,
      phase: 0.78,
      rotationRange: -0.50,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _petalController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  void _syncAnimationState() {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (reduceMotion || !tickerEnabled) {
      if (_petalController.isAnimating) {
        _petalController.stop();
      }
    } else if (!_petalController.isAnimating) {
      _petalController.repeat();
    }
  }

  @override
  void dispose() {
    _petalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color primaryColor =
        widget.isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return RepaintBoundary(
      child: IgnorePointer(
        child: SizedBox.expand(
          child: Stack(
            children: [
              // Full-screen Seigaiha traditional wave pattern (top to bottom)
              Positioned.fill(
                child: CustomPaint(
                  painter: SeigaihaWavePainter(
                    waveColor: primaryColor.withValues(
                      alpha: widget.isDark ? 0.055 : 0.045,
                    ),
                  ),
                ),
              ),

              // Gentle sakura petals (hidden/static when reduceMotion is active)
              if (!reduceMotion)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _petalController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _SakuraPetalPainter(
                          progress: _petalController.value,
                          petalColor: primaryColor.withValues(
                            alpha: widget.isDark ? 0.16 : 0.14,
                          ),
                          petals: _petals,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable traditional Japanese Seigaiha (青海波) concentric wave pattern painter.
class SeigaihaWavePainter extends CustomPainter {
  final Color waveColor;

  const SeigaihaWavePainter({required this.waveColor});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = waveColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    const double cellWidth = 56.0;
    const double rowStep = 28.0;
    final int cols = (size.width / cellWidth).ceil() + 2;
    final int lastRow = (size.height / rowStep).ceil() + 1;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    for (int row = 1; row <= lastRow; row++) {
      final double rowOffset = (row.isOdd) ? cellWidth / 2 : 0.0;
      final double cy = row * rowStep;

      for (int col = -1; col < cols; col++) {
        final double cx = col * cellWidth + rowOffset;
        for (int ring = 1; ring <= 3; ring++) {
          final double r = (cellWidth * 0.5) * (ring / 3);
          canvas.drawArc(
            Rect.fromCircle(center: Offset(cx, cy), radius: r),
            math.pi,
            math.pi,
            false,
            paint,
          );
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SeigaihaWavePainter oldDelegate) {
    return oldDelegate.waveColor != waveColor;
  }
}

class _SakuraPetalSpec {
  final double startXFactor;
  final double startYFactor;
  final double driftX;
  final double fallDistance;
  final double size;
  final double phase;
  final double rotationRange;

  const _SakuraPetalSpec({
    required this.startXFactor,
    required this.startYFactor,
    required this.driftX,
    required this.fallDistance,
    required this.size,
    required this.phase,
    required this.rotationRange,
  });
}

class _SakuraPetalPainter extends CustomPainter {
  final double progress;
  final Color petalColor;
  final List<_SakuraPetalSpec> petals;

  const _SakuraPetalPainter({
    required this.progress,
    required this.petalColor,
    required this.petals,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = petalColor
      ..style = PaintingStyle.fill;

    for (final _SakuraPetalSpec petal in petals) {
      final double t = (progress + petal.phase) % 1.0;
      final double sway = math.sin(t * math.pi * 2);
      final double x = size.width * petal.startXFactor + petal.driftX * sway;
      final double y =
          size.height * petal.startYFactor + petal.fallDistance * t;
      final double angle = sway * petal.rotationRange;

      // Smooth fade-in at top and fade-out at the end of the fall
      final double alphaScale = t < 0.15
          ? (t / 0.15)
          : (t > 0.85 ? ((1.0 - t) / 0.15) : 1.0);
      paint.color = petalColor.withValues(
        alpha: (petalColor.a * alphaScale).clamp(0.0, 1.0),
      );

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);

      final double w = petal.size;
      final double h = petal.size * 0.68;
      final Path path = Path()
        ..moveTo(0, -h * 0.5)
        ..cubicTo(w * 0.55, -h * 0.65, w * 0.65, h * 0.35, 0, h * 0.55)
        ..cubicTo(-w * 0.65, h * 0.35, -w * 0.55, -h * 0.65, 0, -h * 0.5)
        ..close();

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SakuraPetalPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.petalColor != petalColor;
  }
}

/// Traditional Japanese Hanko (判子) red-orange stamp badge displaying `未来` (Mirai).
class JapaneseHankoStamp extends StatelessWidget {
  final bool isDark;
  final double size;

  const JapaneseHankoStamp({
    super.key,
    required this.isDark,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    final Color stampColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          border: Border.all(
            color: stampColor,
            width: 1.8,
          ),
          boxShadow: AppShadows.card(isDark),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: Text(
              AppLocalizations.authHankoKanji(),
              style: AppTextStyles.labelSmall.copyWith(
                fontFamily: AppTextStyles.fontFamilyJP,
                color: stampColor,
                fontWeight: FontWeight.w900,
                height: 1.0,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular Mochi mascot avatar with a gentle idle breathing/floating animation
/// and a small Japanese Hanko stamp accent in the bottom-right corner.
///
/// Uses `cacheWidth`/`cacheHeight` for memory efficiency and pauses animation
/// automatically when `MediaQuery.disableAnimationsOf(context)` is enabled.
class IdleMochiHeaderAvatar extends StatefulWidget {
  final String assetPath;
  final bool isDark;
  final double size;

  const IdleMochiHeaderAvatar({
    super.key,
    required this.assetPath,
    required this.isDark,
    this.size = 92,
  });

  @override
  State<IdleMochiHeaderAvatar> createState() => _IdleMochiHeaderAvatarState();
}

class _IdleMochiHeaderAvatarState extends State<IdleMochiHeaderAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  void _syncAnimation() {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (reduceMotion || !tickerEnabled) {
      if (_idleController.isAnimating) {
        _idleController.stop();
        _idleController.value = 0.0;
      }
    } else if (!_idleController.isAnimating) {
      _idleController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color primaryColor =
        widget.isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color surfaceColor =
        widget.isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final double dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final int cachePx = (widget.size * dpr).round();

    Widget avatarCircle = Container(
      width: widget.size,
      height: widget.size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: surfaceColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: primaryColor.withValues(alpha: widget.isDark ? 0.65 : 0.85),
          width: 3,
        ),
        boxShadow: AppShadows.card(widget.isDark),
      ),
      child: ClipOval(
        child: AnimatedSwitcher(
          duration: reduceMotion ? Duration.zero : AppSpacing.animNormal,
          child: Image.asset(
            widget.assetPath,
            key: ValueKey<String>(widget.assetPath),
            width: widget.size,
            height: widget.size,
            cacheWidth: cachePx,
            cacheHeight: cachePx,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.emoji_emotions_outlined,
              size: widget.size * 0.48,
              color: primaryColor,
            ),
          ),
        ),
      ),
    );

    if (!reduceMotion) {
      avatarCircle = AnimatedBuilder(
        animation: _idleController,
        builder: (context, child) {
          final double dy =
              math.sin(_idleController.value * math.pi) * -3.0;
          return Transform.translate(
            offset: Offset(0, dy),
            child: child,
          );
        },
        child: avatarCircle,
      );
    }

    return SizedBox(
      width: widget.size + 8,
      height: widget.size + 6,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          avatarCircle,
          Positioned(
            right: 0,
            bottom: 0,
            child: JapaneseHankoStamp(
              isDark: widget.isDark,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

/// Offline-first vector Google 'G' emblem rendered with [CustomPainter] so
/// the "Continue with Google" button never depends on an external network URL.
class GoogleGLogoIcon extends StatelessWidget {
  final double size;

  const GoogleGLogoIcon({
    super.key,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
    final Color accentColor =
        isDark ? AppColors.accentDark : AppColors.accentLight;
    final Color successColor =
        isDark ? AppColors.successDark : AppColors.successLight;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _GoogleGPainter(
            blueColor: secondaryColor,
            redColor: primaryColor,
            yellowColor: accentColor,
            greenColor: successColor,
          ),
        ),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  final Color blueColor;
  final Color redColor;
  final Color yellowColor;
  final Color greenColor;

  const _GoogleGPainter({
    required this.blueColor,
    required this.redColor,
    required this.yellowColor,
    required this.greenColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = size.width * 0.20;
    final Rect arcRect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - strokeWidth) / 2,
    );

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Top-right / top-left red arc
    paint.color = redColor;
    canvas.drawArc(arcRect, -0.78, -1.65, false, paint);

    // Left yellow arc
    paint.color = yellowColor;
    canvas.drawArc(arcRect, -2.43, -1.35, false, paint);

    // Bottom green arc
    paint.color = greenColor;
    canvas.drawArc(arcRect, 2.50, -1.65, false, paint);

    // Right blue arc + horizontal bar
    paint.color = blueColor;
    canvas.drawArc(arcRect, 0.85, -0.90, false, paint);

    final Paint barPaint = Paint()
      ..color = blueColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.50,
          (size.height - strokeWidth) / 2,
          size.width * 0.45,
          strokeWidth,
        ),
        const Radius.circular(1.5),
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleGPainter oldDelegate) => false;
}

/// Pill chip below the MIRAIku logo on [AuthScreen] that gently alternates
/// one greeting at a time: Hiragana -> Romaji -> Hiragana every [cycleInterval]
/// (default 2 seconds) with a soft fade + subtle scale blink transition
/// ([transitionDuration], default 400ms).
///
/// Accessibility & performance guarantees:
/// - Locks pill width & height to the longer of [jpGreeting] and
///   [romajiGreeting] so surrounding layout never shifts during transitions.
/// - Resets immediately to Hiragana whenever [jpGreeting] or [romajiGreeting]
///   changes (e.g. switching between Sign In and Sign Up segments).
/// - Respects `MediaQuery.disableAnimationsOf(context)` (*reduce motion*) by
///   stopping the timer and rendering the static combined string
///   `"おかえりなさい • Okaerinasai"` / `"はじめまして • Hajimemashite"`.
/// - Pauses its [Timer] automatically when the app goes to background or when
///   [TickerMode] is disabled, and cancels it on [dispose].
/// - Exposes a single static [Semantics] label containing both readings so
///   screen readers do not re-announce every 2 seconds.
class AlternatingJapaneseGreetingChip extends StatefulWidget {
  final String jpGreeting;
  final String romajiGreeting;
  final bool isDark;
  final Duration cycleInterval;
  final Duration transitionDuration;

  const AlternatingJapaneseGreetingChip({
    super.key,
    required this.jpGreeting,
    required this.romajiGreeting,
    required this.isDark,
    this.cycleInterval = const Duration(seconds: 2),
    this.transitionDuration = const Duration(milliseconds: 400),
  });

  @override
  State<AlternatingJapaneseGreetingChip> createState() =>
      _AlternatingJapaneseGreetingChipState();
}

class _AlternatingJapaneseGreetingChipState
    extends State<AlternatingJapaneseGreetingChip>
    with WidgetsBindingObserver {
  Timer? _cycleTimer;
  bool _showRomaji = false;
  bool _isAppResumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTimerState();
  }

  @override
  void didUpdateWidget(covariant AlternatingJapaneseGreetingChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.jpGreeting != widget.jpGreeting ||
        oldWidget.romajiGreeting != widget.romajiGreeting) {
      // Segment changed (Masuk <-> Daftar): reset cycle to start from Hiragana
      _showRomaji = false;
      _restartTimerIfEligible();
    } else if (oldWidget.cycleInterval != widget.cycleInterval) {
      _restartTimerIfEligible();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bool resumed = state == AppLifecycleState.resumed;
    if (_isAppResumed != resumed) {
      _isAppResumed = resumed;
      _syncTimerState();
    }
  }

  void _restartTimerIfEligible() {
    _cycleTimer?.cancel();
    _cycleTimer = null;
    _syncTimerState();
  }

  void _syncTimerState() {
    if (!mounted) return;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool tickerEnabled = TickerMode.valuesOf(context).enabled;

    if (reduceMotion || !tickerEnabled || !_isAppResumed) {
      _cycleTimer?.cancel();
      _cycleTimer = null;
      return;
    }

    if (_cycleTimer == null || !_cycleTimer!.isActive) {
      _cycleTimer = Timer.periodic(widget.cycleInterval, (_) {
        if (!mounted) return;
        setState(() {
          _showRomaji = !_showRomaji;
        });
      });
    }
  }

  Size _measureMaxTextSize(
    BuildContext context,
    TextStyle jpStyle,
    TextStyle romajiStyle,
  ) {
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final TextDirection textDirection = Directionality.of(context);

    final TextPainter jpPainter = TextPainter(
      text: TextSpan(text: widget.jpGreeting, style: jpStyle),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();

    final TextPainter romajiPainter = TextPainter(
      text: TextSpan(text: widget.romajiGreeting, style: romajiStyle),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();

    final Size size = Size(
      math.max(jpPainter.width, romajiPainter.width).ceilToDouble() +
          AppSpacing.xs,
      math.max(jpPainter.height, romajiPainter.height).ceilToDouble(),
    );
    jpPainter.dispose();
    romajiPainter.dispose();
    return size;
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    _cycleTimer = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color primaryColor =
        widget.isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color pillBg = widget.isDark
        ? AppColors.primaryContainerDark.withValues(alpha: 0.75)
        : AppColors.primaryContainerLight;

    final String combinedStaticLabel = AppLocalizations.authGreetingCombined(
      widget.jpGreeting,
      widget.romajiGreeting,
    );

    final TextStyle jpStyle = AppTextStyles.labelMedium.copyWith(
      fontFamily: AppTextStyles.fontFamilyJP,
      color: primaryColor,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
    );
    final TextStyle romajiStyle = AppTextStyles.labelMedium.copyWith(
      color: primaryColor,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
    );

    return Semantics(
      container: true,
      label: combinedStaticLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: pillBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.25),
          ),
        ),
        child: reduceMotion
            ? Text(
                combinedStaticLabel,
                textAlign: TextAlign.center,
                style: jpStyle,
              )
            : Builder(
                builder: (context) {
                  final Size fixedBoxSize = _measureMaxTextSize(
                    context,
                    jpStyle,
                    romajiStyle,
                  );
                  final String activeText =
                      _showRomaji ? widget.romajiGreeting : widget.jpGreeting;
                  final TextStyle activeStyle =
                      _showRomaji ? romajiStyle : jpStyle;

                  return SizedBox(
                    width: fixedBoxSize.width,
                    height: fixedBoxSize.height,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: widget.transitionDuration,
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 0.94,
                                end: 1.0,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          activeText,
                          key: ValueKey<String>(
                            '${widget.jpGreeting}_${_showRomaji ? 'romaji' : 'jp'}',
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          style: activeStyle,
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

