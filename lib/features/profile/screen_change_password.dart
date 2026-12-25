import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/input_formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/password_rules_checklist.dart';
import '../login/screen_welcome.dart';
import 'account_validators.dart';

/// Secure Change Password screen with:
/// - Independent visibility toggles, proper autofill hints, and keyboard actions
/// - Real-time policy checklist (8+ chars, letter, number, no spaces/emoji, != current) and strength bar
/// - Offline connectivity check prior to network requests
/// - Mandatory re-authentication via Supabase signInWithPassword before updateUser
/// - Friendly localized error handling without leaking technical details or logging secrets
class ChangePasswordScreen extends StatefulWidget {
  /// Optional override primarily for widget testing.
  final Future<void> Function(String currentPassword, String newPassword)?
      onSubmitOverride;

  const ChangePasswordScreen({
    super.key,
    this.onSubmitOverride,
  });

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  final FocusNode _currentFocus = FocusNode();
  final FocusNode _newFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSaving = false;
  String? _currentFieldError;
  String? _newFieldForbiddenError;
  String? _confirmFieldForbiddenError;

  late final PasswordInputFormatter _newPasswordFormatter =
      PasswordInputFormatter(
    onForbiddenInput: () {
      if (!mounted) return;
      final String msg = AppLocalizations.passwordErrorNoSpacesOrEmoji();
      if (_newFieldForbiddenError != msg) {
        setState(() => _newFieldForbiddenError = msg);
      }
    },
    onValidInput: () {
      if (!mounted) return;
      if (_newFieldForbiddenError != null) {
        setState(() => _newFieldForbiddenError = null);
      }
    },
  );

  late final PasswordInputFormatter _confirmPasswordFormatter =
      PasswordInputFormatter(
    onForbiddenInput: () {
      if (!mounted) return;
      final String msg = AppLocalizations.passwordErrorNoSpacesOrEmoji();
      if (_confirmFieldForbiddenError != msg) {
        setState(() => _confirmFieldForbiddenError = msg);
      }
    },
    onValidInput: () {
      if (!mounted) return;
      if (_confirmFieldForbiddenError != null) {
        setState(() => _confirmFieldForbiddenError = null);
      }
    },
  );

  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    // Clear sensitive inputs from memory before disposing controllers
    _currentController.clear();
    _newController.clear();
    _confirmController.clear();
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    _currentFocus.dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  // Note: Never trim passwords. Current password must allow legacy passwords
  // that contain leading/trailing spaces, and new password rejects any space.
  String get _currentPassword => _currentController.text;
  String get _newPassword => _newController.text;
  String get _confirmPassword => _confirmController.text;

  PasswordRulesResult get _rules => AccountValidators.evaluatePasswordRules(
        newPassword: _newPassword,
        currentPassword: _currentPassword,
      );

  PasswordStrength get _strength =>
      AccountValidators.evaluatePasswordStrength(_newPassword);

  bool get _hasNewForbiddenChars =>
      _newPassword.isNotEmpty &&
      InputValidators.containsForbiddenCharacters(_newPassword);

  bool get _hasConfirmForbiddenChars =>
      _confirmPassword.isNotEmpty &&
      InputValidators.containsForbiddenCharacters(_confirmPassword);

  bool get _hasConfirmMismatch =>
      _confirmPassword.isNotEmpty && _confirmPassword != _newPassword;

  String? get _newPasswordErrorText {
    if (_newFieldForbiddenError != null || _hasNewForbiddenChars) {
      return AppLocalizations.passwordErrorNoSpacesOrEmoji();
    }
    return null;
  }

  String? get _confirmPasswordErrorText {
    if (_confirmFieldForbiddenError != null || _hasConfirmForbiddenChars) {
      return AppLocalizations.passwordErrorNoSpacesOrEmoji();
    }
    if (_hasConfirmMismatch) {
      return AppLocalizations.changePassConfirmMismatch();
    }
    return null;
  }

  bool get _canSubmit =>
      !_isSaving &&
      _newFieldForbiddenError == null &&
      _confirmFieldForbiddenError == null &&
      AccountValidators.canSubmitPasswordChange(
        currentPassword: _currentPassword,
        newPassword: _newPassword,
        confirmPassword: _confirmPassword,
      );

  Future<bool> _hasNetworkConnection() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  Future<void> _handleSubmit() async {
    // Final submit-time guard (catches autofill or IME inputs that bypass formatters)
    final PasswordValidationError? pwdErr =
        InputValidators.validatePasswordError(
      _newPassword,
      currentPassword: _currentPassword,
    );
    if (pwdErr == PasswordValidationError.forbiddenCharacters) {
      setState(() {
        _newFieldForbiddenError =
            AppLocalizations.passwordErrorNoSpacesOrEmoji();
      });
      _newFocus.requestFocus();
      return;
    }
    if (_hasConfirmForbiddenChars) {
      setState(() {
        _confirmFieldForbiddenError =
            AppLocalizations.passwordErrorNoSpacesOrEmoji();
      });
      _confirmFocus.requestFocus();
      return;
    }
    if (!_canSubmit) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _currentFieldError = null;
      _newFieldForbiddenError = null;
      _confirmFieldForbiddenError = null;
    });

    if (widget.onSubmitOverride != null) {
      setState(() => _isSaving = true);
      try {
        await widget.onSubmitOverride!(_currentPassword, _newPassword);
        if (!mounted) return;
        _clearControllers();
        setState(() => _isSaving = false);
        await _showSuccessDialog();
      } catch (_) {
        if (mounted) {
          AppSnackbar.showError(
            context,
            AppLocalizations.changePassGenericError(),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
      return;
    }

    // 1. Require network connection before attempting re-authentication
    final bool isOnline = await _hasNetworkConnection();
    if (!mounted) return;
    if (!isOnline) {
      AppSnackbar.showError(
        context,
        AppLocalizations.changePassOfflineError(),
      );
      return;
    }

    // 2. Verify active session exists and is not expired
    final supabase = _supabase;
    final user = supabase?.auth.currentUser;
    final session = supabase?.auth.currentSession;
    final String email = user?.email ?? '';

    if (supabase == null ||
        user == null ||
        session == null ||
        session.isExpired ||
        email.isEmpty) {
      await _showSessionExpiredDialog();
      return;
    }

    setState(() => _isSaving = true);

    try {
      // 3. Re-authenticate with current password before allowing password change
      try {
        await supabase.auth
            .signInWithPassword(
              email: email,
              password: _currentPassword,
            )
            .timeout(const Duration(seconds: 20));
      } on AuthException catch (authErr) {
        if (!mounted) return;
        final String msg = authErr.message.toLowerCase();
        if (authErr.statusCode == '429' || msg.contains('rate limit')) {
          AppSnackbar.showError(
            context,
            AppLocalizations.changePassRateLimitError(),
          );
        } else if (msg.contains('invalid') ||
            msg.contains('credential') ||
            authErr.statusCode == '400') {
          setState(() {
            _currentFieldError = AppLocalizations.changePassWrongCurrentError();
          });
          _currentFocus.requestFocus();
        } else if (_isSessionExpiredAuthError(authErr)) {
          setState(() => _isSaving = false);
          await _showSessionExpiredDialog();
        } else {
          AppSnackbar.showError(
            context,
            AppLocalizations.changePassGenericError(),
          );
        }
        return;
      }

      // 4. Update password on verified session (keeps current and existing sessions intact)
      await supabase.auth
          .updateUser(UserAttributes(password: _newPassword))
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;

      _clearControllers();
      setState(() => _isSaving = false);
      await _showSuccessDialog();
    } on AuthException catch (authErr) {
      if (!mounted) return;
      final String msg = authErr.message.toLowerCase();
      if (_isSessionExpiredAuthError(authErr)) {
        setState(() => _isSaving = false);
        await _showSessionExpiredDialog();
      } else if (msg.contains('same') || msg.contains('different')) {
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassSamePasswordError(),
        );
      } else if (msg.contains('weak') ||
          msg.contains('strength') ||
          msg.contains('short') ||
          msg.contains('characters') ||
          msg.contains('password')) {
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassWeakServerError(),
        );
      } else if (authErr.statusCode == '429' || msg.contains('rate limit')) {
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassRateLimitError(),
        );
      } else {
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassGenericError(),
        );
      }
    } on TimeoutException {
      if (mounted) {
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassNetworkError(),
        );
      }
    } on SocketException {
      if (mounted) {
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassNetworkError(),
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassGenericError(),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  bool _isSessionExpiredAuthError(AuthException error) {
    final String msg = error.message.toLowerCase();
    return error.statusCode == '401' ||
        error.statusCode == '403' ||
        msg.contains('session') ||
        msg.contains('jwt') ||
        msg.contains('token') ||
        msg.contains('unauthorized');
  }

  void _clearControllers() {
    _currentController.clear();
    _newController.clear();
    _confirmController.clear();
  }

  Future<void> _showSuccessDialog() async {
    final bool isDark = globalDarkMode.value;
    final Color successColor =
        isDark ? AppColors.successDark : AppColors.successLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor:
            isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: successColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.verified_user_rounded,
                size: 44,
                color: successColor,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppLocalizations.changePassSuccessTitle(),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium.copyWith(color: textColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.changePassSuccessBody(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: subTextColor),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: AppLocalizations.changePassSuccessDoneCta(),
              height: AppSpacing.minTapTarget,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
      ),
    );

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _showSessionExpiredDialog() async {
    final bool isDark = globalDarkMode.value;
    final Color warningColor =
        isDark ? AppColors.warningDark : AppColors.warningLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor:
            isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: warningColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_clock_rounded,
                size: 44,
                color: warningColor,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppLocalizations.changePassSessionExpiredTitle(),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium.copyWith(color: textColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.changePassSessionExpiredBody(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: subTextColor),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: AppLocalizations.changePassReloginCta(),
              height: AppSpacing.minTapTarget,
              onPressed: () async {
                Navigator.pop(dialogContext);
                try {
                  await _supabase?.auth.signOut();
                } catch (_) {}
                await GameManager.resetProgress();
                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WelcomeScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: globalDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<String>(
          valueListenable: globalLanguage,
          builder: (context, lang, _) {
            final Color bgColor =
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
            final Color surfaceColor =
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
            final Color fieldBg = isDark
                ? AppColors.surfaceVariantDark
                : AppColors.surfaceVariantLight;
            final Color textColor =
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
            final Color subTextColor = isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;
            final Color borderColor =
                isDark ? AppColors.borderDark : AppColors.borderLight;
            final Color primaryColor =
                isDark ? AppColors.primaryDark : AppColors.primaryLight;
            final Color successColor =
                isDark ? AppColors.successDark : AppColors.successLight;
            final Color warningColor =
                isDark ? AppColors.warningDark : AppColors.warningLight;
            final Color errorColor =
                isDark ? AppColors.errorDark : AppColors.errorLight;

            final rules = _rules;

            return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                backgroundColor: bgColor,
                elevation: 0,
                centerTitle: true,
                leading: Semantics(
                  button: true,
                  label: AppLocalizations.settingsBackSemantics(),
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: textColor,
                      size: 20,
                    ),
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                  ),
                ),
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppLocalizations.changePassTitle(),
                    style: AppTextStyles.titleLarge.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 1. Brief Security Banner
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.secondaryContainerDark
                                      : AppColors.secondaryContainerLight,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusLg,
                                  ),
                                  border: Border.all(
                                    color: (isDark
                                            ? AppColors.secondaryDark
                                            : AppColors.secondaryLight)
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.shield_outlined,
                                      size: 20,
                                      color: isDark
                                          ? AppColors.secondaryDark
                                          : AppColors.secondaryLight,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Text(
                                        AppLocalizations
                                            .changePassSecurityNote(),
                                        style:
                                            AppTextStyles.bodyMedium.copyWith(
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // 2. Password Form Card
                              AppCard(
                                child: AutofillGroup(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Field 1: Current Password
                                      _PasswordField(
                                        label: AppLocalizations
                                            .changePassCurrentLabel(),
                                        hintText: AppLocalizations
                                            .changePassCurrentHint(),
                                        controller: _currentController,
                                        focusNode: _currentFocus,
                                        obscureText: _obscureCurrent,
                                        enabled: !_isSaving,
                                        autofillHints: const [
                                          AutofillHints.password,
                                        ],
                                        textInputAction: TextInputAction.next,
                                        prefixIcon: Icons.lock_open_rounded,
                                        errorText: _currentFieldError,
                                        textColor: textColor,
                                        subTextColor: subTextColor,
                                        fieldBg: fieldBg,
                                        borderColor: borderColor,
                                        primaryColor: primaryColor,
                                        errorColor: errorColor,
                                        onChanged: (_) => setState(() {
                                          _currentFieldError = null;
                                        }),
                                        onSubmitted: (_) =>
                                            _newFocus.requestFocus(),
                                        onToggleVisibility: () => setState(
                                          () => _obscureCurrent =
                                              !_obscureCurrent,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),

                                      // Field 2: New Password
                                      _PasswordField(
                                        label: AppLocalizations
                                            .changePassNewLabel(),
                                        hintText: AppLocalizations
                                            .changePassNewHint(),
                                        controller: _newController,
                                        focusNode: _newFocus,
                                        obscureText: _obscureNew,
                                        enabled: !_isSaving,
                                        autofillHints: const [
                                          AutofillHints.newPassword,
                                        ],
                                        inputFormatters: [
                                          _newPasswordFormatter,
                                        ],
                                        errorText: _newPasswordErrorText,
                                        textInputAction: TextInputAction.next,
                                        prefixIcon: Icons.lock_outline_rounded,
                                        textColor: textColor,
                                        subTextColor: subTextColor,
                                        fieldBg: fieldBg,
                                        borderColor: borderColor,
                                        primaryColor: primaryColor,
                                        errorColor: errorColor,
                                        onChanged: (_) => setState(() {}),
                                        onSubmitted: (_) =>
                                            _confirmFocus.requestFocus(),
                                        onToggleVisibility: () => setState(
                                          () => _obscureNew = !_obscureNew,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.md),

                                      // Simple Strength Bar (shown once typing new password)
                                      if (_newPassword.isNotEmpty) ...[
                                        PasswordStrengthIndicator(
                                          strength: _strength,
                                          isDark: isDark,
                                          errorColor: errorColor,
                                          warningColor: warningColor,
                                          successColor: successColor,
                                          subTextColor: subTextColor,
                                        ),
                                        const SizedBox(height: AppSpacing.md),
                                      ],

                                      // Real-Time Password Rules Checklist
                                      PasswordRulesChecklist(
                                        rules: rules,
                                        isDark: isDark,
                                        successColor: successColor,
                                        subTextColor: subTextColor,
                                        textColor: textColor,
                                      ),
                                      const SizedBox(height: AppSpacing.lg),

                                      // Field 3: Confirm New Password
                                      _PasswordField(
                                        label: AppLocalizations
                                            .changePassConfirmLabel(),
                                        hintText: AppLocalizations
                                            .changePassConfirmHint(),
                                        controller: _confirmController,
                                        focusNode: _confirmFocus,
                                        obscureText: _obscureConfirm,
                                        enabled: !_isSaving,
                                        autofillHints: const [
                                          AutofillHints.newPassword,
                                        ],
                                        inputFormatters: [
                                          _confirmPasswordFormatter,
                                        ],
                                        textInputAction: TextInputAction.done,
                                        prefixIcon: Icons.verified_outlined,
                                        errorText: _confirmPasswordErrorText,
                                        textColor: textColor,
                                        subTextColor: subTextColor,
                                        fieldBg: fieldBg,
                                        borderColor: borderColor,
                                        primaryColor: primaryColor,
                                        errorColor: errorColor,
                                        onChanged: (_) => setState(() {}),
                                        onSubmitted: (_) {
                                          if (_canSubmit) _handleSubmit();
                                        },
                                        onToggleVisibility: () => setState(
                                          () => _obscureConfirm =
                                              !_obscureConfirm,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                          ),
                        ),
                      ),

                      // 3. Pinned Bottom Save Bar
                      Container(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.md,
                          AppSpacing.xl,
                          MediaQuery.of(context).padding.bottom + AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          border: Border(
                            top: BorderSide(color: borderColor),
                          ),
                          boxShadow: AppShadows.navBar(isDark),
                        ),
                        child: AppButton(
                          label: AppLocalizations.changePassSaveCta(),
                          isLoading: _isSaving,
                          onPressed: _canSubmit ? _handleSubmit : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _PasswordField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool obscureText;
  final bool enabled;
  final Iterable<String> autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final IconData prefixIcon;
  final String? errorText;
  final Color textColor;
  final Color subTextColor;
  final Color fieldBg;
  final Color borderColor;
  final Color primaryColor;
  final Color errorColor;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onToggleVisibility;

  const _PasswordField({
    required this.label,
    required this.hintText,
    required this.controller,
    required this.focusNode,
    required this.obscureText,
    required this.enabled,
    required this.autofillHints,
    required this.textInputAction,
    required this.prefixIcon,
    required this.textColor,
    required this.subTextColor,
    required this.fieldBg,
    required this.borderColor,
    required this.primaryColor,
    required this.errorColor,
    required this.onChanged,
    required this.onSubmitted,
    required this.onToggleVisibility,
    this.inputFormatters,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: textColor,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          textField: true,
          obscured: obscureText,
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscureText,
            enabled: enabled,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: autofillHints,
            inputFormatters: inputFormatters,
            textInputAction: textInputAction,
            keyboardType: TextInputType.visiblePassword,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: AppTextStyles.bodyLarge.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: subTextColor.withValues(alpha: 0.75),
              ),
              errorText: errorText,
              errorMaxLines: 2,
              errorStyle: AppTextStyles.labelMedium.copyWith(
                color: errorColor,
                letterSpacing: 0,
                fontWeight: FontWeight.w700,
              ),
              filled: true,
              fillColor: fieldBg,
              prefixIcon: Icon(prefixIcon, color: subTextColor, size: 20),
              suffixIcon: Semantics(
                button: true,
                label: obscureText
                    ? AppLocalizations.changePassShowPasswordSemantics()
                    : AppLocalizations.changePassHidePasswordSemantics(),
                child: IconButton(
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTapTarget,
                    minHeight: AppSpacing.minTapTarget,
                  ),
                  icon: Icon(
                    obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: subTextColor,
                    size: 20,
                  ),
                  onPressed: enabled ? onToggleVisibility : null,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: BorderSide(color: errorColor),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: BorderSide(color: errorColor, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
