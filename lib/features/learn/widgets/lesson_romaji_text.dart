import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/lessons/romaji_policy.dart';

/// Displays Japanese text paired with gradual Romaji support governed by
/// [RomajiDisplayMode]:
/// - [RomajiDisplayMode.visible]: crisp romaji always shown (Unit 1 / setting ON).
/// - [RomajiDisplayMode.dimmed]: softly muted romaji (Unit 2).
/// - [RomajiDisplayMode.tapToPeek]: hidden until user taps the Japanese text,
///   then briefly reveals romaji for 2.6 seconds (Units 3–4).
/// - [RomajiDisplayMode.hidden]: romaji never rendered (Unit Quiz / reading drills).
class LessonRomajiText extends StatefulWidget {
  final String japaneseText;
  final String? romajiText;
  final RomajiDisplayMode mode;
  final TextStyle japaneseStyle;
  final TextAlign textAlign;
  final String? highlightTargetJp;
  final Color? highlightColor;
  final bool isDark;
  final bool showPeekHintLabel;

  const LessonRomajiText({
    super.key,
    required this.japaneseText,
    this.romajiText,
    required this.mode,
    required this.japaneseStyle,
    required this.isDark,
    this.textAlign = TextAlign.start,
    this.highlightTargetJp,
    this.highlightColor,
    this.showPeekHintLabel = false,
  });

  @override
  State<LessonRomajiText> createState() => _LessonRomajiTextState();
}

class _LessonRomajiTextState extends State<LessonRomajiText> {
  bool _isPeeking = false;
  Timer? _peekTimer;

  bool get _hasRomaji =>
      widget.romajiText != null && widget.romajiText!.trim().isNotEmpty;

  @override
  void didUpdateWidget(covariant LessonRomajiText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.japaneseText != widget.japaneseText ||
        oldWidget.romajiText != widget.romajiText ||
        oldWidget.mode != widget.mode) {
      _peekTimer?.cancel();
      _isPeeking = false;
    }
  }

  @override
  void dispose() {
    _peekTimer?.cancel();
    super.dispose();
  }

  void _triggerPeek() {
    if (!_hasRomaji || widget.mode != RomajiDisplayMode.tapToPeek) return;
    _peekTimer?.cancel();
    if (_isPeeking) {
      setState(() => _isPeeking = false);
      return;
    }
    setState(() => _isPeeking = true);
    _peekTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) {
        setState(() => _isPeeking = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color subTextColor = widget.isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color primaryColor =
        widget.isDark ? AppColors.primaryDark : AppColors.primaryLight;

    final Widget jpWidget = buildFormattedJapaneseText(
      text: widget.japaneseText,
      baseStyle: widget.japaneseStyle,
      textAlign: widget.textAlign,
      highlightTargetJp: widget.highlightTargetJp,
      highlightColor: widget.highlightColor ?? primaryColor,
      isDark: widget.isDark,
    );

    final bool canTapPeek =
        _hasRomaji && widget.mode == RomajiDisplayMode.tapToPeek;

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        jpWidget,
        if (_hasRomaji && widget.mode == RomajiDisplayMode.visible) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            widget.romajiText!.trim(),
            textAlign: widget.textAlign,
            style: AppTextStyles.bodyMedium.copyWith(
              color: subTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ] else if (_hasRomaji && widget.mode == RomajiDisplayMode.dimmed) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            widget.romajiText!.trim(),
            textAlign: widget.textAlign,
            style: AppTextStyles.bodyMedium.copyWith(
              color: subTextColor.withValues(alpha: 0.58),
              fontWeight: FontWeight.w600,
            ),
          ),
        ] else if (canTapPeek) ...[
          const SizedBox(height: AppSpacing.xxs),
          AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : AppSpacing.animFast,
            child: _isPeeking
                ? Text(
                    widget.romajiText!.trim(),
                    key: const ValueKey('romaji_peek_visible'),
                    textAlign: widget.textAlign,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : widget.showPeekHintLabel
                    ? Row(
                        key: const ValueKey('romaji_peek_hint'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.touch_app_rounded,
                            size: 13,
                            color: subTextColor.withValues(alpha: 0.72),
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Flexible(
                            child: Text(
                              AppLocalizations.lessonTapToPeekRomajiHint(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: subTextColor.withValues(alpha: 0.78),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(key: ValueKey('romaji_peek_empty')),
          ),
        ],
      ],
    );

    if (!canTapPeek) return content;

    return Semantics(
      button: true,
      hint: AppLocalizations.lessonTapToPeekRomajiHint(),
      child: InkWell(
        onTap: _triggerPeek,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xxs,
            horizontal: AppSpacing.xxs,
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Renders Japanese sentences with crisp visual styling for either:
/// - blank slots (`（　　）` / `（　）` / `___`), styled as an inline pill, OR
/// - an underlined [highlightTargetJp] substring (for kanji reading / orthography).
Widget buildFormattedJapaneseText({
  required String text,
  required TextStyle baseStyle,
  required Color highlightColor,
  required bool isDark,
  TextAlign textAlign = TextAlign.start,
  String? highlightTargetJp,
}) {
  if (highlightTargetJp != null && highlightTargetJp.isNotEmpty) {
    final int idx = text.indexOf(highlightTargetJp);
    if (idx >= 0) {
      return RichText(
        textAlign: textAlign,
        text: TextSpan(
          style: baseStyle,
          children: [
            TextSpan(text: text.substring(0, idx)),
            TextSpan(
              text: highlightTargetJp,
              style: baseStyle.copyWith(
                color: highlightColor,
                decoration: TextDecoration.underline,
                decorationColor: highlightColor,
                decorationThickness: 2.2,
              ),
            ),
            TextSpan(text: text.substring(idx + highlightTargetJp.length)),
          ],
        ),
      );
    }
  }

  final RegExp blankRegex = RegExp(r'（[\s　]*）|___|＿＿');
  final Match? blankMatch = blankRegex.firstMatch(text);
  if (blankMatch != null) {
    final String before = text.substring(0, blankMatch.start);
    final String after = text.substring(blankMatch.end);
    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        style: baseStyle,
        children: [
          if (before.isNotEmpty) TextSpan(text: before),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: highlightColor.withValues(alpha: isDark ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: highlightColor, width: 1.5),
              ),
              child: Text(
                '　　',
                style: AppTextStyles.labelLarge.copyWith(
                  color: highlightColor,
                ),
              ),
            ),
          ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
    );
  }

  return Text(
    text,
    textAlign: textAlign,
    style: baseStyle,
  );
}
