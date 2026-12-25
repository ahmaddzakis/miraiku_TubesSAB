import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/input_validators.dart';

/// Shared 3-segment password strength indicator used across Sign-Up and
/// Change Password flows.
///
/// Respects `MediaQuery.disableAnimationsOf(context)` and never displays
/// [PasswordStrength.medium] or [PasswordStrength.strong] when the password
/// contains forbidden characters (spaces, emoji, or non-ASCII).
class PasswordStrengthIndicator extends StatelessWidget {
  final PasswordStrength strength;
  final bool isDark;
  final Color errorColor;
  final Color warningColor;
  final Color successColor;
  final Color subTextColor;

  const PasswordStrengthIndicator({
    super.key,
    required this.strength,
    required this.isDark,
    required this.errorColor,
    required this.warningColor,
    required this.successColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final int activeSegments = switch (strength) {
      PasswordStrength.weak => 1,
      PasswordStrength.medium => 2,
      PasswordStrength.strong => 3,
    };
    final Color activeColor = switch (strength) {
      PasswordStrength.weak => errorColor,
      PasswordStrength.medium => warningColor,
      PasswordStrength.strong => successColor,
    };
    final String strengthText = switch (strength) {
      PasswordStrength.weak => AppLocalizations.changePassStrengthWeak(),
      PasswordStrength.medium => AppLocalizations.changePassStrengthMedium(),
      PasswordStrength.strong => AppLocalizations.changePassStrengthStrong(),
    };
    final Color inactiveTrack = isDark
        ? AppColors.surfaceVariantDark
        : AppColors.surfaceVariantLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations.changePassStrengthLabel(),
                style: AppTextStyles.labelMedium.copyWith(
                  color: subTextColor,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              strengthText,
              style: AppTextStyles.labelMedium.copyWith(
                color: activeColor,
                letterSpacing: 0.3,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: List.generate(3, (index) {
            final bool filled = index < activeSegments;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 2 ? AppSpacing.xs : 0),
                child: AnimatedContainer(
                  duration:
                      reduceMotion ? Duration.zero : AppSpacing.animFast,
                  height: 6,
                  decoration: BoxDecoration(
                    color: filled ? activeColor : inactiveTrack,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Shared real-time password requirements checklist used across Sign-Up
/// ([includeDifferentFromCurrent] = `false`) and Change Password
/// ([includeDifferentFromCurrent] = `true`).
class PasswordRulesChecklist extends StatelessWidget {
  final PasswordRulesResult rules;
  final bool isDark;
  final Color successColor;
  final Color subTextColor;
  final Color textColor;
  final bool includeDifferentFromCurrent;

  const PasswordRulesChecklist({
    super.key,
    required this.rules,
    required this.isDark,
    required this.successColor,
    required this.subTextColor,
    required this.textColor,
    this.includeDifferentFromCurrent = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color boxBg = isDark
        ? AppColors.surfaceVariantDark.withValues(alpha: 0.55)
        : AppColors.surfaceVariantLight.withValues(alpha: 0.65);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: boxBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        children: [
          _RuleCheckRow(
            satisfied: rules.hasMinLength,
            label: AppLocalizations.changePassRuleMinLength(),
            successColor: successColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          const SizedBox(height: AppSpacing.xs),
          _RuleCheckRow(
            satisfied: rules.hasLetter,
            label: AppLocalizations.changePassRuleHasLetter(),
            successColor: successColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          const SizedBox(height: AppSpacing.xs),
          _RuleCheckRow(
            satisfied: rules.hasNumber,
            label: AppLocalizations.changePassRuleHasNumber(),
            successColor: successColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          const SizedBox(height: AppSpacing.xs),
          _RuleCheckRow(
            satisfied: rules.hasNoSpacesOrEmoji,
            label: AppLocalizations.changePassRuleNoSpacesOrEmoji(),
            successColor: successColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          if (includeDifferentFromCurrent) ...[
            const SizedBox(height: AppSpacing.xs),
            _RuleCheckRow(
              satisfied: rules.isDifferentFromCurrent,
              label: AppLocalizations.changePassRuleDifferent(),
              successColor: successColor,
              textColor: textColor,
              subTextColor: subTextColor,
            ),
          ],
        ],
      ),
    );
  }
}

class _RuleCheckRow extends StatelessWidget {
  final bool satisfied;
  final String label;
  final Color successColor;
  final Color textColor;
  final Color subTextColor;

  const _RuleCheckRow({
    required this.satisfied,
    required this.label,
    required this.successColor,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Row(
      children: [
        AnimatedSwitcher(
          duration: reduceMotion ? Duration.zero : AppSpacing.animFast,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            satisfied
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            key: ValueKey<bool>(satisfied),
            size: 18,
            color: satisfied ? successColor : subTextColor,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: satisfied ? textColor : subTextColor,
              letterSpacing: 0,
              fontWeight: satisfied ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
