import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/lessons/lesson_models.dart';
import '../../../data/lessons/lesson_session_controller.dart';
import '../../../data/lessons/romaji_policy.dart';
import 'choice_exercise_view.dart';
import 'lesson_romaji_text.dart';

/// Mini conversation exercise (`dialog_blank`) displaying 2–3 speech bubbles
/// (sparingly using the Mochi mascot avatar) and 4 Japanese choices.
class DialogBlankExerciseView extends StatelessWidget {
  final MaterializedLessonStep step;
  final int? selectedOptionIndex;
  final bool showFeedback;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;
  final ValueChanged<int>? onSelectOption;

  const DialogBlankExerciseView({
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
    final List<DialogTurn> turns = step.exercise.dialogTurns ?? const [];
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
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
          borderColor: secondaryColor.withValues(alpha: 0.30),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(turns.length, (i) {
              final DialogTurn turn = turns[i];
              final bool isRightAligned = !turn.isMochi && i.isOdd;
              final Color bubbleColor = turn.isMochi
                  ? (isDark
                      ? AppColors.primaryContainerDark.withValues(alpha: 0.45)
                      : AppColors.primaryContainerLight.withValues(alpha: 0.65))
                  : surfaceVariant;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: i == turns.length - 1 ? 0 : AppSpacing.md,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: isRightAligned
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    if (!isRightAligned) ...[
                      _buildAvatar(
                        turn,
                        accentColor: turn.isMochi ? primaryColor : secondaryColor,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: bubbleColor,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLg,
                          ),
                          border: Border.all(
                            color: turn.isMochi
                                ? primaryColor.withValues(alpha: 0.30)
                                : borderColor,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              turn.speaker,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: turn.isMochi
                                    ? primaryColor
                                    : secondaryColor,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            LessonRomajiText(
                              japaneseText: turn.textJp,
                              romajiText: turn.romaji,
                              mode: romajiMode,
                              japaneseStyle: AppTextStyles.japaneseBody.copyWith(
                                color: textColor,
                                fontWeight: FontWeight.w800,
                              ),
                              highlightColor: primaryColor,
                              isDark: isDark,
                              showPeekHintLabel: i == 0,
                            ),
                            if (turn.contextHint != null) ...[
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                turn.contextHint!.forLang(langCode),
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: subTextColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (isRightAligned) ...[
                      const SizedBox(width: AppSpacing.sm),
                      _buildAvatar(turn, accentColor: secondaryColor),
                    ],
                  ],
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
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

  Widget _buildAvatar(DialogTurn turn, {required Color accentColor}) {
    if (turn.isMochi) {
      return Container(
        width: 38,
        height: 38,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: isDark ? 0.2 : 0.14),
          shape: BoxShape.circle,
        ),
        child: Image.asset(
          'assets/images/mochi_menyapa.png',
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Icon(
            Icons.sentiment_satisfied_rounded,
            size: 20,
            color: accentColor,
          ),
        ),
      );
    }

    final String initial = turn.speaker.trim().isNotEmpty
        ? turn.speaker.trim().characters.first.toUpperCase()
        : '?';

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: isDark ? 0.2 : 0.14),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: AppTextStyles.labelLarge.copyWith(
          color: accentColor,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
