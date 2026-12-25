import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';

/// Lightweight controller for [KanaDrawingCanvas] freehand strokes.
///
/// Notifies listeners directly so [CustomPaint] repaints smoothly on every
/// pointer move without triggering widget-tree rebuilds or gesture resets.
class KanaDrawingController extends ChangeNotifier {
  final List<List<Offset>> _strokes = <List<Offset>>[];

  List<List<Offset>> get strokes => List<List<Offset>>.unmodifiable(_strokes);

  bool get isNotEmpty => _strokes.isNotEmpty;

  int get strokeCount => _strokes.length;

  void startStroke(Offset point) {
    _strokes.add(<Offset>[point]);
    notifyListeners();
  }

  void appendPoint(Offset point) {
    if (_strokes.isEmpty) {
      startStroke(point);
      return;
    }
    final List<Offset> activeStroke = _strokes.last;
    if (activeStroke.isNotEmpty &&
        (point - activeStroke.last).distanceSquared < 1.5) {
      return;
    }
    activeStroke.add(point);
    notifyListeners();
  }

  void clear() {
    if (_strokes.isEmpty) return;
    _strokes.clear();
    notifyListeners();
  }
}

/// Floating popup studio for practicing Hiragana, Katakana, and N5 Kanji
/// strokes with:
/// - Compact single-line header (`Script • i / N` + Close) & thin progress bar
/// - Clean horizontal reference card (auto-looping stroke GIF or static glyph
///   on the left; Romaji/section for Kana or Furigana + Romaji + meaning for
///   Kanji on the right — zero character duplication)
/// - Generous 1:1 calligraphy practice canvas with dashed *genkouyoushi*
///   guidelines, toggleable ghost trace watermark, immediate bold `14 px`
///   smooth pen strokes (zero first-stroke drop), and integrated Guide + Clear
///   action strip directly beneath the canvas
/// - Stable Previous / Next / Done bottom navigation bar
///
/// Octalysis alignment:
/// - Core Drive 3 (Empowerment of Creativity & Feedback): responsive bold
///   tracing canvas, ghost trace guide toggle, one-tap clear, and light haptic
///   feedback.
/// - Core Drive 2 (Development & Accomplishment): live position progress bar.
class KanaStrokePracticeSheet extends StatefulWidget {
  static const double defaultPenStrokeWidth = 14.0;

  final int activeTab; // 0 = Hiragana, 1 = Katakana, 2 = Kanji
  final String sectionTitle;
  final List<Map<String, String>> sourceList;
  final int initialIndex;
  final bool hasAnimatedStrokeGif;
  final ValueChanged<String>? onCharacterViewed;

  const KanaStrokePracticeSheet({
    super.key,
    required this.activeTab,
    required this.sectionTitle,
    required this.sourceList,
    required this.initialIndex,
    required this.hasAnimatedStrokeGif,
    this.onCharacterViewed,
  });

  static Future<void> show(
    BuildContext context, {
    required int activeTab,
    required String sectionTitle,
    required List<Map<String, String>> sourceList,
    required int initialIndex,
    required bool hasAnimatedStrokeGif,
    ValueChanged<String>? onCharacterViewed,
  }) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.56),
      transitionDuration: reduceMotion ? Duration.zero : AppSpacing.animFast,
      pageBuilder: (dialogContext, _, _) {
        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              child: KanaStrokePracticeSheet(
                activeTab: activeTab,
                sectionTitle: sectionTitle,
                sourceList: sourceList,
                initialIndex: initialIndex,
                hasAnimatedStrokeGif: hasAnimatedStrokeGif,
                onCharacterViewed: onCharacterViewed,
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, _, child) {
        if (reduceMotion) return child;
        final CurvedAnimation curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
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

  @override
  State<KanaStrokePracticeSheet> createState() =>
      _KanaStrokePracticeSheetState();
}

class _KanaStrokePracticeSheetState extends State<KanaStrokePracticeSheet> {
  late int _currentIndex;
  late final KanaDrawingController _drawingController;
  bool _showGuide = true;
  bool _hasStrokes = false;

  Map<String, String> get _currentItem => widget.sourceList[_currentIndex];

  String get _scriptLabel => switch (widget.activeTab) {
        0 => 'Hiragana',
        1 => 'Katakana',
        _ => 'Kanji',
      };

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.sourceList.length - 1);
    _drawingController = KanaDrawingController();
    _drawingController.addListener(_onCanvasChanged);
  }

  void _onCanvasChanged() {
    final bool nowHasStrokes = _drawingController.isNotEmpty;
    if (nowHasStrokes != _hasStrokes && mounted) {
      setState(() => _hasStrokes = nowHasStrokes);
    }
  }

  @override
  void dispose() {
    _drawingController.removeListener(_onCanvasChanged);
    _drawingController.dispose();
    super.dispose();
  }

  String? _gifAssetPath(String romaji) {
    if (!widget.hasAnimatedStrokeGif || widget.activeTab == 2) return null;
    final String lower = romaji.toLowerCase();
    return widget.activeTab == 0
        ? 'assets/gifs/hiragana_$lower.gif'
        : 'assets/gifs/katakana_$lower.gif';
  }

  void _goToIndex(int targetIndex) {
    if (targetIndex < 0 || targetIndex >= widget.sourceList.length) return;
    HapticFeedback.selectionClick();
    _drawingController.clear();
    setState(() {
      _currentIndex = targetIndex;
      _hasStrokes = false;
    });
    final String nextChar = widget.sourceList[targetIndex]['jp']!;
    widget.onCharacterViewed?.call(nextChar);
  }

  void _handleClear() {
    if (!_hasStrokes) return;
    HapticFeedback.selectionClick();
    _drawingController.clear();
    setState(() => _hasStrokes = false);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: globalDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<String>(
          valueListenable: globalLanguage,
          builder: (context, lang, _) {
            final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
            final Size screenSize = MediaQuery.sizeOf(context);
            final double dpr =
                MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);

            final Color bgColor =
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
            final Color surfaceColor =
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
            final Color surfaceVariantColor = isDark
                ? AppColors.surfaceVariantDark
                : AppColors.surfaceVariantLight;
            final Color textColor =
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
            final Color subTextColor = isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;
            final Color borderColor =
                isDark ? AppColors.borderDark : AppColors.borderLight;
            final Color primaryColor =
                isDark ? AppColors.primaryDark : AppColors.primaryLight;
            final Color primaryContainer = isDark
                ? AppColors.primaryContainerDark
                : AppColors.primaryContainerLight;

            final String kana = _currentItem['jp']!;
            final String romaji = _currentItem['ro']!;
            final String? furigana =
                widget.activeTab == 2 ? _currentItem['furi'] : null;
            final String? meaning = widget.activeTab == 2
                ? (lang == 'id' ? _currentItem['id'] : _currentItem['en'])
                : null;
            final String? gifPath = _gifAssetPath(romaji);
            final bool isFirst = _currentIndex == 0;
            final bool isLast = _currentIndex == widget.sourceList.length - 1;
            final double progressRatio =
                (_currentIndex + 1) / widget.sourceList.length;

            // Generous 1:1 square canvas sized to fit cleanly inside a floating
            // popup on 360x800 phones without needing vertical scroll.
            final double maxDialogWidth =
                math.min(screenSize.width - (AppSpacing.lg * 2), 420.0);
            final double canvasSize = math
                .min(
                  maxDialogWidth - (AppSpacing.lg * 2),
                  screenSize.height * 0.34,
                )
                .clamp(196.0, 260.0);

            return Material(
              type: MaterialType.transparency,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
                    border: Border.all(color: borderColor),
                    boxShadow: AppShadows.dialog(isDark),
                  ),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Compact 1-line Header: Script & Position Pill + Close
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryContainer,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                  ),
                                  child: Text(
                                    '$_scriptLabel • ${_currentIndex + 1} / ${widget.sourceList.length}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelLarge.copyWith(
                                      color: primaryColor,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Semantics(
                              button: true,
                              label: AppLocalizations.kanaStrokeCloseSemantics(
                                lang,
                              ),
                              child: SizedBox(
                                width: AppSpacing.minTapTarget,
                                height: AppSpacing.minTapTarget,
                                child: IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: subTextColor,
                                  ),
                                  style: IconButton.styleFrom(
                                    backgroundColor: surfaceVariantColor
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),

                        // Thin section progress bar
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(end: progressRatio),
                            duration: reduceMotion
                                ? Duration.zero
                                : AppSpacing.animFast,
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return LinearProgressIndicator(
                                value: value,
                                minHeight: 4,
                                backgroundColor: surfaceVariantColor,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(primaryColor),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Clean Horizontal Reference Card (no redundant eyebrow)
                        _buildReferenceCard(
                          isDark: isDark,
                          kana: kana,
                          romaji: romaji,
                          furigana: furigana,
                          meaning: meaning,
                          gifPath: gifPath,
                          dpr: dpr,
                          surfaceColor: surfaceColor,
                          surfaceVariantColor: surfaceVariantColor,
                          textColor: textColor,
                          subTextColor: subTextColor,
                          borderColor: borderColor,
                          primaryColor: primaryColor,
                          primaryContainer: primaryContainer,
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Square 1:1 Calligraphy Practice Canvas
                        // All Stack children stay at fixed indices so the very
                        // first pointer down NEVER unmounts or interrupts the
                        // active stroke gesture.
                        Center(
                          child: Semantics(
                            label: AppLocalizations.kanaStrokeCanvasSemantics(
                              kana,
                              lang,
                            ),
                            child: AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : AppSpacing.animFast,
                              width: canvasSize,
                              height: canvasSize,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: surfaceColor,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusXl,
                                ),
                                border: Border.all(
                                  color: _hasStrokes
                                      ? primaryColor.withValues(alpha: 0.65)
                                      : borderColor,
                                  width: 2,
                                ),
                                boxShadow: AppShadows.card(isDark),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // 0. Dashed Japanese Genkouyoushi guidelines
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: CustomPaint(
                                        painter: _CalligraphyGridPainter(
                                          lineColor: borderColor.withValues(
                                            alpha: isDark ? 0.85 : 0.95,
                                          ),
                                          diagonalColor: borderColor.withValues(
                                            alpha: isDark ? 0.35 : 0.45,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 1. Toggleable Ghost Trace Watermark (fixed slot)
                                  Positioned.fill(
                                    child: ExcludeSemantics(
                                      child: IgnorePointer(
                                        child: AnimatedOpacity(
                                          opacity: _showGuide ? 1.0 : 0.0,
                                          duration: reduceMotion
                                              ? Duration.zero
                                              : AppSpacing.animFast,
                                          child: Center(
                                            child: Text(
                                              kana,
                                              textAlign: TextAlign.center,
                                              style: AppTextStyles.japaneseHero
                                                  .copyWith(
                                                fontSize: kana.length > 1
                                                    ? canvasSize * 0.42
                                                    : canvasSize * 0.64,
                                                height: 1.0,
                                                fontWeight: FontWeight.w700,
                                                color: textColor.withValues(
                                                  alpha: isDark ? 0.14 : 0.11,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 2. Subtle empty-canvas hint (fixed slot, fades smoothly)
                                  Positioned(
                                    bottom: AppSpacing.sm,
                                    left: AppSpacing.sm,
                                    right: AppSpacing.sm,
                                    child: IgnorePointer(
                                      child: AnimatedOpacity(
                                        opacity: _hasStrokes ? 0.0 : 1.0,
                                        duration: reduceMotion
                                            ? Duration.zero
                                            : AppSpacing.animFast,
                                        child: Text(
                                          AppLocalizations.kanaStrokeWriteHere(
                                            lang,
                                          ),
                                          textAlign: TextAlign.center,
                                          style:
                                              AppTextStyles.labelSmall.copyWith(
                                            color: subTextColor.withValues(
                                              alpha: 0.6,
                                            ),
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 3. Immediate Bold Pointer Canvas (fixed slot + stable Key)
                                  Positioned.fill(
                                    child: KanaDrawingCanvas(
                                      key: const ValueKey<String>(
                                        'kana_drawing_canvas',
                                      ),
                                      controller: _drawingController,
                                      strokeColor: textColor,
                                      strokeWidth: KanaStrokePracticeSheet
                                          .defaultPenStrokeWidth,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // Compact Integrated Action Strip directly below Canvas:
                        // Left: Guide toggle • Right: Clear (no Undo)
                        Center(
                          child: SizedBox(
                            width: canvasSize,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildCanvasActionPill(
                                    icon: _showGuide
                                        ? Icons.visibility_rounded
                                        : Icons.visibility_off_outlined,
                                    label: AppLocalizations.kanaStrokeGuide(
                                      lang,
                                    ),
                                    isActive: _showGuide,
                                    enabled: true,
                                    activeBg: primaryContainer,
                                    activeFg: primaryColor,
                                    inactiveBg: surfaceColor,
                                    inactiveFg: subTextColor,
                                    disabledFg: subTextColor.withValues(
                                      alpha: 0.4,
                                    ),
                                    borderColor: borderColor,
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(() => _showGuide = !_showGuide);
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: _buildCanvasActionPill(
                                    icon: Icons.cleaning_services_rounded,
                                    label: AppLocalizations.kanaStrokeClear(
                                      lang,
                                    ),
                                    isActive: false,
                                    enabled: _hasStrokes,
                                    activeBg: primaryContainer,
                                    activeFg: primaryColor,
                                    inactiveBg: surfaceColor,
                                    inactiveFg: primaryColor,
                                    disabledFg: subTextColor.withValues(
                                      alpha: 0.42,
                                    ),
                                    borderColor: borderColor,
                                    onTap: _handleClear,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Stable Bottom Navigation Row (Previous + Next / Done)
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: AppLocalizations.kanaStrokePrev(lang),
                                icon: Icons.arrow_back_rounded,
                                variant: AppButtonVariant.secondary,
                                height: AppSpacing.minTapTarget,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                                onPressed: isFirst
                                    ? null
                                    : () => _goToIndex(_currentIndex - 1),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: AppButton(
                                label: isLast
                                    ? AppLocalizations.kanaStrokeDone(lang)
                                    : AppLocalizations.kanaStrokeNext(lang),
                                icon: isLast ? Icons.check_rounded : null,
                                trailingIcon: isLast
                                    ? null
                                    : Icons.arrow_forward_rounded,
                                height: AppSpacing.minTapTarget,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                                onPressed: isLast
                                    ? () => Navigator.of(context).pop()
                                    : () => _goToIndex(_currentIndex + 1),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildReferenceCard({
    required bool isDark,
    required String kana,
    required String romaji,
    required String? furigana,
    required String? meaning,
    required String? gifPath,
    required double dpr,
    required Color surfaceColor,
    required Color surfaceVariantColor,
    required Color textColor,
    required Color subTextColor,
    required Color borderColor,
    required Color primaryColor,
    required Color primaryContainer,
  }) {
    const double previewSize = 80.0;
    final bool isKanji = widget.activeTab == 2;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: borderColor),
        boxShadow: AppShadows.card(isDark),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Framed Character / Stroke Order Preview Tile
          Container(
            width: previewSize,
            height: previewSize,
            decoration: BoxDecoration(
              // Keep animated GIFs on crisp hanshi paper tile so strokes stay
              // high-contrast in both Light and Dark themes
              color: gifPath != null
                  ? AppColors.surfaceLight
                  : surfaceVariantColor.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: gifPath != null
                    ? primaryColor.withValues(alpha: 0.35)
                    : borderColor,
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg - 1.5),
              child: gifPath != null
                  ? Opacity(
                      opacity: isDark ? 0.92 : 1.0,
                      // Scale slightly (1.06) to crop baked-in 1px gray border
                      child: Transform.scale(
                        scale: 1.06,
                        child: Image.asset(
                          gifPath,
                          fit: BoxFit.contain,
                          cacheHeight: (previewSize * 1.1 * dpr).round(),
                          errorBuilder: (_, _, _) => _buildStaticGlyphFallback(
                            kana: kana,
                            textColor: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    )
                  : _buildStaticGlyphFallback(
                      kana: kana,
                      textColor: textColor,
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Right: Clean Editorial Metadata (scannable, zero clutter)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isKanji) ...[
                  // Kanji reading: prominent Furigana + compact Romaji badge
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      if (furigana != null && furigana.isNotEmpty)
                        Text(
                          furigana,
                          style: AppTextStyles.headlineMedium.copyWith(
                            fontFamily: AppTextStyles.fontFamilyJP,
                            color: textColor,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: primaryContainer,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        child: Text(
                          romaji,
                          style: AppTextStyles.labelLarge.copyWith(
                            color: primaryColor,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (meaning != null && meaning.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ],
                  const SizedBox(height: 2),
                  Text(
                    widget.sectionTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: subTextColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ] else ...[
                  // Hiragana & Katakana: bold Romaji pill + subtle group subtitle
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: primaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Text(
                      romaji,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: primaryColor,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    widget.sectionTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: subTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaticGlyphFallback({
    required String kana,
    required Color textColor,
  }) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Text(
            kana,
            style: AppTextStyles.japaneseHero.copyWith(
              fontSize: kana.length > 1 ? 36 : 48,
              color: textColor,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCanvasActionPill({
    required IconData icon,
    required String label,
    required bool isActive,
    required bool enabled,
    required Color activeBg,
    required Color activeFg,
    required Color inactiveBg,
    required Color inactiveFg,
    required Color disabledFg,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    final Color bg = isActive ? activeBg : inactiveBg;
    final Color fg = !enabled ? disabledFg : (isActive ? activeFg : inactiveFg);
    final Color stroke = !enabled
        ? borderColor.withValues(alpha: 0.65)
        : (isActive ? activeFg.withValues(alpha: 0.4) : borderColor);

    return Semantics(
      button: true,
      enabled: enabled,
      toggled: isActive,
      label: label,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: stroke),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Immediate-response freehand stroke canvas backed by raw pointer events and
/// [EagerGestureRecognizer] so the very first touch immediately draws a smooth
/// continuous bold line without competing against ancestor scroll views.
class KanaDrawingCanvas extends StatefulWidget {
  final KanaDrawingController controller;
  final Color strokeColor;
  final double strokeWidth;

  const KanaDrawingCanvas({
    super.key,
    required this.controller,
    required this.strokeColor,
    this.strokeWidth = KanaStrokePracticeSheet.defaultPenStrokeWidth,
  });

  @override
  State<KanaDrawingCanvas> createState() => _KanaDrawingCanvasState();
}

class _KanaDrawingCanvasState extends State<KanaDrawingCanvas> {
  int? _activePointerId;

  Offset _clampToSize(Offset offset, Size size) {
    return Offset(
      offset.dx.clamp(0.0, size.width),
      offset.dy.clamp(0.0, size.height),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Size canvasSize = constraints.biggest;
        return RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: <Type, GestureRecognizerFactory>{
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
              () => EagerGestureRecognizer(),
              (_) {},
            ),
          },
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (PointerDownEvent event) {
              if (_activePointerId != null) return;
              _activePointerId = event.pointer;
              widget.controller.startStroke(
                _clampToSize(event.localPosition, canvasSize),
              );
            },
            onPointerMove: (PointerMoveEvent event) {
              if (_activePointerId != event.pointer) return;
              widget.controller.appendPoint(
                _clampToSize(event.localPosition, canvasSize),
              );
            },
            onPointerUp: (PointerUpEvent event) {
              if (_activePointerId == event.pointer) {
                _activePointerId = null;
              }
            },
            onPointerCancel: (PointerCancelEvent event) {
              if (_activePointerId == event.pointer) {
                _activePointerId = null;
              }
            },
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: _KanaStrokePainter(
                  controller: widget.controller,
                  strokeColor: widget.strokeColor,
                  strokeWidth: widget.strokeWidth,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _KanaStrokePainter extends CustomPainter {
  final KanaDrawingController controller;
  final Color strokeColor;
  final double strokeWidth;

  _KanaStrokePainter({
    required this.controller,
    required this.strokeColor,
    required this.strokeWidth,
  }) : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final List<List<Offset>> strokes = controller.strokes;
    if (strokes.isEmpty) return;

    final Paint strokePaint = Paint()
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final Paint dotPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    for (final List<Offset> points in strokes) {
      if (points.isEmpty) continue;
      if (points.length == 1) {
        canvas.drawCircle(points.first, strokeWidth / 2, dotPaint);
        continue;
      }
      if (points.length == 2) {
        canvas.drawLine(points[0], points[1], strokePaint);
        continue;
      }

      final Path path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length - 1; i++) {
        final Offset current = points[i];
        final Offset next = points[i + 1];
        final double midX = (current.dx + next.dx) / 2;
        final double midY = (current.dy + next.dy) / 2;
        path.quadraticBezierTo(current.dx, current.dy, midX, midY);
      }
      path.lineTo(points.last.dx, points.last.dy);
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _KanaStrokePainter oldDelegate) {
    return oldDelegate.controller != controller ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Authentic Japanese calligraphy practice grid (*genkouyoushi*):
/// - Dashed vertical & horizontal center crosshairs
/// - Subtle dashed diagonal symmetry guides
class _CalligraphyGridPainter extends CustomPainter {
  final Color lineColor;
  final Color diagonalColor;

  const _CalligraphyGridPainter({
    required this.lineColor,
    required this.diagonalColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint axisPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final Paint diagPaint = Paint()
      ..color = diagonalColor
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;

    // Subtle diagonals
    _drawDashedLine(
      canvas,
      Offset(size.width * 0.08, size.height * 0.08),
      Offset(size.width * 0.92, size.height * 0.92),
      diagPaint,
      dashLength: 5,
      gapLength: 6,
    );
    _drawDashedLine(
      canvas,
      Offset(size.width * 0.92, size.height * 0.08),
      Offset(size.width * 0.08, size.height * 0.92),
      diagPaint,
      dashLength: 5,
      gapLength: 6,
    );

    // Center vertical & horizontal dashed crosshairs
    _drawDashedLine(
      canvas,
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      axisPaint,
      dashLength: 6,
      gapLength: 5,
    );
    _drawDashedLine(
      canvas,
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      axisPaint,
      dashLength: 6,
      gapLength: 5,
    );
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    required double dashLength,
    required double gapLength,
  }) {
    final Offset delta = end - start;
    final double totalLength = delta.distance;
    if (totalLength <= 0) return;

    final Offset unit = delta / totalLength;
    double covered = 0.0;
    while (covered < totalLength) {
      final double nextEnd = math.min(covered + dashLength, totalLength);
      canvas.drawLine(
        start + unit * covered,
        start + unit * nextEnd,
        paint,
      );
      covered = nextEnd + gapLength;
    }
  }

  @override
  bool shouldRepaint(covariant _CalligraphyGridPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.diagonalColor != diagonalColor;
  }
}
