import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/app_config.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snackbar.dart';
import '../login/screen_welcome.dart';
import 'account_validators.dart';

/// Direct, permanent Account Deletion screen.
///
/// Safety guarantees:
/// - Explicitly lists every category of data that will be permanently deleted
/// - Displays the active account email (read-only) so the user knows which
///   account will be deleted
/// - Requires typing the exact lowercase confirmation keyword (`delete`)
/// - Re-authenticates email/password accounts via `signInWithPassword` (without
///   character restrictions or `.trim()`) or Google accounts via Google Sign-In
/// - Calls Supabase `SECURITY DEFINER` RPC `delete_own_account` directly
///   without any manual email fallback dialog or redundant confirmation pop-ups
/// - Wipes all local data, offline sync queue, notifications, and home-screen
///   streak widget only after the server confirms deletion (or if a retry
///   detects the account was already deleted after a lost network response)
/// - Clears sensitive controllers on dispose and never logs passwords or emails
class DeleteAccountScreen extends StatefulWidget {
  /// Optional overrides primarily for widget testing.
  final bool? requiresPasswordOverride;
  final String? accountEmailOverride;
  final Future<void> Function(String password)? onDeleteOverride;

  const DeleteAccountScreen({
    super.key,
    this.requiresPasswordOverride,
    this.accountEmailOverride,
    this.onDeleteOverride,
  });

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _isDeleting = false;
  bool _hasAttemptedServerDelete = false;
  String? _passwordError;

  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  String get _accountEmail {
    if (widget.accountEmailOverride != null) {
      return widget.accountEmailOverride!.trim();
    }
    return (_supabase?.auth.currentUser?.email ?? '').trim();
  }

  bool get _requiresPassword {
    if (widget.requiresPasswordOverride != null) {
      return widget.requiresPasswordOverride!;
    }
    final user = _supabase?.auth.currentUser;
    final dynamic rawProviders = user?.appMetadata['providers'];
    final List<String>? appProviders = rawProviders is List
        ? rawProviders.map((e) => e.toString()).toList()
        : null;
    final List<String>? identityProviders =
        user?.identities?.map((i) => i.provider).toList();

    final availability = AccountValidators.resolvePasswordAvailability(
      isDevSession: GameManager.isDevSession,
      hasUser: user != null,
      appMetadataProvider: user?.appMetadata['provider']?.toString(),
      appMetadataProviders: appProviders,
      identityProviders: identityProviders,
    );
    return availability == PasswordChangeAvailability.available;
  }

  String get _expectedKeyword => AppLocalizations.deleteAccountKeyword();

  bool get _showLowercaseHint =>
      AccountValidators.hasUppercaseInDeleteConfirmation(
        _confirmController.text,
      );

  bool get _canProceed =>
      !_isDeleting &&
      AccountValidators.canConfirmAccountDeletion(
        confirmationInput: _confirmController.text,
        expectedKeyword: _expectedKeyword,
        requiresPassword: _requiresPassword,
        passwordInput: _passwordController.text,
      );

  @override
  void dispose() {
    _passwordController.clear();
    _confirmController.clear();
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<bool> _hasNetworkConnection() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  Future<void> _onDeleteButtonTapped() async {
    if (!_canProceed) return;
    FocusScope.of(context).unfocus();
    await _executeDeletion();
  }

  bool _isAlreadyDeletedServerError(String rawMessage, {String? code}) {
    final String lower = rawMessage.toLowerCase();
    return code == 'P0002' ||
        lower.contains('user_not_found') ||
        lower.contains('user from sub claim in jwt does not exist') ||
        lower.contains('user does not exist');
  }

  Future<void> _completeLocalWipeAndRedirect(SupabaseClient? supabase) async {
    await GameManager.wipeAllLocalUserDataOnAccountDeletion();
    try {
      await supabase?.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}

    _passwordController.clear();
    _confirmController.clear();

    if (!mounted) return;
    setState(() => _isDeleting = false);

    AppSnackbar.showSuccess(
      context,
      AppLocalizations.deleteAccountSuccessSnackbar(),
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  Future<void> _executeDeletion() async {
    setState(() {
      _passwordError = null;
      _isDeleting = true;
    });

    if (widget.onDeleteOverride != null) {
      try {
        await widget.onDeleteOverride!(_passwordController.text);
        if (!mounted) return;
        await GameManager.wipeAllLocalUserDataOnAccountDeletion();
        _passwordController.clear();
        _confirmController.clear();
        if (!mounted) return;
        setState(() => _isDeleting = false);
        AppSnackbar.showSuccess(
          context,
          AppLocalizations.deleteAccountSuccessSnackbar(),
        );
        Navigator.pop(context, true);
      } catch (_) {
        if (mounted) {
          setState(() => _isDeleting = false);
          AppSnackbar.showError(
            context,
            AppLocalizations.deleteAccountGenericError(),
          );
        }
      }
      return;
    }

    // 1. Require network connection (never wipe local data or queue offline deletion)
    final bool isOnline = await _hasNetworkConnection();
    if (!mounted) return;
    if (!isOnline) {
      setState(() => _isDeleting = false);
      AppSnackbar.showError(
        context,
        AppLocalizations.deleteAccountOfflineError(),
      );
      return;
    }

    // 2. Verify active session (or detect if a previous lost-response attempt already deleted the user)
    final supabase = _supabase;
    final user = supabase?.auth.currentUser;
    final session = supabase?.auth.currentSession;
    final String email = user?.email ?? '';

    if (supabase == null ||
        user == null ||
        session == null ||
        session.isExpired) {
      if (_hasAttemptedServerDelete) {
        await _completeLocalWipeAndRedirect(supabase);
        return;
      }
      setState(() => _isDeleting = false);
      await _showSessionExpiredDialog();
      return;
    }

    try {
      // 3. Re-authenticate before permanent deletion
      if (_requiresPassword && email.isNotEmpty) {
        // Email + Password account: re-verify password without character restrictions or .trim()
        try {
          await supabase.auth
              .signInWithPassword(
                email: email,
                password: _passwordController.text,
              )
              .timeout(const Duration(seconds: 20));
        } on AuthException catch (authErr) {
          if (!mounted) return;
          if (_hasAttemptedServerDelete &&
              _isAlreadyDeletedServerError(
                authErr.message,
                code: authErr.statusCode,
              )) {
            await _completeLocalWipeAndRedirect(supabase);
            return;
          }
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
              _passwordError = AppLocalizations.changePassWrongCurrentError();
            });
            _passwordFocus.requestFocus();
          } else {
            AppSnackbar.showError(
              context,
              AppLocalizations.deleteAccountGenericError(),
            );
          }
          return;
        }
      } else {
        // External OAuth (Google) account: re-verify via Google Sign-In before calling RPC
        final String expectedUserId = user.id;
        final GoogleSignIn googleSignIn = GoogleSignIn(
          serverClientId: AppConfig.googleWebClientId,
        );
        try {
          await googleSignIn.signOut();
        } catch (_) {}

        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          // User cancelled the Google account picker
          if (mounted) setState(() => _isDeleting = false);
          return;
        }

        if (email.isNotEmpty &&
            googleUser.email.trim().toLowerCase() !=
                email.trim().toLowerCase()) {
          if (mounted) {
            setState(() => _isDeleting = false);
            AppSnackbar.showError(
              context,
              AppLocalizations.deleteAccountGoogleMismatchError(),
            );
          }
          return;
        }

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final String? idToken = googleAuth.idToken;
        if (idToken == null) {
          throw const AuthException('Google ID token missing');
        }

        final AuthResponse authRes = await supabase.auth
            .signInWithIdToken(
              provider: OAuthProvider.google,
              idToken: idToken,
              accessToken: googleAuth.accessToken,
            )
            .timeout(const Duration(seconds: 20));

        if (authRes.user != null && authRes.user!.id != expectedUserId) {
          if (mounted) {
            setState(() => _isDeleting = false);
            AppSnackbar.showError(
              context,
              AppLocalizations.deleteAccountGoogleMismatchError(),
            );
          }
          return;
        }
      }

      // 4. Invoke server-side SECURITY DEFINER RPC to atomically delete all user data & auth record
      _hasAttemptedServerDelete = true;
      await _invokeServerAccountDeletion(supabase);

      // 5. Server confirmed deletion -> wipe all local data, sign out locally, and redirect
      await _completeLocalWipeAndRedirect(supabase);
    } on PostgrestException catch (pgErr) {
      if (kDebugMode) {
        debugPrint(
          '[DeleteAccount] PostgrestException code=${pgErr.code} '
          'message=${pgErr.message} details=${pgErr.details} hint=${pgErr.hint}',
        );
      }
      if (!mounted) return;
      if (_isAlreadyDeletedServerError(pgErr.message, code: pgErr.code)) {
        await _completeLocalWipeAndRedirect(supabase);
        return;
      }
      setState(() => _isDeleting = false);
      AppSnackbar.showError(
        context,
        AppLocalizations.deleteAccountGenericError(),
      );
    } on AuthException catch (authErr) {
      if (kDebugMode) {
        debugPrint(
          '[DeleteAccount] AuthException statusCode=${authErr.statusCode} '
          'message=${authErr.message}',
        );
      }
      if (!mounted) return;
      if (_isAlreadyDeletedServerError(
        authErr.message,
        code: authErr.statusCode,
      )) {
        await _completeLocalWipeAndRedirect(supabase);
        return;
      }
      setState(() => _isDeleting = false);
      AppSnackbar.showError(
        context,
        AppLocalizations.deleteAccountGenericError(),
      );
    } on TimeoutException {
      if (mounted) {
        setState(() => _isDeleting = false);
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassNetworkError(),
        );
      }
    } on SocketException {
      if (mounted) {
        setState(() => _isDeleting = false);
        AppSnackbar.showError(
          context,
          AppLocalizations.changePassNetworkError(),
        );
      }
    } catch (err) {
      if (kDebugMode) {
        debugPrint('[DeleteAccount] Unexpected error: ${err.runtimeType}');
      }
      if (mounted) {
        setState(() => _isDeleting = false);
        AppSnackbar.showError(
          context,
          AppLocalizations.deleteAccountGenericError(),
        );
      }
    } finally {
      if (mounted && _isDeleting) {
        setState(() => _isDeleting = false);
      }
    }
  }

  Future<void> _invokeServerAccountDeletion(SupabaseClient supabase) async {
    try {
      await supabase
          .rpc('delete_own_account')
          .timeout(const Duration(seconds: 20));
    } on PostgrestException catch (pgErr) {
      final String lower = pgErr.message.toLowerCase();
      final bool isFunctionMissing = pgErr.code == 'PGRST202' ||
          pgErr.code == '42883' ||
          lower.contains('could not find the function');
      if (!isFunctionMissing) rethrow;

      await supabase
          .rpc('delete_my_account')
          .timeout(const Duration(seconds: 20));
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
                  await _supabase?.auth.signOut(scope: SignOutScope.local);
                } catch (_) {}
                await GameManager.resetProgress();
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (route) => false,
                );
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
            final Color errorColor =
                isDark ? AppColors.errorDark : AppColors.errorLight;
            final Color errorBg = isDark
                ? AppColors.errorContainerDark
                : AppColors.errorContainerLight;

            final String keyword = _expectedKeyword;
            final String accountEmail = _accountEmail;
            final List<String> removedItems =
                AppLocalizations.deleteAccountRemovedItems(lang);

            return PopScope(
              canPop: !_isDeleting,
              child: Scaffold(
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
                      onPressed:
                          _isDeleting ? null : () => Navigator.pop(context),
                    ),
                  ),
                  title: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      AppLocalizations.deleteAccountTitle(),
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
                                // 1. Destructive Warning Banner
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  decoration: BoxDecoration(
                                    color: errorBg,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusLg,
                                    ),
                                    border: Border.all(
                                      color: errorColor.withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        color: errorColor,
                                        size: 24,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              AppLocalizations
                                                  .deleteAccountWarningTitle(),
                                              style: AppTextStyles.titleMedium
                                                  .copyWith(
                                                color: errorColor,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xxs,
                                            ),
                                            Text(
                                              AppLocalizations
                                                  .deleteAccountWarningBody(),
                                              style: AppTextStyles.bodyMedium
                                                  .copyWith(
                                                color: textColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),

                                // 2. Removed Data Breakdown Card
                                AppCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppLocalizations
                                            .deleteAccountRemovedItemsHeader(),
                                        style:
                                            AppTextStyles.labelLarge.copyWith(
                                          color: subTextColor,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      for (int i = 0;
                                          i < removedItems.length;
                                          i++) ...[
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 3,
                                              ),
                                              child: Icon(
                                                Icons
                                                    .remove_circle_outline_rounded,
                                                size: 16,
                                                color: errorColor,
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                            Expanded(
                                              child: Text(
                                                removedItems[i],
                                                style: AppTextStyles.bodyMedium
                                                    .copyWith(
                                                  color: textColor,
                                                  height: 1.45,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (i < removedItems.length - 1)
                                          const SizedBox(height: AppSpacing.sm),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),

                                // 3. Verification Form Card
                                AppCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Read-only Account Email Pill (when available)
                                      if (accountEmail.isNotEmpty) ...[
                                        Text(
                                          AppLocalizations
                                              .deleteAccountActiveAccountLabel(),
                                          style:
                                              AppTextStyles.labelLarge.copyWith(
                                            color: subTextColor,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.md,
                                            vertical: AppSpacing.sm,
                                          ),
                                          decoration: BoxDecoration(
                                            color: fieldBg,
                                            borderRadius: BorderRadius.circular(
                                              AppSpacing.radiusMd,
                                            ),
                                            border: Border.all(
                                              color: borderColor,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.alternate_email_rounded,
                                                size: 18,
                                                color: subTextColor,
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.sm,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  accountEmail,
                                                  style: AppTextStyles.bodyMedium
                                                      .copyWith(
                                                    color: textColor,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                      ],

                                      if (_requiresPassword) ...[
                                        Text(
                                          AppLocalizations
                                              .deleteAccountPasswordLabel(),
                                          style:
                                              AppTextStyles.labelLarge.copyWith(
                                            color: textColor,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Semantics(
                                          textField: true,
                                          obscured: _obscurePassword,
                                          label: AppLocalizations
                                              .deleteAccountPasswordLabel(),
                                          child: TextField(
                                            controller: _passwordController,
                                            focusNode: _passwordFocus,
                                            obscureText: _obscurePassword,
                                            enabled: !_isDeleting,
                                            autocorrect: false,
                                            enableSuggestions: false,
                                            autofillHints: const [
                                              AutofillHints.password,
                                            ],
                                            textInputAction:
                                                TextInputAction.next,
                                            keyboardType:
                                                TextInputType.visiblePassword,
                                            onChanged: (_) => setState(() {
                                              _passwordError = null;
                                            }),
                                            onSubmitted: (_) =>
                                                _confirmFocus.requestFocus(),
                                            style: AppTextStyles.bodyLarge
                                                .copyWith(
                                              color: textColor,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            decoration: _buildInputDecoration(
                                              hintText: AppLocalizations
                                                  .deleteAccountPasswordHint(),
                                              errorText: _passwordError,
                                              prefixIcon:
                                                  Icons.lock_outline_rounded,
                                              fieldBg: fieldBg,
                                              borderColor: borderColor,
                                              focusColor: errorColor,
                                              errorColor: errorColor,
                                              subTextColor: subTextColor,
                                              suffixIcon: Semantics(
                                                button: true,
                                                label: _obscurePassword
                                                    ? AppLocalizations
                                                        .changePassShowPasswordSemantics()
                                                    : AppLocalizations
                                                        .changePassHidePasswordSemantics(),
                                                child: IconButton(
                                                  constraints:
                                                      const BoxConstraints(
                                                    minWidth:
                                                        AppSpacing.minTapTarget,
                                                    minHeight:
                                                        AppSpacing.minTapTarget,
                                                  ),
                                                  icon: Icon(
                                                    _obscurePassword
                                                        ? Icons
                                                            .visibility_off_outlined
                                                        : Icons
                                                            .visibility_outlined,
                                                    color: subTextColor,
                                                    size: 20,
                                                  ),
                                                  onPressed: _isDeleting
                                                      ? null
                                                      : () => setState(
                                                            () =>
                                                                _obscurePassword =
                                                                    !_obscurePassword,
                                                          ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                      ] else ...[
                                        Container(
                                          padding: const EdgeInsets.all(
                                            AppSpacing.md,
                                          ),
                                          decoration: BoxDecoration(
                                            color: fieldBg,
                                            borderRadius: BorderRadius.circular(
                                              AppSpacing.radiusMd,
                                            ),
                                            border: Border.all(
                                              color: borderColor,
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.verified_user_outlined,
                                                size: 20,
                                                color: subTextColor,
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.sm,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  AppLocalizations
                                                      .deleteAccountGoogleReauthNote(),
                                                  style: AppTextStyles
                                                      .bodyMedium
                                                      .copyWith(
                                                    color: subTextColor,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                      ],

                                      // Lowercase "delete" confirmation input
                                      Text(
                                        AppLocalizations
                                            .deleteAccountConfirmInputLabel(
                                          keyword,
                                        ),
                                        style:
                                            AppTextStyles.labelLarge.copyWith(
                                          color: textColor,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Semantics(
                                        textField: true,
                                        label: AppLocalizations
                                            .deleteAccountConfirmInputLabel(
                                          keyword,
                                        ),
                                        child: TextField(
                                          controller: _confirmController,
                                          focusNode: _confirmFocus,
                                          enabled: !_isDeleting,
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          textCapitalization:
                                              TextCapitalization.none,
                                          textInputAction: TextInputAction.done,
                                          onChanged: (_) => setState(() {}),
                                          onSubmitted: (_) {
                                            if (_canProceed) {
                                              _onDeleteButtonTapped();
                                            }
                                          },
                                          style:
                                              AppTextStyles.bodyLarge.copyWith(
                                            color: textColor,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.5,
                                          ),
                                          decoration: _buildInputDecoration(
                                            hintText: AppLocalizations
                                                .deleteAccountConfirmInputHint(
                                              keyword,
                                            ),
                                            prefixIcon:
                                                Icons.delete_forever_outlined,
                                            fieldBg: fieldBg,
                                            borderColor: borderColor,
                                            focusColor: errorColor,
                                            errorColor: errorColor,
                                            subTextColor: subTextColor,
                                          ),
                                        ),
                                      ),
                                      if (_showLowercaseHint) ...[
                                        const SizedBox(height: AppSpacing.xs),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.info_outline_rounded,
                                              size: 16,
                                              color: errorColor,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xxs,
                                            ),
                                            Expanded(
                                              child: Text(
                                                AppLocalizations
                                                    .deleteAccountLowercaseHint(),
                                                style: AppTextStyles.labelMedium
                                                    .copyWith(
                                                  color: errorColor,
                                                  letterSpacing: 0,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                              ],
                            ),
                          ),
                        ),

                        // 4. Pinned Bottom Destructive CTA Bar
                        Container(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.md,
                            AppSpacing.xl,
                            MediaQuery.of(context).padding.bottom +
                                AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            border: Border(
                              top: BorderSide(color: borderColor),
                            ),
                            boxShadow: AppShadows.navBar(isDark),
                          ),
                          child: AppButton(
                            label: AppLocalizations.deleteAccountPrimaryCta(),
                            variant: AppButtonVariant.danger,
                            isLoading: _isDeleting,
                            onPressed:
                                _canProceed ? _onDeleteButtonTapped : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    required Color fieldBg,
    required Color borderColor,
    required Color focusColor,
    required Color errorColor,
    required Color subTextColor,
    String? errorText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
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
      suffixIcon: suffixIcon,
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
        borderSide: BorderSide(color: focusColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: errorColor, width: 2),
      ),
    );
  }
}
