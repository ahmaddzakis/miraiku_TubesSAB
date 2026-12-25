import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/lessons/lesson_models.dart';
import '../../../data/lessons/lesson_session_controller.dart';
import '../../../data/lessons/romaji_policy.dart';
import '../../../data/simulation/simulation_models.dart';
import 'choice_exercise_view.dart';
import 'dialog_blank_exercise_view.dart';
import 'grammar_tip_card_view.dart';
import 'intro_flip_card_view.dart';
import 'lesson_exercise_header.dart';
import 'lesson_romaji_text.dart';
import 'match_pairs_exercise_view.dart';
import 'word_bank_exercise_view.dart';

/// Mini reading comprehension view (`mini_reading`) displaying 1–3 Japanese
/// sentences, a concise comprehension question, and 4 options.
class MiniReadingExerciseView extends StatelessWidget {
  final MaterializedLessonStep step;
  final int? selectedOptionIndex;
  final bool showFeedback;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;
  final ValueChanged<int>? onSelectOption;

  const MiniReadingExerciseView({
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
    final MiniReadingPassage? passage = step.exercise.readingPassage;
    if (passage == null) return const SizedBox.shrink();

    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          borderColor: secondaryColor.withValues(alpha: 0.30),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.menu_book_rounded, size: 16, color: secondaryColor),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      passage.titleJp != null
                          ? '${AppLocalizations.lessonReadingCardHeader(langCode)} • ${passage.titleJp}'
                          : AppLocalizations.lessonReadingCardHeader(langCode),
                      style: AppTextStyles.labelMedium.copyWith(
                        color: secondaryColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              LessonRomajiText(
                japaneseText: passage.bodyJp,
                romajiText: passage.bodyRomaji,
                mode: romajiMode,
                japaneseStyle: AppTextStyles.japaneseBody.copyWith(
                  color: textColor,
                  height: 1.7,
                ),
                isDark: isDark,
                showPeekHintLabel: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildQuestionPrompt(textColor),
        const SizedBox(height: AppSpacing.md),
        LessonChoiceOptionsList(
          options: step.displayedOptions,
          selectedIndex: selectedOptionIndex,
          correctIndex: step.displayedCorrectOptionIndex,
          showFeedback: showFeedback,
          romajiMode: romajiMode,
          allowOptionRomaji: true,
          isDark: isDark,
          langCode: langCode,
          onSelect: onSelectOption,
        ),
      ],
    );
  }

  Widget _buildQuestionPrompt(Color textColor) {
    final LessonExercise exercise = step.exercise;
    if (exercise.promptText != null && exercise.promptText!.isValid) {
      return Text(
        exercise.promptText!.forLang(langCode),
        style: AppTextStyles.titleMedium.copyWith(
          color: textColor,
          fontWeight: FontWeight.w800,
        ),
      );
    }
    if (exercise.promptJp != null && exercise.promptJp!.trim().isNotEmpty) {
      return LessonRomajiText(
        japaneseText: exercise.promptJp!.trim(),
        romajiText: exercise.promptRomaji,
        mode: romajiMode,
        japaneseStyle: AppTextStyles.japaneseBody.copyWith(
          color: textColor,
          fontWeight: FontWeight.w800,
        ),
        isDark: isDark,
      );
    }
    return const SizedBox.shrink();
  }
}

/// Schedule / notice lookup view (`info_reading`) using the same clean
/// structured table style as JLPT N5 Simulation's `infoRetrieval`.
class InfoReadingExerciseView extends StatelessWidget {
  final MaterializedLessonStep step;
  final int? selectedOptionIndex;
  final bool showFeedback;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;
  final ValueChanged<int>? onSelectOption;

  const InfoReadingExerciseView({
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
    final ExamInfoTable? table = step.exercise.infoTable;
    if (table == null) return const SizedBox.shrink();

    final Color accentColor =
        isDark ? AppColors.accentDark : AppColors.accentLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color surfaceVariant =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          borderColor: accentColor.withValues(alpha: 0.35),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.table_chart_outlined, size: 16, color: accentColor),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      AppLocalizations.simInfoCardHeader(langCode),
                      style: AppTextStyles.labelMedium.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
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
                      table.headingJp,
                      style: AppTextStyles.japaneseBody.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (table.subtitleJp != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        table.subtitleJp!,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: subTextColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    ...table.rows.map(
                      (row) => Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: borderColor)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Text(
                                row.labelJp,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    row.valueJp,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: textColor,
                                    ),
                                  ),
                                  if (row.noteJp != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      row.noteJp!,
                                      style: AppTextStyles.labelMedium.copyWith(
                                        color: accentColor,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (table.footerNoteJp != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        table.footerNoteJp!,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: subTextColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (step.exercise.promptText != null &&
            step.exercise.promptText!.isValid) ...[
          Text(
            step.exercise.promptText!.forLang(langCode),
            style: AppTextStyles.titleMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ] else if (step.exercise.promptJp != null &&
            step.exercise.promptJp!.trim().isNotEmpty) ...[
          LessonRomajiText(
            japaneseText: step.exercise.promptJp!.trim(),
            romajiText: step.exercise.promptRomaji,
            mode: romajiMode,
            japaneseStyle: AppTextStyles.japaneseBody.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        LessonChoiceOptionsList(
          options: step.displayedOptions,
          selectedIndex: selectedOptionIndex,
          correctIndex: step.displayedCorrectOptionIndex,
          showFeedback: showFeedback,
          romajiMode: romajiMode,
          allowOptionRomaji: true,
          isDark: isDark,
          langCode: langCode,
          onSelect: onSelectOption,
        ),
      ],
    );
  }
}

/// Unified modular renderer for any [MaterializedLessonStep] in the lesson engine.
class LessonExerciseRenderer extends StatelessWidget {
  final LessonSessionController controller;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;

  const LessonExerciseRenderer({
    super.key,
    required this.controller,
    required this.romajiMode,
    required this.isDark,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    final MaterializedLessonStep step = controller.currentStep;
    final LessonExercise exercise = step.exercise;
    final bool showFeedback = controller.phase == LessonStepPhase.feedback;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LessonExerciseBadgeHeader(
          exercise: exercise,
          isRetry: step.isRetry,
          isDark: isDark,
          langCode: langCode,
        ),
        const SizedBox(height: AppSpacing.lg),
        switch (exercise.type) {
          LessonExerciseType.introCard => IntroFlipCardView(
              items: exercise.introItems ?? const [],
              romajiMode: romajiMode,
              isDark: isDark,
              langCode: langCode,
            ),
          LessonExerciseType.grammarTip => exercise.grammarTip != null
              ? GrammarTipCardView(
                  tip: exercise.grammarTip!,
                  romajiMode: romajiMode,
                  isDark: isDark,
                  langCode: langCode,
                )
              : const SizedBox.shrink(),
          LessonExerciseType.chooseMeaning ||
          LessonExerciseType.kanjiReading ||
          LessonExerciseType.orthography ||
          LessonExerciseType.fillBlank =>
            ChoiceExerciseView(
              step: step,
              selectedOptionIndex: controller.selectedOptionIndex,
              showFeedback: showFeedback,
              romajiMode: romajiMode,
              isDark: isDark,
              langCode: langCode,
              onSelectOption: controller.selectOption,
            ),
          LessonExerciseType.wordBank => WordBankExerciseView(
              step: step,
              selectedTokens: controller.selectedWordTokens,
              showFeedback: showFeedback,
              isCorrect: controller.lastFeedback?.isCorrect ?? false,
              romajiMode: romajiMode,
              isDark: isDark,
              langCode: langCode,
              onTapPoolToken: controller.tapWordPoolToken,
              onTapSelectedIndex: controller.removeSelectedWordTokenAt,
            ),
          LessonExerciseType.matchPairs => MatchPairsExerciseView(
              step: step,
              pendingLeftId: controller.pendingLeftMatchId,
              pendingRightId: controller.pendingRightMatchId,
              linkedPairs: controller.linkedPairs,
              showFeedback: showFeedback,
              romajiMode: romajiMode,
              isDark: isDark,
              langCode: langCode,
              onTapLeft: controller.tapLeftMatchItem,
              onTapRight: controller.tapRightMatchItem,
            ),
          LessonExerciseType.dialogBlank => DialogBlankExerciseView(
              step: step,
              selectedOptionIndex: controller.selectedOptionIndex,
              showFeedback: showFeedback,
              romajiMode: romajiMode,
              isDark: isDark,
              langCode: langCode,
              onSelectOption: controller.selectOption,
            ),
          LessonExerciseType.miniReading => MiniReadingExerciseView(
              step: step,
              selectedOptionIndex: controller.selectedOptionIndex,
              showFeedback: showFeedback,
              romajiMode: romajiMode,
              isDark: isDark,
              langCode: langCode,
              onSelectOption: controller.selectOption,
            ),
          LessonExerciseType.infoReading => InfoReadingExerciseView(
              step: step,
              selectedOptionIndex: controller.selectedOptionIndex,
              showFeedback: showFeedback,
              romajiMode: romajiMode,
              isDark: isDark,
              langCode: langCode,
              onSelectOption: controller.selectOption,
            ),
        },
      ],
    );
  }
}
