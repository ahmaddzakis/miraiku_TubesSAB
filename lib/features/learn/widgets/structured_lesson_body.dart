import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/game_manager.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../data/lessons/lesson_session_controller.dart';
import '../../../data/lessons/romaji_policy.dart';
import '../../../data/lessons/unit_quiz_session_controller.dart';
import '../../../data/simulation/simulation_models.dart';
import '../../simulation/widgets/exam_shared_widgets.dart';
import 'lesson_feedback_panel.dart';
import 'lesson_summary_view.dart';
import 'reading_exercise_views.dart';

/// Shared minimal lesson header: close (`×`), smooth progress bar, and hearts badge.
class LessonSessionHeader extends StatelessWidget {
  final double progress;
  final int hearts;
  final bool isDark;
  final String langCode;
  final VoidCallback onClosePressed;

  const LessonSessionHeader({
    super.key,
    required this.progress,
    required this.hearts,
    required this.isDark,
    required this.langCode,
    required this.onClosePressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: AppLocalizations.exitLabel(langCode),
                child: IconButton(
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTapTarget,
                    minHeight: AppSpacing.minTapTarget,
                  ),
                  icon: Icon(Icons.close_rounded, color: subTextColor, size: 26),
                  onPressed: onClosePressed,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppProgressBar(
                  progress: progress,
                  color: primaryColor,
                  height: 11,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppBadge(
                label: '$hearts',
                icon: Icons.favorite_rounded,
                color: AppColors.heartCrimson,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Complete scaffolded lesson flow UI driven by [LessonSessionController].
class StructuredLessonFlowView extends StatelessWidget {
  final LessonSessionController controller;
  final int unitId;
  final int currentStars;
  final bool isDark;
  final String langCode;
  final bool forceShowRomaji;
  final VoidCallback onRequestExit;
  final Future<void> Function(LessonFeedbackSnapshot feedback) onGradedFeedback;
  final VoidCallback onLessonDone;

  const StructuredLessonFlowView({
    super.key,
    required this.controller,
    required this.unitId,
    required this.currentStars,
    required this.isDark,
    required this.langCode,
    required this.forceShowRomaji,
    required this.onRequestExit,
    required this.onGradedFeedback,
    required this.onLessonDone,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, globalHearts, globalStreak]),
      builder: (context, _) {
        if (controller.isCompleted) {
          return LessonSummaryView(
            isUnitQuiz: false,
            xpEarned: controller.xpEarned,
            accuracyPercent: controller.accuracyPercent,
            streakCount: globalStreak.value,
            newStarsCount: (currentStars + 1).clamp(0, 3),
            learnedVocab: controller.learnedVocab,
            isDark: isDark,
            langCode: langCode,
            onDone: onLessonDone,
          );
        }

        final RomajiDisplayMode romajiMode = RomajiPolicy.resolve(
          unitId: unitId,
          isUnitQuiz: false,
          forceShowRomajiSetting: forceShowRomaji,
        );

        final LessonFeedbackSnapshot? feedback = controller.lastFeedback;
        final bool inFeedback =
            controller.phase == LessonStepPhase.feedback && feedback != null;

        return Column(
          children: [
            LessonSessionHeader(
              progress: controller.progress,
              hearts: globalHearts.value,
              isDark: isDark,
              langCode: langCode,
              onClosePressed: onRequestExit,
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: LessonExerciseRenderer(
                      controller: controller,
                      romajiMode: romajiMode,
                      isDark: isDark,
                      langCode: langCode,
                    ),
                  ),
                ),
              ),
            ),
            if (inFeedback)
              LessonFeedbackPanel(
                isCorrect: feedback.isCorrect,
                wasSkipped: feedback.wasSkipped,
                correctAnswer: feedback.correctAnswerForLang(langCode),
                explanationText: feedback.explanation?.forLang(langCode),
                queuedForRetry: feedback.queuedForRetry,
                isDark: isDark,
                langCode: langCode,
                onContinue: controller.continueAfterFeedback,
              )
            else
              LessonActionBottomBar(
                isGraded: controller.currentExercise.isGraded,
                canCheck: controller.canCheck,
                canSkip: controller.canSkip,
                isDark: isDark,
                langCode: langCode,
                onPrimaryPressed: () async {
                  final LessonFeedbackSnapshot? snap =
                      controller.submitOrAdvance();
                  if (snap != null) {
                    await onGradedFeedback(snap);
                  }
                },
                onSkipPressed: () async {
                  final LessonFeedbackSnapshot? snap = controller.skipCurrent();
                  if (snap != null) {
                    await onGradedFeedback(snap);
                  }
                },
              ),
          ],
        );
      },
    );
  }
}

/// Complete Unit Quiz flow UI (10 mixed JLPT-format questions, untimed, instant
/// feedback) reusing Simulation's [ExamPassageCard], [ExamQuestionCardV2], and
/// [AnswerOptionTile].
class UnitQuizFlowView extends StatelessWidget {
  final UnitQuizSessionController controller;
  final bool isDark;
  final String langCode;
  final VoidCallback onRequestExit;
  final Future<void> Function(UnitQuizFeedbackSnapshot feedback)
      onGradedFeedback;
  final VoidCallback onQuizDone;

  const UnitQuizFlowView({
    super.key,
    required this.controller,
    required this.isDark,
    required this.langCode,
    required this.onRequestExit,
    required this.onGradedFeedback,
    required this.onQuizDone,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;

    return ListenableBuilder(
      listenable: Listenable.merge([controller, globalHearts, globalStreak]),
      builder: (context, _) {
        if (controller.isCompleted) {
          return LessonSummaryView(
            isUnitQuiz: true,
            xpEarned: controller.xpEarned,
            accuracyPercent: controller.accuracyPercent,
            streakCount: globalStreak.value,
            newStarsCount: 1,
            learnedVocab: const [],
            isDark: isDark,
            langCode: langCode,
            onDone: onQuizDone,
          );
        }

        final GeneratedExamQuestion current = controller.currentQuestion;
        final ExamPassage? passage = controller.currentPassage;
        final bool isVocab = current.section == ExamSectionId.vocab;
        final Color accentColor = isVocab ? primaryColor : secondaryColor;
        final UnitQuizFeedbackSnapshot? feedback = controller.lastFeedback;
        final bool inFeedback =
            controller.phase == LessonStepPhase.feedback && feedback != null;

        return Column(
          children: [
            LessonSessionHeader(
              progress: controller.progress,
              hearts: globalHearts.value,
              isDark: isDark,
              langCode: langCode,
              onClosePressed: onRequestExit,
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xs,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: AppBadge(
                                label: AppLocalizations.unitQuizBadgeLabel(
                                  langCode,
                                ),
                                icon: Icons.workspace_premium_rounded,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '${controller.currentIndex + 1}/${controller.totalQuestions}',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (passage != null) ...[
                          ExamPassageCard(
                            passage: passage,
                            headerLabel: passage.infoTable != null
                                ? AppLocalizations.simInfoCardHeader(langCode)
                                : AppLocalizations.simPassageCardHeader(
                                    langCode,
                                  ),
                            accentColor: accentColor,
                            isDark: isDark,
                            activeBlankNumber:
                                current.type == ExamQuestionType.textGrammar
                                    ? current.question.passageOrder
                                    : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        ExamQuestionCardV2(
                          questionNumber: controller.currentIndex + 1,
                          question: current.question,
                          typeLabel: AppLocalizations.simQuestionTypeShortLabel(
                            current.type.storageKey,
                            langCode,
                          ),
                          accentColor: accentColor,
                          isDark: isDark,
                          starHintText: current.question.starSentence != null
                              ? AppLocalizations.simStarInstructionHint(
                                  langCode,
                                )
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ...List.generate(4, (i) {
                          const List<String> letters = ['A', 'B', 'C', 'D'];
                          final String optText = current.shuffledOptions[i];
                          final bool isSelected =
                              controller.selectedOptionIndex == i;
                          return AnswerOptionTile(
                            mode: inFeedback
                                ? ExamDisplayMode.review
                                : ExamDisplayMode.exam,
                            index: i,
                            text: optText,
                            isDark: isDark,
                            isSelected: isSelected,
                            isCorrectOption: i == current.correctAnswerIndex,
                            semanticLabel:
                                AppLocalizations.simTestOptionSemantics(
                              letters[i],
                              optText,
                              isSelected,
                              langCode,
                            ),
                            onTap: inFeedback
                                ? null
                                : () {
                                    HapticFeedback.selectionClick();
                                    controller.selectOption(i);
                                  },
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (inFeedback)
              LessonFeedbackPanel(
                isCorrect: feedback.isCorrect,
                wasSkipped: feedback.wasSkipped,
                correctAnswer: feedback.correctOptionText,
                explanationText: feedback.explanation.forLang(langCode),
                queuedForRetry: false,
                isDark: isDark,
                langCode: langCode,
                onContinue: controller.continueAfterFeedback,
              )
            else
              LessonActionBottomBar(
                isGraded: true,
                canCheck: controller.canCheck,
                canSkip: controller.canSkip,
                isDark: isDark,
                langCode: langCode,
                onPrimaryPressed: () async {
                  final UnitQuizFeedbackSnapshot? snap =
                      controller.submitAnswer();
                  if (snap != null) {
                    await onGradedFeedback(snap);
                  }
                },
                onSkipPressed: () async {
                  final UnitQuizFeedbackSnapshot? snap =
                      controller.skipCurrent();
                  if (snap != null) {
                    await onGradedFeedback(snap);
                  }
                },
              ),
          ],
        );
      },
    );
  }
}
