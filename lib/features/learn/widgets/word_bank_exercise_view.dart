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

/// Tap-only sentence builder (`word_bank`) with answer slot line, pill chips,
/// and optional JLPT `★` key slot marker preparing learners for Mondai ★.
class WordBankExerciseView extends StatelessWidget {
  final MaterializedLessonStep step;
  final List<WordBankToken> selectedTokens;
  final bool showFeedback;
  final bool isCorrect;
  final RomajiDisplayMode romajiMode;
  final bool isDark;
  final String langCode;
  final ValueChanged<WordBankToken>? onTapPoolToken;
  final ValueChanged<int>? onTapSelectedIndex;

  const WordBankExerciseView({
    super.key,
    required this.step,
    required this.selectedTokens,
    required this.showFeedback,
    required this.isCorrect,
    required this.romajiMode,
    required this.isDark,
    required this.langCode,
    this.onTapPoolToken,
    this.onTapSelectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    final WordBankConfig? config = step.exercise.wordBank;
    if (config == null) return const SizedBox.shrink();

    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
    final Color warningColor =
        isDark ? AppColors.warningDark : AppColors.warningLight;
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
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    final Color answerBoxBorder = showFeedback
        ? (isCorrect ? successColor : errorColor)
        : (selectedTokens.isNotEmpty
            ? secondaryColor.withValues(alpha: 0.6)
            : borderColor);

    final bool showChipRomaji = romajiMode == RomajiDisplayMode.visible ||
        romajiMode == RomajiDisplayMode.dimmed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Meaning prompt card
        AppCard(
          borderColor: secondaryColor.withValues(alpha: 0.30),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                config.promptMeaning.forLang(langCode),
                style: AppTextStyles.titleLarge.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (config.hasStarSlot) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(Icons.star_rounded, size: 16, color: warningColor),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        AppLocalizations.lessonWordBankStarHint(langCode),
                        style: AppTextStyles.labelMedium.copyWith(
                          color: warningColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Answer slot line container
        AnimatedContainer(
          duration: reduceMotion ? Duration.zero : AppSpacing.animFast,
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: surfaceVariant.withValues(alpha: isDark ? 0.65 : 0.75),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: answerBoxBorder, width: 1.8),
          ),
          child: config.hasStarSlot
              ? _buildStarSlotRow(
                  config,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  primaryColor: primaryColor,
                  warningColor: warningColor,
                  showChipRomaji: showChipRomaji,
                )
              : _buildFreeOrderAnswerWrap(
                  config,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  surfaceColor: surfaceColor,
                  primaryColor: primaryColor,
                  showChipRomaji: showChipRomaji,
                ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Word Bank Pool Header
        Text(
          AppLocalizations.lessonWordBankPoolHeader(langCode),
          style: AppTextStyles.labelSmall.copyWith(
            color: subTextColor,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Word Bank Chips
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: step.displayedWordPool.map((token) {
            final bool used =
                selectedTokens.any((selected) => selected.id == token.id);
            return Semantics(
              button: true,
              enabled: !used && !showFeedback,
              label: token.surfaceJp,
              child: AnimatedOpacity(
                duration: reduceMotion ? Duration.zero : AppSpacing.animFast,
                opacity: used ? 0.35 : 1.0,
                child: Container(
                  decoration: BoxDecoration(
                    color: used ? surfaceVariant : surfaceColor,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    border: Border.all(
                      color: used ? borderColor : primaryColor.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                    boxShadow:
                        used ? null : AppShadows.buttonSecondary(isDark),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      onTap: showFeedback || onTapPoolToken == null
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              onTapPoolToken!(token);
                            },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.minTapTarget,
                          minWidth: AppSpacing.minTapTarget,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                token.surfaceJp,
                                style: AppTextStyles.japaneseBody.copyWith(
                                  color: used ? subTextColor : textColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (showChipRomaji &&
                                  token.romaji != null &&
                                  token.romaji!.trim().isNotEmpty)
                                Text(
                                  token.romaji!.trim(),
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
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFreeOrderAnswerWrap(
    WordBankConfig config, {
    required Color textColor,
    required Color subTextColor,
    required Color surfaceColor,
    required Color primaryColor,
    required bool showChipRomaji,
  }) {
    if (selectedTokens.isEmpty &&
        (config.prefixJp == null || config.prefixJp!.isEmpty) &&
        (config.suffixJp == null || config.suffixJp!.isEmpty)) {
      return Center(
        child: Text(
          AppLocalizations.lessonWordBankPlaceholder(langCode),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: subTextColor,
          ),
        ),
      );
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        if (config.prefixJp != null && config.prefixJp!.trim().isNotEmpty)
          Text(
            config.prefixJp!.trim(),
            style: AppTextStyles.japaneseBody.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ...List.generate(selectedTokens.length, (i) {
          final token = selectedTokens[i];
          return _buildSelectedPill(
            token: token,
            index: i,
            isStarSlot: false,
            textColor: textColor,
            subTextColor: subTextColor,
            surfaceColor: surfaceColor,
            accentColor: primaryColor,
            showChipRomaji: showChipRomaji,
          );
        }),
        if (config.suffixJp != null && config.suffixJp!.trim().isNotEmpty)
          Text(
            config.suffixJp!.trim(),
            style: AppTextStyles.japaneseBody.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
      ],
    );
  }

  Widget _buildStarSlotRow(
    WordBankConfig config, {
    required Color textColor,
    required Color subTextColor,
    required Color surfaceColor,
    required Color borderColor,
    required Color primaryColor,
    required Color warningColor,
    required bool showChipRomaji,
  }) {
    final int slotCount = config.correctSequence.length;
    final int starIdx = config.starSlotIndex!;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.sm,
      children: [
        if (config.prefixJp != null && config.prefixJp!.trim().isNotEmpty)
          Text(
            config.prefixJp!.trim(),
            style: AppTextStyles.japaneseBody.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        for (int slot = 0; slot < slotCount; slot++)
          if (slot < selectedTokens.length)
            _buildSelectedPill(
              token: selectedTokens[slot],
              index: slot,
              isStarSlot: slot == starIdx,
              textColor: textColor,
              subTextColor: subTextColor,
              surfaceColor: surfaceColor,
              accentColor: slot == starIdx ? warningColor : primaryColor,
              showChipRomaji: showChipRomaji,
            )
          else
            Container(
              constraints: const BoxConstraints(
                minWidth: 52,
                minHeight: AppSpacing.minTapTarget - 4,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: slot == starIdx
                    ? warningColor.withValues(alpha: isDark ? 0.2 : 0.14)
                    : surfaceColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(
                  color: slot == starIdx ? warningColor : borderColor,
                  width: slot == starIdx ? 2.0 : 1.4,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                slot == starIdx ? '★' : '＿',
                style: AppTextStyles.titleMedium.copyWith(
                  color: slot == starIdx ? warningColor : subTextColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
        if (config.suffixJp != null && config.suffixJp!.trim().isNotEmpty)
          Text(
            config.suffixJp!.trim(),
            style: AppTextStyles.japaneseBody.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
      ],
    );
  }

  Widget _buildSelectedPill({
    required WordBankToken token,
    required int index,
    required bool isStarSlot,
    required Color textColor,
    required Color subTextColor,
    required Color surfaceColor,
    required Color accentColor,
    required bool showChipRomaji,
  }) {
    return Semantics(
      button: true,
      label: token.surfaceJp,
      child: Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(color: accentColor, width: 1.8),
          boxShadow: AppShadows.buttonSecondary(isDark),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            onTap: showFeedback || onTapSelectedIndex == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onTapSelectedIndex!(index);
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isStarSlot) ...[
                    Icon(Icons.star_rounded, size: 15, color: accentColor),
                    const SizedBox(width: AppSpacing.xxs),
                  ],
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        token.surfaceJp,
                        style: AppTextStyles.japaneseBody.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (showChipRomaji &&
                          token.romaji != null &&
                          token.romaji!.trim().isNotEmpty)
                        Text(
                          token.romaji!.trim(),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
