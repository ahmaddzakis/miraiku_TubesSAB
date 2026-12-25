import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';

/// Bottom action bar shown while the learner is answering or viewing an intro card.
///
/// - Graded step: `"SKIP"` (secondary) + `"CHECK"` (primary, disabled until ready).
/// - Ungraded intro/tip card: single full-width `"GOT IT"` primary CTA.
class LessonActionBottomBar extends StatelessWidget {
  final bool isGraded;
  final bool canCheck;
  final bool canSkip;
  final bool isDark;
  final String langCode;
  final VoidCallback onPrimaryPressed;
  final VoidCallback? onSkipPressed;

  const LessonActionBottomBar({
    super.key,
    required this.isGraded,
    required this.canCheck,
    required this.canSkip,
    required this.isDark,
    required this.langCode,
    required this.onPrimaryPressed,
    this.onSkipPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(top: BorderSide(color: borderColor, width: 1.2)),
        boxShadow: AppShadows.navBar(isDark),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: isGraded
              ? Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        label: AppLocalizations.lessonSkipCta(langCode),
                        variant: AppButtonVariant.secondary,
                        height: 50,
                        onPressed: canSkip ? onSkipPressed : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      flex: 3,
                      child: AppButton(
                        label: AppLocalizations.lessonCheckCta(langCode),
                        variant: AppButtonVariant.primary,
                        height: 50,
                        onPressed: canCheck ? onPrimaryPressed : null,
                      ),
                    ),
                  ],
                )
              : AppButton(
                  label: AppLocalizations.lessonGotItCta(langCode),
                  variant: AppButtonVariant.primary,
                  height: 50,
                  onPressed: onPrimaryPressed,
                ),
        ),
      ),
    );
  }
}

/// Slide-up instant feedback panel shown after pressing Check or Skip.
///
/// Uses centralized [AppColors] semantic tokens for correct, skipped, and wrong
/// states, displays the correct answer and 1-line explanation, and respects
/// `MediaQuery.disableAnimationsOf(context)`.
class LessonFeedbackPanel extends StatelessWidget {
  final bool isCorrect;
  final bool wasSkipped;
  final String correctAnswer;
  final String? explanationText;
  final bool queuedForRetry;
  final bool isDark;
  final String langCode;
  final VoidCallback onContinue;

  const LessonFeedbackPanel({
    super.key,
    required this.isCorrect,
    required this.wasSkipped,
    required this.correctAnswer,
    required this.explanationText,
    required this.queuedForRetry,
    required this.isDark,
    required this.langCode,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final Color accentColor;
    final Color bgColor;
    final IconData iconData;
    final String title;
    final AppButtonVariant buttonVariant;

    if (isCorrect) {
      accentColor = isDark ? AppColors.successDark : AppColors.successLight;
      bgColor = isDark
          ? AppColors.successContainerDark
          : AppColors.successContainerLight;
      iconData = Icons.check_circle_rounded;
      title = AppLocalizations.lessonFeedbackCorrectTitle(langCode);
      buttonVariant = AppButtonVariant.primary;
    } else if (wasSkipped) {
      accentColor = isDark ? AppColors.warningDark : AppColors.warningLight;
      bgColor = isDark
          ? AppColors.warningContainerDark
          : AppColors.warningContainerLight;
      iconData = Icons.fast_forward_rounded;
      title = AppLocalizations.lessonFeedbackSkippedTitle(langCode);
      buttonVariant = AppButtonVariant.primary;
    } else {
      accentColor = isDark ? AppColors.errorDark : AppColors.errorLight;
      bgColor = isDark
          ? AppColors.errorContainerDark
          : AppColors.errorContainerLight;
      iconData = Icons.cancel_rounded;
      title = AppLocalizations.lessonFeedbackWrongTitle(langCode);
      buttonVariant = AppButtonVariant.danger;
    }

    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final Widget panel = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: accentColor.withValues(alpha: 0.45), width: 2),
        ),
        boxShadow: AppShadows.navBar(isDark),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(iconData, color: accentColor, size: 26),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              if (!isCorrect && correctAnswer.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.bodyMedium.copyWith(color: textColor),
                    children: [
                      TextSpan(
                        text:
                            '${AppLocalizations.lessonFeedbackCorrectAnswerLabel(langCode)}: ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: correctAnswer,
                        style: AppTextStyles.japaneseBody.copyWith(
                          fontSize: 15,
                          color: textColor,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (explanationText != null &&
                  explanationText!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  explanationText!.trim(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: textColor.withValues(alpha: 0.90),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (queuedForRetry) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  AppLocalizations.lessonFeedbackRetryNote(langCode),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: subTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: AppLocalizations.lessonContinueCta(langCode),
                variant: buttonVariant,
                height: 50,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    );

    if (reduceMotion) return panel;

    return TweenAnimationBuilder<double>(
      key: ValueKey('feedback_${isCorrect}_${wasSkipped}_$correctAnswer'),
      tween: Tween<double>(begin: 1.0, end: 0.0),
      duration: AppSpacing.animNormal,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 28 * value),
          child: Opacity(
            opacity: (1.0 - value).clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: panel,
    );
  }
}
