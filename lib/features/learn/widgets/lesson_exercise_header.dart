import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../data/lessons/lesson_models.dart';

/// Resolves the semantic accent color and icon for each [LessonExerciseType]
/// using centralized [AppColors] tokens.
({Color color, IconData icon}) resolveExerciseVisualStyle(
  LessonExerciseType type, {
  required bool isDark,
}) {
  final Color primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;
  final Color secondary =
      isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
  final Color accent = isDark ? AppColors.accentDark : AppColors.accentLight;
  final Color kanji = isDark ? AppColors.kanjiPurpleDark : AppColors.kanjiPurple;
  final Color success = isDark ? AppColors.successDark : AppColors.successLight;

  switch (type) {
    case LessonExerciseType.introCard:
      return (color: accent, icon: Icons.auto_awesome_rounded);
    case LessonExerciseType.grammarTip:
      return (color: secondary, icon: Icons.lightbulb_outline_rounded);
    case LessonExerciseType.chooseMeaning:
      return (color: primary, icon: Icons.translate_rounded);
    case LessonExerciseType.kanjiReading:
      return (color: kanji, icon: Icons.font_download_rounded);
    case LessonExerciseType.orthography:
      return (color: kanji, icon: Icons.edit_note_rounded);
    case LessonExerciseType.fillBlank:
      return (color: primary, icon: Icons.short_text_rounded);
    case LessonExerciseType.wordBank:
      return (color: secondary, icon: Icons.extension_rounded);
    case LessonExerciseType.matchPairs:
      return (color: success, icon: Icons.compare_arrows_rounded);
    case LessonExerciseType.dialogBlank:
      return (color: secondary, icon: Icons.chat_bubble_outline_rounded);
    case LessonExerciseType.miniReading:
      return (color: secondary, icon: Icons.menu_book_rounded);
    case LessonExerciseType.infoReading:
      return (color: accent, icon: Icons.table_chart_outlined);
  }
}

/// Compact colored type badge + optional retry pill + 1-line instruction shown
/// at the top of every lesson step.
class LessonExerciseBadgeHeader extends StatelessWidget {
  final LessonExercise exercise;
  final bool isRetry;
  final bool isDark;
  final String langCode;

  const LessonExerciseBadgeHeader({
    super.key,
    required this.exercise,
    required this.isRetry,
    required this.isDark,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    final style = resolveExerciseVisualStyle(exercise.type, isDark: isDark);
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color warningColor =
        isDark ? AppColors.warningDark : AppColors.warningLight;

    final String instruction = exercise.instructionOverride != null
        ? exercise.instructionOverride!.forLang(langCode)
        : AppLocalizations.lessonTypeInstruction(
            exercise.type.storageKey,
            hasStarSlot: exercise.wordBank?.hasStarSlot ?? false,
            langCode: langCode,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppBadge(
              label: AppLocalizations.lessonTypeBadge(
                exercise.type.storageKey,
                langCode,
              ),
              icon: style.icon,
              color: style.color,
            ),
            if (isRetry)
              AppBadge(
                label: AppLocalizations.lessonRetryBadge(langCode),
                icon: Icons.replay_rounded,
                color: warningColor,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          instruction,
          style: AppTextStyles.titleMedium.copyWith(
            color: textColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
