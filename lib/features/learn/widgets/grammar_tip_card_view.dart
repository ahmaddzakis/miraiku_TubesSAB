import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/lessons/lesson_models.dart';
import '../../../data/lessons/romaji_policy.dart';
import 'lesson_romaji_text.dart';

/// Concise 1–2 sentence grammar pattern card (`grammar_tip`) shown before
/// practicing a newly introduced N5 grammar point.
class GrammarTipCardView extends StatelessWidget {
  final GrammarTipContent tip;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;

  const GrammarTipCardView({
    super.key,
    required this.tip,
    required this.romajiMode,
    required this.isDark,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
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

    return AppCard(
      borderColor: secondaryColor.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(AppSpacing.xxs),
                decoration: BoxDecoration(
                  color: secondaryColor.withValues(alpha: isDark ? 0.2 : 0.12),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/images/mochi_menyapa.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.lightbulb_rounded,
                    color: secondaryColor,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  tip.title.forLang(langCode),
                  style: AppTextStyles.titleLarge.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            tip.summary.forLang(langCode),
            style: AppTextStyles.bodyLarge.copyWith(
              color: textColor,
              height: 1.55,
            ),
          ),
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
                  AppLocalizations.lessonIntroExampleLabel(langCode),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: secondaryColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                LessonRomajiText(
                  japaneseText: tip.exampleJp,
                  romajiText: tip.exampleRomaji,
                  mode: romajiMode,
                  japaneseStyle: AppTextStyles.japaneseTitle.copyWith(
                    fontSize: 20,
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                  isDark: isDark,
                  showPeekHintLabel: true,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  tip.exampleMeaning.forLang(langCode),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: subTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
