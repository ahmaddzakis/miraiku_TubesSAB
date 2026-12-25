import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/lessons/lesson_models.dart';
import '../../../data/lessons/lesson_session_controller.dart';
import '../../../data/lessons/romaji_policy.dart';
import 'lesson_exercise_header.dart';
import 'lesson_romaji_text.dart';

/// Shared 4-option A–D list used across `choose_meaning`, `kanji_reading`,
/// `orthography`, `fill_blank`, `dialog_blank`, `mini_reading`, and `info_reading`.
class LessonChoiceOptionsList extends StatelessWidget {
  final List<LessonChoiceOption> options;
  final int? selectedIndex;
  final int? correctIndex;
  final bool showFeedback;
  final RomajiDisplayMode romajiMode;
  final bool allowOptionRomaji;
  final bool isDark;
  final String langCode;
  final ValueChanged<int>? onSelect;

  const LessonChoiceOptionsList({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.correctIndex,
    required this.showFeedback,
    required this.romajiMode,
    required this.allowOptionRomaji,
    required this.isDark,
    required this.langCode,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const List<String> letters = ['A', 'B', 'C', 'D'];
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color onPrimaryColor =
        isDark ? AppColors.onPrimaryDark : AppColors.onPrimaryLight;
    final Color successColor =
        isDark ? AppColors.successDark : AppColors.successLight;
    final Color errorColor =
        isDark ? AppColors.errorDark : AppColors.errorLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color surfaceVariant =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final Color defaultBorder =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    return Column(
      children: List.generate(options.length, (i) {
        final LessonChoiceOption option = options[i];
        final String letter = i < letters.length ? letters[i] : '${i + 1}';
        final String label = option.displayText(langCode);
        final bool isSelected = selectedIndex == i;
        final bool isCorrect = correctIndex == i;

        Color borderColor = defaultBorder;
        Color bgColor = surfaceColor;
        Color badgeBg = surfaceVariant;
        Color badgeFg = subTextColor;
        double borderWidth = 1.5;
        IconData? trailingIcon;
        Color? trailingColor;

        if (showFeedback) {
          if (isCorrect) {
            borderColor = successColor;
            bgColor = isDark
                ? AppColors.successContainerDark
                : AppColors.successContainerLight;
            badgeBg = successColor;
            badgeFg = onPrimaryColor;
            borderWidth = 2.0;
            trailingIcon = Icons.check_circle_rounded;
            trailingColor = successColor;
          } else if (isSelected) {
            borderColor = errorColor;
            bgColor = isDark
                ? AppColors.errorContainerDark
                : AppColors.errorContainerLight;
            badgeBg = errorColor;
            badgeFg = onPrimaryColor;
            borderWidth = 2.0;
            trailingIcon = Icons.cancel_rounded;
            trailingColor = errorColor;
          }
        } else if (isSelected) {
          borderColor = primaryColor;
          bgColor = isDark
              ? AppColors.primaryContainerDark
              : AppColors.primaryContainerLight;
          badgeBg = primaryColor;
          badgeFg = onPrimaryColor;
          borderWidth = 2.0;
        }

        final bool showOptRomaji = allowOptionRomaji &&
            option.isJapanese &&
            option.romaji != null &&
            option.romaji!.trim().isNotEmpty &&
            (romajiMode == RomajiDisplayMode.visible ||
                romajiMode == RomajiDisplayMode.dimmed);

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Semantics(
            button: true,
            selected: isSelected,
            label: AppLocalizations.simTestOptionSemantics(
              letter,
              label,
              isSelected,
              langCode,
            ),
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : AppSpacing.animFast,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(color: borderColor, width: borderWidth),
                boxShadow: isSelected && !showFeedback
                    ? AppShadows.buttonSecondary(isDark)
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  onTap: showFeedback || onSelect == null
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          onSelect!(i);
                        },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.minTapTarget + 8,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              letter,
                              style: AppTextStyles.labelLarge.copyWith(
                                color: badgeFg,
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
                                  label,
                                  style: (option.isJapanese
                                          ? AppTextStyles.japaneseBody
                                          : AppTextStyles.bodyLarge)
                                      .copyWith(
                                    color: textColor,
                                    fontWeight: isSelected ||
                                            (showFeedback && isCorrect)
                                        ? FontWeight.w800
                                        : FontWeight.w700,
                                  ),
                                ),
                                if (showOptRomaji) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    option.romaji!.trim(),
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: romajiMode ==
                                              RomajiDisplayMode.dimmed
                                          ? subTextColor.withValues(alpha: 0.58)
                                          : subTextColor,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (trailingIcon != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Icon(trailingIcon, color: trailingColor, size: 22),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Exercise view covering `choose_meaning`, `kanji_reading`, `orthography`,
/// and `fill_blank`.
class ChoiceExerciseView extends StatelessWidget {
  final MaterializedLessonStep step;
  final int? selectedOptionIndex;
  final bool showFeedback;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;
  final ValueChanged<int>? onSelectOption;

  const ChoiceExerciseView({
    super.key,
    required this.step,
    required this.selectedOptionIndex,
    required this.showFeedback,
    required this.romajiMode,
    required this.isDark,
    required this.langCode,
    this.onSelectOption,
  });

  @override
  Widget build(BuildContext context) {
    final LessonExercise exercise = step.exercise;
    final visual = resolveExerciseVisualStyle(exercise.type, isDark: isDark);
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final bool allowPromptRomaji = RomajiPolicy.allowPromptRomaji(exercise.type);
    final bool allowOptionRomaji = RomajiPolicy.allowOptionRomaji(exercise.type);
    final bool isShortSymbolPrompt = exercise.type == LessonExerciseType.kanjiReading &&
        (exercise.promptJp?.length ?? 0) <= 4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          borderColor: visual.color.withValues(alpha: 0.30),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment:
                exercise.type == LessonExerciseType.fillBlank
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
            children: [
              if (exercise.promptJp != null &&
                  exercise.promptJp!.trim().isNotEmpty) ...[
                LessonRomajiText(
                  japaneseText: exercise.promptJp!.trim(),
                  romajiText: allowPromptRomaji ? exercise.promptRomaji : null,
                  mode: allowPromptRomaji
                      ? romajiMode
                      : RomajiDisplayMode.hidden,
                  japaneseStyle: (isShortSymbolPrompt
                          ? AppTextStyles.japaneseHero.copyWith(fontSize: 52)
                          : AppTextStyles.japaneseTitle.copyWith(
                              fontSize: exercise.type ==
                                      LessonExerciseType.fillBlank
                                  ? 22
                                  : 28,
                              fontWeight: FontWeight.w800,
                              height: 1.5,
                            ))
                      .copyWith(color: textColor),
                  textAlign: exercise.type == LessonExerciseType.fillBlank
                      ? TextAlign.start
                      : TextAlign.center,
                  highlightTargetJp: exercise.highlightTargetJp,
                  highlightColor: visual.color,
                  isDark: isDark,
                  showPeekHintLabel: allowPromptRomaji,
                ),
                if (exercise.promptKana != null &&
                    exercise.promptKana!.trim().isNotEmpty &&
                    exercise.type != LessonExerciseType.kanjiReading &&
                    exercise.promptKana!.trim() !=
                        exercise.promptJp!.trim()) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    exercise.promptKana!.trim(),
                    textAlign: exercise.type == LessonExerciseType.fillBlank
                        ? TextAlign.start
                        : TextAlign.center,
                    style: AppTextStyles.japaneseBody.copyWith(
                      color: visual.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
              if (exercise.promptText != null &&
                  exercise.promptText!.isValid) ...[
                if (exercise.promptJp != null &&
                    exercise.promptJp!.trim().isNotEmpty)
                  const SizedBox(height: AppSpacing.sm),
                Text(
                  exercise.promptText!.forLang(langCode),
                  textAlign: exercise.type == LessonExerciseType.fillBlank
                      ? TextAlign.start
                      : TextAlign.center,
                  style: (exercise.promptJp == null
                          ? AppTextStyles.headlineMedium.copyWith(
                              color: textColor,
                              fontWeight: FontWeight.w900,
                            )
                          : AppTextStyles.bodyMedium.copyWith(
                              color: subTextColor,
                              fontWeight: FontWeight.w600,
                            )),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        LessonChoiceOptionsList(
          options: step.displayedOptions,
          selectedIndex: selectedOptionIndex,
          correctIndex: step.displayedCorrectOptionIndex,
          showFeedback: showFeedback,
          romajiMode: romajiMode,
          allowOptionRomaji: allowOptionRomaji,
          isDark: isDark,
          langCode: langCode,
          onSelect: onSelectOption,
        ),
      ],
    );
  }
}
