import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/lessons/lesson_models.dart';
import '../../../data/lessons/romaji_policy.dart';
import 'lesson_romaji_text.dart';

/// Tap-to-flip introduction card (`intro_card`) presenting up to 5 new words
/// before graded practice.
class IntroFlipCardView extends StatefulWidget {
  final List<VocabIntroItem> items;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;

  const IntroFlipCardView({
    super.key,
    required this.items,
    required this.romajiMode,
    required this.isDark,
    required this.langCode,
  });

  @override
  State<IntroFlipCardView> createState() => _IntroFlipCardViewState();
}

class _IntroFlipCardViewState extends State<IntroFlipCardView> {
  int _activeIndex = 0;
  bool _isFlipped = false;

  @override
  void didUpdateWidget(covariant IntroFlipCardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _activeIndex = 0;
      _isFlipped = false;
    }
  }

  void _selectIndex(int index) {
    if (index < 0 || index >= widget.items.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      _activeIndex = index;
      _isFlipped = false;
    });
  }

  void _toggleFlip() {
    HapticFeedback.lightImpact();
    setState(() => _isFlipped = !_isFlipped);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final VocabIntroItem item = widget.items[_activeIndex];
    final Color textColor =
        widget.isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor = widget.isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color primaryColor =
        widget.isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color accentColor =
        widget.isDark ? AppColors.accentDark : AppColors.accentLight;
    final Color surfaceVariant = widget.isDark
        ? AppColors.surfaceVariantDark
        : AppColors.surfaceVariantLight;
    final Color borderColor =
        widget.isDark ? AppColors.borderDark : AppColors.borderLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.items.length > 1) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppBadge(
                label: AppLocalizations.lessonIntroCardCounter(
                  _activeIndex + 1,
                  widget.items.length,
                  widget.langCode,
                ),
                color: accentColor,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(widget.items.length, (i) {
                  final bool active = i == _activeIndex;
                  return Semantics(
                    button: true,
                    selected: active,
                    label: AppLocalizations.lessonIntroCardCounter(
                      i + 1,
                      widget.items.length,
                      widget.langCode,
                    ),
                    child: InkWell(
                      onTap: () => _selectIndex(i),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : AppSpacing.animFast,
                          width: active ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active ? primaryColor : borderColor,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        Semantics(
          button: true,
          label: AppLocalizations.lessonTapToFlipHint(widget.langCode),
          child: AppCard(
            onTap: _toggleFlip,
            borderColor: _isFlipped
                ? primaryColor.withValues(alpha: 0.45)
                : accentColor.withValues(alpha: 0.35),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            child: AnimatedSwitcher(
              duration: reduceMotion ? Duration.zero : AppSpacing.animNormal,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.96, end: 1.0).animate(animation),
                  child: child,
                ),
              ),
              child: _isFlipped
                  ? _buildBackFace(
                      item,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      primaryColor: primaryColor,
                      surfaceVariant: surfaceVariant,
                      borderColor: borderColor,
                    )
                  : _buildFrontFace(
                      item,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      accentColor: accentColor,
                    ),
            ),
          ),
        ),

        if (widget.items.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    height: AppSpacing.minTapTarget,
                    child: TextButton.icon(
                      onPressed: _activeIndex > 0
                          ? () => _selectIndex(_activeIndex - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                      label: Text(
                        AppLocalizations.kanaStrokePrev(widget.langCode),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLarge,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    height: AppSpacing.minTapTarget,
                    child: TextButton.icon(
                      onPressed: _activeIndex < widget.items.length - 1
                          ? () => _selectIndex(_activeIndex + 1)
                          : null,
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.chevron_right_rounded),
                      label: Text(
                        AppLocalizations.kanaStrokeNext(widget.langCode),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLarge,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFrontFace(
    VocabIntroItem item, {
    required Color textColor,
    required Color subTextColor,
    required Color accentColor,
  }) {
    final bool hasKanji = item.hasDistinctKanji;
    return Column(
      key: ValueKey('intro_front_$_activeIndex'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasKanji) ...[
          Text(
            item.kanji!.trim(),
            textAlign: TextAlign.center,
            style: AppTextStyles.japaneseHero.copyWith(
              fontSize: 52,
              color: textColor,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          LessonRomajiText(
            japaneseText: item.kana,
            romajiText: item.romaji,
            mode: widget.romajiMode == RomajiDisplayMode.hidden
                ? RomajiDisplayMode.dimmed
                : widget.romajiMode,
            japaneseStyle: AppTextStyles.japaneseTitle.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
            isDark: widget.isDark,
            showPeekHintLabel: true,
          ),
        ] else ...[
          LessonRomajiText(
            japaneseText: item.kana,
            romajiText: item.romaji,
            mode: widget.romajiMode == RomajiDisplayMode.hidden
                ? RomajiDisplayMode.dimmed
                : widget.romajiMode,
            japaneseStyle: AppTextStyles.japaneseTitle.copyWith(
              fontSize: 34,
              color: textColor,
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
            isDark: widget.isDark,
            showPeekHintLabel: true,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flip_rounded, size: 16, color: subTextColor),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                AppLocalizations.lessonTapToFlipHint(widget.langCode),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelMedium.copyWith(
                  color: subTextColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBackFace(
    VocabIntroItem item, {
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required Color surfaceVariant,
    required Color borderColor,
  }) {
    return Column(
      key: ValueKey('intro_back_$_activeIndex'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.hasDistinctKanji
              ? '${item.kanji!.trim()} • ${item.kana}'
              : item.kana,
          textAlign: TextAlign.center,
          style: AppTextStyles.japaneseBody.copyWith(
            color: primaryColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          item.meaning.forLang(widget.langCode),
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineMedium.copyWith(
            color: textColor,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          item.romaji,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: subTextColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (item.exampleJp != null && item.exampleJp!.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: surfaceVariant,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.lessonIntroExampleLabel(widget.langCode),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: primaryColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                LessonRomajiText(
                  japaneseText: item.exampleJp!,
                  romajiText: item.exampleRomaji,
                  mode: widget.romajiMode,
                  japaneseStyle: AppTextStyles.japaneseBody.copyWith(
                    color: textColor,
                  ),
                  isDark: widget.isDark,
                ),
                if (item.exampleMeaning != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.exampleMeaning!.forLang(widget.langCode),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: subTextColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
