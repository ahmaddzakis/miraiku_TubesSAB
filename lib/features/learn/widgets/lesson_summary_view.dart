import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/lessons/lesson_models.dart';

/// End-of-lesson / end-of-Unit-Quiz celebration summary showing earned XP,
/// accuracy %, active streak, Mochi mascot, star progress, and new words learned.
class LessonSummaryView extends StatelessWidget {
  final bool isUnitQuiz;
  final int xpEarned;
  final int accuracyPercent;
  final int streakCount;
  final int newStarsCount;
  final List<VocabIntroItem> learnedVocab;
  final bool isDark;
  final String langCode;
  final VoidCallback onDone;

  const LessonSummaryView({
    super.key,
    required this.isUnitQuiz,
    required this.xpEarned,
    required this.accuracyPercent,
    required this.streakCount,
    required this.newStarsCount,
    required this.learnedVocab,
    required this.isDark,
    required this.langCode,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color successColor =
        isDark ? AppColors.successDark : AppColors.successLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color surfaceVariant =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    final String mascotAsset = accuracyPercent >= 80
        ? 'assets/images/mochi_semangat.png'
        : 'assets/images/mochi_senang.png';

    final Widget mascotWidget = SizedBox(
      width: 112,
      height: 112,
      child: Image.asset(
        mascotAsset,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Icon(
          isUnitQuiz ? Icons.workspace_premium_rounded : Icons.celebration_rounded,
          color: AppColors.starGold,
          size: 72,
        ),
      ),
    );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (reduceMotion)
                      mascotWidget
                    else
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.86, end: 1.0),
                        duration: AppSpacing.animSlow,
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: mascotWidget,
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      isUnitQuiz
                          ? AppLocalizations.lessonSummaryQuizTitle(langCode)
                          : AppLocalizations.lessonSummaryTitle(langCode),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: primaryColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (!isUnitQuiz)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xxs,
                            ),
                            child: Icon(
                              index < newStarsCount
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: AppColors.starGold,
                              size: 40,
                            ),
                          );
                        }),
                      )
                    else
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.starGold,
                        size: 52,
                      ),
                    const SizedBox(height: AppSpacing.xl),

                    // Stats card: XP, Accuracy %, Streak
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.lg,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatTile(
                              icon: Icons.bolt_rounded,
                              value: xpEarned > 0 ? '+$xpEarned' : '0',
                              label: 'XP',
                              color: AppColors.streakFlame,
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                          Expanded(
                            child: _buildStatTile(
                              icon: Icons.verified_rounded,
                              value: '$accuracyPercent%',
                              label: AppLocalizations.lessonSummaryAccuracyLabel(
                                langCode,
                              ),
                              color: successColor,
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                          Expanded(
                            child: _buildStatTile(
                              icon: Icons.local_fire_department_rounded,
                              value: '$streakCount',
                              label: AppLocalizations.lessonSummaryStreakLabel(
                                langCode,
                              ),
                              color: primaryColor,
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (learnedVocab.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xl),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          AppLocalizations.lessonSummaryNewWordsTitle(langCode),
                          style: AppTextStyles.labelLarge.copyWith(
                            color: subTextColor,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: learnedVocab.map((item) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: surfaceVariant,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                                border: Border.all(color: borderColor),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.primaryScript,
                                    style: AppTextStyles.japaneseBody.copyWith(
                                      fontSize: 15,
                                      color: textColor,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Flexible(
                                    child: Text(
                                      item.meaning.forLang(langCode),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: subTextColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: AppButton(
                label: AppLocalizations.lessonContinueCta(langCode),
                height: 52,
                onPressed: onDone,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatTile({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleLarge.copyWith(
            color: textColor,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelMedium.copyWith(
            color: subTextColor,
          ),
        ),
      ],
    );
  }
}
