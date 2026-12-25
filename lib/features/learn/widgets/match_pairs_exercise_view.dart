import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../data/lessons/lesson_models.dart';
import '../../../data/lessons/lesson_session_controller.dart';
import '../../../data/lessons/romaji_policy.dart';

/// Two-column pair matching view (`match_pairs`, 4–5 pairs).
///
/// Users tap a tile in one column then its counterpart in the other column to
/// assign a numbered color-coded link (`1..5`). Tapping a linked tile removes
/// its link before submission.
class MatchPairsExerciseView extends StatelessWidget {
  final MaterializedLessonStep step;
  final String? pendingLeftId;
  final String? pendingRightId;
  final Map<String, String> linkedPairs;
  final bool showFeedback;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;
  final ValueChanged<String>? onTapLeft;
  final ValueChanged<String>? onTapRight;

  const MatchPairsExerciseView({
    super.key,
    required this.step,
    required this.pendingLeftId,
    required this.pendingRightId,
    required this.linkedPairs,
    required this.showFeedback,
    required this.romajiMode,
    required this.isDark,
    required this.langCode,
    this.onTapLeft,
    this.onTapRight,
  });

  List<Color> _pairPalette() => [
        isDark ? AppColors.primaryDark : AppColors.primaryLight,
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight,
        isDark ? AppColors.accentDark : AppColors.accentLight,
        isDark ? AppColors.kanjiPurpleDark : AppColors.kanjiPurple,
        isDark ? AppColors.successDark : AppColors.successLight,
      ];

  @override
  Widget build(BuildContext context) {
    final List<MatchPairItem> leftItems = step.leftMatchItems;
    final List<MatchPairItem> rightItems = step.rightMatchItems;
    if (leftItems.isEmpty || rightItems.isEmpty) return const SizedBox.shrink();

    final Color successColor =
        isDark ? AppColors.successDark : AppColors.successLight;
    final List<Color> palette = _pairPalette();

    // Assign stable 1-based visual slot numbers per left item in linkedPairs
    final Map<String, int> leftPairNumber = {};
    final Map<String, int> rightPairNumber = {};
    final Map<String, String> rightToLeft = {};
    int counter = 1;
    for (final item in leftItems) {
      final String? linkedRight = linkedPairs[item.id];
      if (linkedRight != null) {
        leftPairNumber[item.id] = counter;
        rightPairNumber[linkedRight] = counter;
        rightToLeft[linkedRight] = item.id;
        counter++;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: AppBadge(
            label: AppLocalizations.lessonMatchPairsProgress(
              linkedPairs.length,
              leftItems.length,
              langCode,
            ),
            color: successColor,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: leftItems.map((item) {
                  final int? num = leftPairNumber[item.id];
                  final bool isPending = pendingLeftId == item.id;
                  final bool isCorrectPair =
                      showFeedback && linkedPairs[item.id] == item.id;
                  final bool isWrongPair =
                      showFeedback && linkedPairs[item.id] != item.id;
                  final Color? pairColor = num != null
                      ? palette[(num - 1) % palette.length]
                      : null;

                  final bool showLeftRomaji = !item.isRightJapanese &&
                      item.leftRomaji != null &&
                      item.leftRomaji!.trim().isNotEmpty &&
                      (romajiMode == RomajiDisplayMode.visible ||
                          romajiMode == RomajiDisplayMode.dimmed);

                  return _buildMatchTile(
                    context,
                    primaryText: item.leftJp,
                    subText: showLeftRomaji ? item.leftRomaji : null,
                    isJapanese: true,
                    pairNumber: num,
                    pairColor: pairColor,
                    isPending: isPending,
                    isCorrect: isCorrectPair,
                    isWrong: isWrongPair,
                    onTap: showFeedback || onTapLeft == null
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            onTapLeft!(item.id);
                          },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                children: rightItems.map((item) {
                  final int? num = rightPairNumber[item.id];
                  final String? linkedLeft = rightToLeft[item.id];
                  final bool isPending = pendingRightId == item.id;
                  final bool isCorrectPair =
                      showFeedback && linkedLeft == item.id;
                  final bool isWrongPair =
                      showFeedback && linkedLeft != item.id;
                  final Color? pairColor = num != null
                      ? palette[(num - 1) % palette.length]
                      : null;

                  return _buildMatchTile(
                    context,
                    primaryText: item.rightDisplayText(langCode),
                    subText: null,
                    isJapanese: item.isRightJapanese,
                    pairNumber: num,
                    pairColor: pairColor,
                    isPending: isPending,
                    isCorrect: isCorrectPair,
                    isWrong: isWrongPair,
                    onTap: showFeedback || onTapRight == null
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            onTapRight!(item.id);
                          },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMatchTile(
    BuildContext context, {
    required String primaryText,
    required String? subText,
    required bool isJapanese,
    required int? pairNumber,
    required Color? pairColor,
    required bool isPending,
    required bool isCorrect,
    required bool isWrong,
    required VoidCallback? onTap,
  }) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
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
    final Color defaultBorder =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    Color borderColor = defaultBorder;
    Color bgColor = surfaceColor;
    double borderWidth = 1.5;

    if (showFeedback) {
      if (isCorrect) {
        borderColor = successColor;
        bgColor = isDark
            ? AppColors.successContainerDark
            : AppColors.successContainerLight;
        borderWidth = 2.0;
      } else if (isWrong) {
        borderColor = errorColor;
        bgColor = isDark
            ? AppColors.errorContainerDark
            : AppColors.errorContainerLight;
        borderWidth = 2.0;
      }
    } else if (isPending) {
      borderColor = primaryColor;
      bgColor = isDark
          ? AppColors.primaryContainerDark
          : AppColors.primaryContainerLight;
      borderWidth = 2.0;
    } else if (pairColor != null) {
      borderColor = pairColor;
      bgColor = pairColor.withValues(alpha: isDark ? 0.16 : 0.09);
      borderWidth = 1.8;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        button: true,
        selected: isPending || pairNumber != null,
        label: primaryText,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : AppSpacing.animFast,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: isPending ? AppShadows.buttonSecondary(isDark) : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.minTapTarget + 10,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      if (pairNumber != null && pairColor != null) ...[
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: showFeedback
                                ? (isCorrect ? successColor : errorColor)
                                : pairColor,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$pairNumber',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isDark
                                  ? AppColors.onPrimaryDark
                                  : AppColors.onPrimaryLight,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              primaryText,
                              style: (isJapanese
                                      ? AppTextStyles.japaneseBody
                                      : AppTextStyles.bodyMedium)
                                  .copyWith(
                                color: textColor,
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                              ),
                            ),
                            if (subText != null && subText.trim().isNotEmpty)
                              Text(
                                subText.trim(),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: romajiMode == RomajiDisplayMode.dimmed
                                      ? subTextColor.withValues(alpha: 0.58)
                                      : subTextColor,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
