import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/notification_service.dart';
import '../../core/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/input_formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/miraiku_logo.dart';
import '../../core/widgets/password_rules_checklist.dart';
import '../../data/legal/legal_documents.dart';
import '../profile/account_validators.dart';
import '../profile/screen_legal_document.dart';
import 'screen_login_success.dart';
import 'widgets/japanese_auth_ornaments.dart';

/// Unified, Japanese-styled Authentication Screen for MIRAIku supporting:
/// - Smooth segmented mode switch ("Masuk | Daftar") in a single screen
/// - Subtle Japanese Seigaiha wave backdrop, floating Mochi mascot, and Hanko `未来` stamp
/// - Strict shared allow-list validation (`U+0021..U+007E`) for Email and Registration Password
/// - Unrestricted Login Password input (no character restriction, no `.trim()`) for legacy compatibility
/// - Real-time password strength indicator & 4-rule registration checklist
/// - Mandatory Terms & Conditions + Privacy Policy consent checkbox with tappable links
/// - Email verification ("Cek Emailmu") card with masked email & 60s resend cooldown
/// - Neutral Forgot Password bottom sheet with 60s resend cooldown
/// - Google Sign-In with automatic display name extraction and offline-first vector 'G' icon
/// - Client-side failed-attempt rate-limit cooldown
class AuthScreen extends StatefulWidget {
  /// Optional callback overrides for deterministic widget testing without live network calls.
  final Future<void> Function(String email, String password)? onSignInOverride;

  /// Optional sign-up override. Return `true` if email verification is required
  /// (triggers the "Check Your Email" state), or `false` for immediate login.
  final Future<bool> Function({
    required String displayName,
    required String email,
    required String password,
  })? onSignUpOverride;

  final Future<void> Function(String email)? onResendVerificationOverride;
  final Future<void> Function(String email)? onResetPasswordOverride;
  final Future<void> Function()? onGoogleSignInOverride;

  /// Optional RPC override for `get_email_status` (invoked ONLY after
  /// `signInWithPassword` fails with invalid credentials).
  final Future<String> Function(String email)? onCheckEmailStatusOverride;

  const AuthScreen({
    super.key,
    this.onSignInOverride,
    this.onSignUpOverride,
    this.onResendVerificationOverride,
    this.onResetPasswordOverride,
    this.onGoogleSignInOverride,
    this.onCheckEmailStatusOverride,
  });

  /// Masks an email address for display on the verification card
  /// (e.g. `ahmad@gmail.com` -> `a***@gmail.com`, `a@b.co` -> `a***@b.co`).
  static String maskEmailAddress(String email) {
    final String trimmed = email.trim();
    final int atIndex = trimmed.indexOf('@');
    if (atIndex <= 0) return trimmed;
    final String local = trimmed.substring(0, atIndex);
    final String domain = trimmed.substring(atIndex);
    final String firstChar = local.substring(0, 1);
    return '$firstChar***$domain';
  }

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final ScrollController _scrollController = ScrollController();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool _isLoginMode = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToLegal = false;

  // Touch / submit tracking so validation errors only appear after interaction
  bool _nameTouched = false;
  bool _emailTouched = false;
  bool _passwordTouched = false;
  bool _confirmTouched = false;
  bool _submitAttempted = false;

  // Inline errors triggered immediately when an input formatter rejects forbidden chars
  String? _emailForbiddenError;
  String? _passwordForbiddenError;
  String? _confirmForbiddenError;

  // Inline banner error (generic login error, offline, rate limit, unverified)
  String? _bannerErrorMessage;
  bool _canResendFromBanner = false;

  // Client-side rate limit protection after repeated consecutive failures
  int _consecutiveFailures = 0;
  int _rateLimitSecondsRemaining = 0;
  Timer? _rateLimitTimer;

  // "Check Your Email" verification view state
  bool _isAwaitingEmailVerification = false;
  String _verificationEmail = '';
  int _verificationResendSeconds = 0;
  bool _isResendingVerification = false;
  Timer? _verificationCooldownTimer;

  late final EmailInputFormatter _emailFormatter = EmailInputFormatter(
    onForbiddenInput: () {
      if (!mounted) return;
      final String msg = AppLocalizations.emailErrorNoSpacesOrEmoji();
      if (_emailForbiddenError != msg) {
        setState(() => _emailForbiddenError = msg);
      }
    },
    onValidInput: () {
      if (!mounted) return;
      if (_emailForbiddenError != null) {
        setState(() => _emailForbiddenError = null);
      }
    },
  );

  late final PasswordInputFormatter _signUpPasswordFormatter =
      PasswordInputFormatter(
    onForbiddenInput: () {
      if (!mounted) return;
      final String msg = AppLocalizations.passwordErrorNoSpacesOrEmoji();
      if (_passwordForbiddenError != msg) {
        setState(() => _passwordForbiddenError = msg);
      }
    },
    onValidInput: () {
      if (!mounted) return;
      if (_passwordForbiddenError != null) {
        setState(() => _passwordForbiddenError = null);
      }
    },
  );

  late final PasswordInputFormatter _confirmPasswordFormatter =
      PasswordInputFormatter(
    onForbiddenInput: () {
      if (!mounted) return;
      final String msg = AppLocalizations.passwordErrorNoSpacesOrEmoji();
      if (_confirmForbiddenError != msg) {
        setState(() => _confirmForbiddenError = msg);
      }
    },
    onValidInput: () {
      if (!mounted) return;
      if (_confirmForbiddenError != null) {
        setState(() => _confirmForbiddenError = null);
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
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLegalDocument(LegalDocumentType.termsOfService);
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLegalDocument(LegalDocumentType.privacyPolicy);

    _setupFocusListeners();
  }

  void _setupFocusListeners() {
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus && _nameController.text.isNotEmpty) {
        if (!_nameTouched && mounted) setState(() => _nameTouched = true);
      } else if (_nameFocus.hasFocus) {
        _scrollFocusedNodeIntoView(_nameFocus);
      }
    });
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus && _emailController.text.isNotEmpty) {
        if (!_emailTouched && mounted) setState(() => _emailTouched = true);
      } else if (_emailFocus.hasFocus) {
        _scrollFocusedNodeIntoView(_emailFocus);
      }
    });
    _passwordFocus.addListener(() {
      if (!_passwordFocus.hasFocus && _passwordController.text.isNotEmpty) {
        if (!_passwordTouched && mounted) {
          setState(() => _passwordTouched = true);
        }
      } else if (_passwordFocus.hasFocus) {
        _scrollFocusedNodeIntoView(_passwordFocus);
      }
    });
    _confirmPasswordFocus.addListener(() {
      if (!_confirmPasswordFocus.hasFocus &&
          _confirmPasswordController.text.isNotEmpty) {
        if (!_confirmTouched && mounted) setState(() => _confirmTouched = true);
      } else if (_confirmPasswordFocus.hasFocus) {
        _scrollFocusedNodeIntoView(_confirmPasswordFocus);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Precache mascot images for smooth 60fps mode transitions
    precacheImage(const AssetImage('assets/images/mochi_menyapa.png'), context);
    precacheImage(
      const AssetImage('assets/images/mochi_semangat.png'),
      context,
    );
    precacheImage(const AssetImage('assets/images/mochi_senang.png'), context);
  }

  void _scrollFocusedNodeIntoView(FocusNode node) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final BuildContext? targetContext = node.context;
      if (targetContext == null) return;
      final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
      Scrollable.ensureVisible(
        targetContext,
        duration: reduceMotion ? Duration.zero : AppSpacing.animFast,
        curve: Curves.easeOutCubic,
        alignment: 0.25,
      );
    });
  }

  @override
  void dispose() {
    _rateLimitTimer?.cancel();
    _verificationCooldownTimer?.cancel();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _scrollController.dispose();

    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();

    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();

    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ==========================================
  // 🔍 REAL-TIME VALIDATION HELPERS
  // ==========================================

  String get _displayName => _nameController.text;
  String get _email => _emailController.text;
  String get _password => _passwordController.text;
  String get _confirmPassword => _confirmPasswordController.text;

  PasswordRulesResult get _signUpPasswordRules =>
      InputValidators.evaluatePasswordRules(newPassword: _password);

  PasswordStrength get _signUpPasswordStrength =>
      InputValidators.evaluatePasswordStrength(_password);

  String? _computeDisplayNameError([String? langCode]) {
    final DisplayNameError? err =
        AccountValidators.validateDisplayName(_displayName);
    return switch (err) {
      null => null,
      DisplayNameError.empty =>
        AppLocalizations.editProfileDisplayNameEmpty(langCode),
      DisplayNameError.tooShort =>
        AppLocalizations.editProfileDisplayNameTooShort(langCode),
      DisplayNameError.tooLong =>
        AppLocalizations.editProfileDisplayNameTooLong(langCode),
      DisplayNameError.invalidCharacters =>
        AppLocalizations.editProfileDisplayNameInvalidChars(langCode),
      DisplayNameError.noAlphanumeric =>
        AppLocalizations.editProfileDisplayNameNoAlphanumeric(langCode),
    };
  }

  String? get _visibleDisplayNameError {
    if (!_nameTouched && !_submitAttempted) return null;
    return _computeDisplayNameError();
  }

  String? get _visibleEmailError {
    if (_emailForbiddenError != null) {
      return AppLocalizations.emailErrorNoSpacesOrEmoji();
    }
    if (!_emailTouched && !_submitAttempted) return null;
    return InputValidators.validateEmail(_email);
  }

  String? get _visiblePasswordError {
    if (_isLoginMode) {
      if (!_passwordTouched && !_submitAttempted) return null;
      if (_password.isEmpty) {
        return AppLocalizations.passwordErrorEmpty();
      }
      return null;
    }

    if (_passwordForbiddenError != null) {
      return AppLocalizations.passwordErrorNoSpacesOrEmoji();
    }
    if (!_passwordTouched && !_submitAttempted) return null;
    return InputValidators.validatePassword(_password);
  }

  String? get _visibleConfirmPasswordError {
    if (_isLoginMode) return null;
    if (_confirmForbiddenError != null) {
      return AppLocalizations.passwordErrorNoSpacesOrEmoji();
    }
    if (!_confirmTouched && !_submitAttempted) return null;
    if (_confirmPassword.isEmpty) {
      return AppLocalizations.authConfirmPasswordEmpty();
    }
    if (_confirmPassword != _password) {
      return AppLocalizations.changePassConfirmMismatch();
    }
    return null;
  }

  bool get _isLoginFormValid {
    return _emailForbiddenError == null &&
        InputValidators.validateEmailError(_email) == null &&
        _password.isNotEmpty;
  }

  bool get _isSignUpFormValid {
    return _emailForbiddenError == null &&
        _passwordForbiddenError == null &&
        _confirmForbiddenError == null &&
        AccountValidators.validateDisplayName(_displayName) == null &&
        InputValidators.validateEmailError(_email) == null &&
        InputValidators.validatePasswordError(_password) == null &&
        _confirmPassword.isNotEmpty &&
        _confirmPassword == _password &&
        _agreedToLegal;
  }

  bool get _canSubmitPrimary {
    if (_isLoading || _rateLimitSecondsRemaining > 0) return false;
    return _isLoginMode ? _isLoginFormValid : _isSignUpFormValid;
  }

  // ==========================================
  // ⏱️ COOLDOWN & NETWORK HELPERS
  // ==========================================

  Future<bool> _hasNetworkConnection() async {
    if (widget.onSignInOverride != null ||
        widget.onSignUpOverride != null ||
        widget.onResendVerificationOverride != null ||
        widget.onResetPasswordOverride != null ||
        widget.onGoogleSignInOverride != null ||
        widget.onCheckEmailStatusOverride != null) {
      return true;
    }
    try {
      final results = await Connectivity().checkConnectivity();
      return !results.contains(ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  void _recordFailedAttempt() {
    _consecutiveFailures += 1;
    if (_consecutiveFailures >= 3) {
      final int lockSeconds = _consecutiveFailures >= 5 ? 30 : 15;
      _startRateLimitCooldown(lockSeconds);
    }
  }

  void _startRateLimitCooldown(int seconds) {
    _rateLimitTimer?.cancel();
    setState(() {
      _rateLimitSecondsRemaining = seconds;
    });
    _rateLimitTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_rateLimitSecondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _rateLimitSecondsRemaining = 0;
        });
      } else {
        setState(() {
          _rateLimitSecondsRemaining -= 1;
        });
      }
    });
  }

  void _startVerificationResendCooldown([int seconds = 60]) {
    _verificationCooldownTimer?.cancel();
    setState(() {
      _verificationResendSeconds = seconds;
    });
    _verificationCooldownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_verificationResendSeconds <= 1) {
          timer.cancel();
          setState(() {
            _verificationResendSeconds = 0;
          });
        } else {
          setState(() {
            _verificationResendSeconds -= 1;
          });
        }
      },
    );
  }

  void _switchAuthMode(bool loginMode) {
    if (_isLoading || _isLoginMode == loginMode) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoginMode = loginMode;
      _isAwaitingEmailVerification = false;
      _submitAttempted = false;
      _nameTouched = false;
      _emailTouched = false;
      _passwordTouched = false;
      _confirmTouched = false;
      _emailForbiddenError = null;
      _passwordForbiddenError = null;
      _confirmForbiddenError = null;
      _bannerErrorMessage = null;
      _canResendFromBanner = false;
      _passwordController.clear();
      _confirmPasswordController.clear();
    });
  }

  void _openLegalDocument(LegalDocumentType type) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LegalDocumentScreen(documentType: type),
      ),
    );
  }

  // ==========================================
  // 🔐 AUTHENTICATION ACTIONS
  // ==========================================

  Future<void> _handleDevQuickLogin() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _bannerErrorMessage = null;
    });
    try {
      try {
        await _supabase?.auth.signOut();
      } catch (_) {}

      await GameManager.startDevQuickLogin();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginSuccessScreen()),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handlePrimarySubmit() async {
    if (_isLoading || _rateLimitSecondsRemaining > 0) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _submitAttempted = true;
      _bannerErrorMessage = null;
      _canResendFromBanner = false;
    });

    if (_isLoginMode) {
      if (!_isLoginFormValid) return;
      await _submitSignIn();
    } else {
      if (!_isSignUpFormValid) return;
      await _submitSignUp();
    }
  }

  Future<void> _submitSignIn() async {
    final bool online = await _hasNetworkConnection();
    if (!online) {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorOffline();
      });
      return;
    }

    setState(() => _isLoading = true);

    final String email = _emailController.text.trim();
    // Never trim or character-restrict login password so legacy accounts
    // with spaces or special characters can still sign in.
    final String password = _passwordController.text;

    try {
      if (widget.onSignInOverride != null) {
        await widget.onSignInOverride!(email, password);
        _consecutiveFailures = 0;
        _passwordController.clear();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginSuccessScreen()),
          );
        }
        return;
      }

      final supabase = _supabase;
      if (supabase == null) {
        throw const AuthException('Auth service unavailable');
      }

      await supabase.auth
          .signInWithPassword(email: email, password: password)
          .timeout(const Duration(seconds: 15));

      _consecutiveFailures = 0;

      await supabase.auth.updateUser(
        UserAttributes(
          data: {
            'setting_lang': globalLanguage.value,
            'setting_dark': globalDarkMode.value,
          },
        ),
      );

      await GameManager.setDevSession(false);
      await GameManager.fetchAndHydrateState();

      _passwordController.clear();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginSuccessScreen()),
        );
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      final String msg = error.message.toLowerCase();
      if (msg.contains('email not confirmed') ||
          msg.contains('not confirmed')) {
        setState(() {
          _verificationEmail = email;
          _bannerErrorMessage = AppLocalizations.authErrorEmailNotVerified();
          _canResendFromBanner = true;
        });
      } else if (error.statusCode == '429' ||
          msg.contains('rate limit') ||
          msg.contains('too many')) {
        _startRateLimitCooldown(30);
        setState(() {
          _bannerErrorMessage = AppLocalizations.authErrorRateLimited();
        });
      } else {
        // Invalid credentials: record failed attempt for client-side rate limiting,
        // then query `get_email_status` RPC ONLY after login failure.
        _recordFailedAttempt();
        final _LoginEmailStatus status =
            await _resolveEmailStatusAfterFailedLogin(email);
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showLoginCredentialErrorPopup(status);
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorNetworkTimeout();
      });
    } on SocketException {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorOffline();
      });
    } catch (_) {
      if (!mounted) return;
      _recordFailedAttempt();
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorGeneric();
      });
    } finally {
      if (mounted && _isLoading) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Calls `get_email_status` RPC ONLY after `signInWithPassword` fails with
  /// invalid credentials. Never logs email/password, and falls back to
  /// [_LoginEmailStatus.unknown] if the RPC fails or is unreachable.
  Future<_LoginEmailStatus> _resolveEmailStatusAfterFailedLogin(
    String email,
  ) async {
    try {
      if (widget.onCheckEmailStatusOverride != null) {
        final String raw = await widget.onCheckEmailStatusOverride!(email);
        return _LoginEmailStatus.fromRpcValue(raw);
      }
      final supabase = _supabase;
      if (supabase == null) return _LoginEmailStatus.unknown;
      final dynamic raw = await supabase
          .rpc(
            'get_email_status',
            params: {'p_email': email.trim().toLowerCase()},
          )
          .timeout(const Duration(seconds: 8));
      return _LoginEmailStatus.fromRpcValue(raw);
    } catch (_) {
      return _LoginEmailStatus.unknown;
    }
  }

  Future<void> _submitSignUp() async {
    final bool online = await _hasNetworkConnection();
    if (!online) {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorOffline();
      });
      return;
    }

    final String normalizedName = AccountValidators.normalizeDisplayName(
      _displayName,
    );
    final String email = _emailController.text;
    final String password = _passwordController.text;

    // Final safety-net validation before submit (in case autofill bypassed formatters)
    final DisplayNameError? nameErr =
        AccountValidators.validateDisplayName(normalizedName);
    final String? emailErr = InputValidators.validateEmail(email);
    final String? passErr = InputValidators.validatePassword(password);
    if (nameErr != null ||
        emailErr != null ||
        passErr != null ||
        _confirmPassword != password ||
        !_agreedToLegal) {
      setState(() => _submitAttempted = true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (widget.onSignUpOverride != null) {
        final bool requiresVerification = await widget.onSignUpOverride!(
          displayName: normalizedName,
          email: email,
          password: password,
        );
        _consecutiveFailures = 0;
        _passwordController.clear();
        _confirmPasswordController.clear();

        if (!mounted) return;
        if (requiresVerification) {
          setState(() {
            _verificationEmail = email;
            _isAwaitingEmailVerification = true;
          });
          _startVerificationResendCooldown(60);
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginSuccessScreen()),
          );
        }
        return;
      }

      final supabase = _supabase;
      if (supabase == null) {
        throw const AuthException('Auth service unavailable');
      }

      final Map<String, dynamic> newUserMetadata = {
        'display_name': normalizedName.isEmpty
            ? AppLocalizations.authDefaultNewLearnerName()
            : normalizedName,
        'bio': AppLocalizations.authDefaultNewLearnerBio(),
        'setting_lang': globalLanguage.value,
        'setting_dark': globalDarkMode.value,
        'gm_xp': 0,
        'gm_hearts': 5,
        'gm_streak': 1,
        'gm_streak_shields': 1,
        'is_premium': false,
      };

      final AuthResponse response = await supabase.auth
          .signUp(
            email: email,
            password: password,
            data: newUserMetadata,
          )
          .timeout(const Duration(seconds: 15));

      _consecutiveFailures = 0;

      if (!mounted) return;

      final identities = response.user?.identities;
      if (identities != null && identities.isEmpty) {
        _passwordController.clear();
        _confirmPasswordController.clear();
        _showAccountExistsDialog();
        return;
      }

      if (response.session == null) {
        // Check whether immediate login works or if email confirmation is required by Supabase
        try {
          await supabase.auth
              .signInWithPassword(email: email, password: password)
              .timeout(const Duration(seconds: 10));
        } on AuthException catch (signInErr) {
          final String errLower = signInErr.message.toLowerCase();
          if (errLower.contains('email not confirmed') ||
              errLower.contains('not confirmed')) {
            _passwordController.clear();
            _confirmPasswordController.clear();
            if (mounted) {
              setState(() {
                _verificationEmail = email;
                _isAwaitingEmailVerification = true;
              });
              _startVerificationResendCooldown(60);
            }
            return;
          }
          rethrow;
        }
      }

      _passwordController.clear();
      _confirmPasswordController.clear();

      await GameManager.setDevSession(false);
      await GameManager.initializeNewAccount(
        displayName: newUserMetadata['display_name'] as String?,
        bio: newUserMetadata['bio'] as String?,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginSuccessScreen()),
        );
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      final String msg = error.message.toLowerCase();
      if (msg.contains('already registered') ||
          msg.contains('already exists') ||
          msg.contains('user_already_exists') ||
          msg.contains('already in use')) {
        _showAccountExistsDialog();
      } else if (msg.contains('email not confirmed') ||
          msg.contains('not confirmed')) {
        _passwordController.clear();
        _confirmPasswordController.clear();
        setState(() {
          _verificationEmail = email;
          _isAwaitingEmailVerification = true;
        });
        _startVerificationResendCooldown(60);
      } else if (error.statusCode == '429' ||
          msg.contains('rate limit') ||
          msg.contains('too many')) {
        _startRateLimitCooldown(30);
        setState(() {
          _bannerErrorMessage = AppLocalizations.authErrorRateLimited();
        });
      } else if (msg.contains('weak') || msg.contains('password')) {
        setState(() {
          _bannerErrorMessage = AppLocalizations.changePassWeakServerError();
        });
      } else {
        _recordFailedAttempt();
        setState(() {
          _bannerErrorMessage = AppLocalizations.authErrorGeneric();
        });
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorNetworkTimeout();
      });
    } on SocketException {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorOffline();
      });
    } catch (_) {
      if (!mounted) return;
      _recordFailedAttempt();
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorGeneric();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResendVerificationEmail() async {
    if (_isResendingVerification ||
        _verificationResendSeconds > 0 ||
        _verificationEmail.isEmpty) {
      return;
    }

    final bool online = await _hasNetworkConnection();
    if (!online) {
      if (!mounted) return;
      AppSnackbar.showError(context, AppLocalizations.authErrorOffline());
      return;
    }

    setState(() => _isResendingVerification = true);
    try {
      if (widget.onResendVerificationOverride != null) {
        await widget.onResendVerificationOverride!(_verificationEmail);
      } else {
        await _supabase?.auth
            .resend(type: OtpType.signup, email: _verificationEmail)
            .timeout(const Duration(seconds: 15));
      }
      if (!mounted) return;
      _startVerificationResendCooldown(60);
      AppSnackbar.showSuccess(
        context,
        AppLocalizations.authVerifyEmailResentSnackbar(),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.statusCode == '429' ||
          e.message.toLowerCase().contains('rate limit')) {
        _startVerificationResendCooldown(60);
        AppSnackbar.showError(context, AppLocalizations.authErrorRateLimited());
      } else {
        AppSnackbar.showError(context, AppLocalizations.authErrorGeneric());
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, AppLocalizations.authErrorGeneric());
    } finally {
      if (mounted) setState(() => _isResendingVerification = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return;

    final bool online = await _hasNetworkConnection();
    if (!online) {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorOffline();
      });
      return;
    }

    final String selectedLanguage = globalLanguage.value;
    final bool selectedDarkMode = globalDarkMode.value;
    setState(() {
      _isLoading = true;
      _bannerErrorMessage = null;
    });

    try {
      if (widget.onGoogleSignInOverride != null) {
        await widget.onGoogleSignInOverride!();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginSuccessScreen()),
          );
        }
        return;
      }

      const String webClientId = AppConfig.googleWebClientId;
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: webClientId,
      );

      try {
        await googleSignIn.signOut();
      } catch (_) {}

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      // User cancelled the account picker — exit quietly without showing an error
      if (googleUser == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? accessToken = googleAuth.accessToken;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw const AuthException('Google ID token missing');
      }

      final supabase = _supabase;
      if (supabase == null) {
        throw const AuthException('Auth service unavailable');
      }

      final AuthResponse res = await supabase.auth
          .signInWithIdToken(
            provider: OAuthProvider.google,
            idToken: idToken,
            accessToken: accessToken,
          )
          .timeout(const Duration(seconds: 20));

      final User? user = res.user;
      if (user != null) {
        final Map<String, dynamic> meta = user.userMetadata ?? {};
        final String existingDisplayName = AccountValidators.normalizeDisplayName(
          (meta['display_name'] ?? '').toString(),
        );
        final bool isAlreadyInitialized = existingDisplayName.isNotEmpty;

        if (!isAlreadyInitialized) {
          // Safely derive display name from Google account or fallback
          final String rawGoogleName =
              (googleUser.displayName ??
                      meta['full_name'] ??
                      meta['name'] ??
                      '')
                  .toString();
          String safeDisplayName = AccountValidators.normalizeDisplayName(
            rawGoogleName,
          );
          if (safeDisplayName.length >
              AccountValidators.maxDisplayNameLength) {
            safeDisplayName = safeDisplayName.substring(
              0,
              AccountValidators.maxDisplayNameLength,
            );
          }
          if (AccountValidators.validateDisplayName(safeDisplayName) != null) {
            safeDisplayName = AppLocalizations.authDefaultNewLearnerName();
          }

          final Map<String, dynamic> newUserMetadata = {
            'display_name': safeDisplayName,
            'bio': AppLocalizations.authDefaultNewLearnerBio(),
            'setting_lang': selectedLanguage,
            'setting_dark': selectedDarkMode,
            'gm_xp': 0,
            'gm_hearts': 5,
            'gm_streak': 1,
            'gm_streak_shields': 1,
            'is_premium': false,
          };

          await supabase.auth.updateUser(UserAttributes(data: newUserMetadata));
          await GameManager.setDevSession(false);
          await GameManager.initializeNewAccount(
            displayName: safeDisplayName,
            bio: newUserMetadata['bio'] as String?,
          );
        } else {
          await supabase.auth.updateUser(
            UserAttributes(
              data: {
                'setting_lang': selectedLanguage,
                'setting_dark': selectedDarkMode,
              },
            ),
          );
          await GameManager.setDevSession(false);
          await GameManager.fetchAndHydrateState();
        }

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginSuccessScreen()),
          );
        }
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      final String code = e.code.toLowerCase();
      // Ignore user cancellation error codes from Google Sign-In SDK
      if (code.contains('canceled') ||
          code.contains('cancelled') ||
          code.contains('sign_in_canceled')) {
        return;
      }
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorGoogleFailed();
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorNetworkTimeout();
      });
    } on SocketException {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorOffline();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _bannerErrorMessage = AppLocalizations.authErrorGoogleFailed();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showLoginCredentialErrorPopup(_LoginEmailStatus status) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final bool isDark = globalDarkMode.value;
        final Color primaryColor =
            isDark ? AppColors.primaryDark : AppColors.primaryLight;
        final Color errorColor =
            isDark ? AppColors.errorDark : AppColors.errorLight;
        final Color textColor =
            isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
        final Color subColor =
            isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

        final IconData iconData = switch (status) {
          _LoginEmailStatus.notFound => Icons.person_add_alt_1_rounded,
          _LoginEmailStatus.password => Icons.lock_outline_rounded,
          _LoginEmailStatus.googleOnly => Icons.account_circle_outlined,
          _LoginEmailStatus.unknown => Icons.error_outline_rounded,
        };
        final Color accentColor = switch (status) {
          _LoginEmailStatus.notFound => primaryColor,
          _LoginEmailStatus.password => errorColor,
          _LoginEmailStatus.googleOnly => primaryColor,
          _LoginEmailStatus.unknown => errorColor,
        };
        final String message = switch (status) {
          _LoginEmailStatus.notFound =>
            AppLocalizations.authPopupNotFoundMessage(),
          _LoginEmailStatus.password =>
            AppLocalizations.authPopupWrongPasswordMessage(),
          _LoginEmailStatus.googleOnly =>
            AppLocalizations.authPopupGoogleOnlyMessage(),
          _LoginEmailStatus.unknown =>
            AppLocalizations.authErrorInvalidCredentials(),
        };

        return Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: message,
          child: AlertDialog(
            backgroundColor:
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
            ),
            contentPadding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      iconData,
                      size: 36,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (status == _LoginEmailStatus.notFound) ...[
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: AppLocalizations.authPopupCloseCta(),
                            variant: AppButtonVariant.text,
                            foregroundColor: subColor,
                            height: AppSpacing.minTapTarget,
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label:
                                AppLocalizations.authPopupNotFoundSignUpCta(),
                            height: AppSpacing.minTapTarget,
                            borderRadius: AppSpacing.radiusMd,
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              _switchAuthMode(false);
                            },
                          ),
                        ),
                      ],
                    ),
                  ] else if (status == _LoginEmailStatus.password) ...[
                    AppButton(
                      label: AppLocalizations.authPopupTryAgainCta(),
                      height: AppSpacing.minTapTarget,
                      borderRadius: AppSpacing.radiusMd,
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        if (!mounted) return;
                        setState(() {
                          _passwordController.clear();
                          _passwordTouched = false;
                          _submitAttempted = false;
                        });
                        _passwordFocus.requestFocus();
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: AppLocalizations.authForgotPasswordLink(),
                      variant: AppButtonVariant.text,
                      foregroundColor: primaryColor,
                      height: AppSpacing.minTapTarget,
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _showForgotPasswordBottomSheet();
                      },
                    ),
                  ] else if (status == _LoginEmailStatus.googleOnly) ...[
                    AppButton(
                      label: AppLocalizations.authContinueWithGoogle(),
                      variant: AppButtonVariant.secondary,
                      height: AppSpacing.minTapTarget,
                      borderRadius: AppSpacing.radiusMd,
                      customChild: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const GoogleGLogoIcon(size: 18),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: Text(
                              AppLocalizations.authContinueWithGoogle(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleMedium.copyWith(
                                color: textColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _handleGoogleSignIn();
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: AppLocalizations.authPopupCloseCta(),
                      variant: AppButtonVariant.text,
                      foregroundColor: subColor,
                      height: AppSpacing.minTapTarget,
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ] else ...[
                    AppButton(
                      label: AppLocalizations.authPopupCloseCta(),
                      height: AppSpacing.minTapTarget,
                      borderRadius: AppSpacing.radiusMd,
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAccountExistsDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final bool isDark = globalDarkMode.value;
        final Color primaryColor =
            isDark ? AppColors.primaryDark : AppColors.primaryLight;
        final Color textColor =
            isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
        final Color subColor =
            isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
        final String message = AppLocalizations.authAccountExistsMessage();

        return Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: message,
          child: AlertDialog(
            backgroundColor:
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
            ),
            contentPadding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_search_rounded,
                      size: 36,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: AppLocalizations.authPopupCloseCta(),
                          variant: AppButtonVariant.text,
                          foregroundColor: subColor,
                          height: AppSpacing.minTapTarget,
                          onPressed: () => Navigator.pop(dialogContext),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: AppLocalizations.authAccountExistsSignInCta(),
                          height: AppSpacing.minTapTarget,
                          borderRadius: AppSpacing.radiusMd,
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            _switchAuthMode(true);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showForgotPasswordBottomSheet() {
    FocusScope.of(context).unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _ForgotPasswordBottomSheet(
          initialEmail: _emailController.text,
          hasNetworkConnection: _hasNetworkConnection,
          onSendResetEmail: (String targetEmail) async {
            if (widget.onResetPasswordOverride != null) {
              await widget.onResetPasswordOverride!(targetEmail);
            } else {
              final supabase = _supabase;
              if (supabase == null) {
                throw const AuthException('Auth service unavailable');
              }
              await supabase.auth
                  .resetPasswordForEmail(targetEmail)
                  .timeout(const Duration(seconds: 15));
            }
          },
        );
      },
    );
  }

  // ==========================================
  // 🎨 UI BUILDERS
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ValueListenableBuilder<bool>(
      valueListenable: globalDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<String>(
          valueListenable: globalLanguage,
          builder: (context, lang, _) {
            final Color bgColor =
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
            final Color textColor =
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
            final Color subColor = isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;
            final Color cardColor =
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
            final Color fieldBg = isDark
                ? AppColors.surfaceVariantDark
                : AppColors.surfaceVariantLight;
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

            final String mascotAsset = _isAwaitingEmailVerification
                ? 'assets/images/mochi_senang.png'
                : (_isLoginMode
                      ? 'assets/images/mochi_menyapa.png'
                      : 'assets/images/mochi_semangat.png');

            final String jpGreeting = _isLoginMode
                ? AppLocalizations.authGreetingLoginJp()
                : AppLocalizations.authGreetingSignUpJp();
            final String romajiGreeting = _isLoginMode
                ? AppLocalizations.authGreetingLoginRomaji()
                : AppLocalizations.authGreetingSignUpRomaji();

            return Scaffold(
              backgroundColor: bgColor,
              resizeToAvoidBottomInset: true,
              body: Stack(
                children: [
                  // 1. Subtle Japanese Seigaiha wave backdrop + optional falling sakura
                  JapaneseAuthBackdrop(isDark: isDark),

                  // 2. Scrollable foreground content
                  SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                            vertical: AppSpacing.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Top Utility Row (Back button if canPop + Language/Theme Pill)
                              _buildTopUtilityBar(
                                isDark: isDark,
                                lang: lang,
                                primaryColor: primaryColor,
                                textColor: textColor,
                                borderColor: borderColor,
                              ),
                              const SizedBox(height: AppSpacing.md),

                              // Mascot + Hanko stamp + MIRAIku logo + Japanese greeting pill
                              _buildBrandHeader(
                                isDark: isDark,
                                mascotAsset: mascotAsset,
                                jpGreeting: jpGreeting,
                                romajiGreeting: romajiGreeting,
                                primaryColor: primaryColor,
                                textColor: textColor,
                                subColor: subColor,
                                borderColor: borderColor,
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Main Card: either "Check Your Email" verification card or Auth Form
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusXxl,
                                  ),
                                  border: Border.all(color: borderColor),
                                  boxShadow: AppShadows.card(isDark),
                                ),
                                padding: const EdgeInsets.all(AppSpacing.xl),
                                child: reduceMotion
                                    ? (_isAwaitingEmailVerification
                                          ? _buildVerifyEmailCardContent(
                                              isDark: isDark,
                                              primaryColor: primaryColor,
                                              textColor: textColor,
                                              subColor: subColor,
                                              borderColor: borderColor,
                                            )
                                          : _buildAuthFormCardContent(
                                              isDark: isDark,
                                              reduceMotion: reduceMotion,
                                              primaryColor: primaryColor,
                                              textColor: textColor,
                                              subColor: subColor,
                                              fieldBg: fieldBg,
                                              borderColor: borderColor,
                                              successColor: successColor,
                                              warningColor: warningColor,
                                              errorColor: errorColor,
                                            ))
                                    : AnimatedSwitcher(
                                        duration: AppSpacing.animNormal,
                                        switchInCurve: Curves.easeOutCubic,
                                        switchOutCurve: Curves.easeInCubic,
                                        child: _isAwaitingEmailVerification
                                            ? _buildVerifyEmailCardContent(
                                                isDark: isDark,
                                                primaryColor: primaryColor,
                                                textColor: textColor,
                                                subColor: subColor,
                                                borderColor: borderColor,
                                              )
                                            : _buildAuthFormCardContent(
                                                isDark: isDark,
                                                reduceMotion: reduceMotion,
                                                primaryColor: primaryColor,
                                                textColor: textColor,
                                                subColor: subColor,
                                                fieldBg: fieldBg,
                                                borderColor: borderColor,
                                                successColor: successColor,
                                                warningColor: warningColor,
                                                errorColor: errorColor,
                                              ),
                                      ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTopUtilityBar({
    required bool isDark,
    required String lang,
    required Color primaryColor,
    required Color textColor,
    required Color borderColor,
  }) {
    final bool canPop = Navigator.of(context).canPop();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (canPop)
          Semantics(
            button: true,
            label: AppLocalizations.settingsBackSemantics(),
            child: IconButton(
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTapTarget,
                minHeight: AppSpacing.minTapTarget,
              ),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: textColor,
                size: 20,
              ),
              onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            ),
          )
        else
          const SizedBox(width: AppSpacing.minTapTarget),

        // Unified Language (ID/EN) + Theme (Light/Dark) Pill
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.surfaceDark.withValues(alpha: 0.9)
                : AppColors.surfaceLight.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: borderColor),
            boxShadow: AppShadows.card(isDark),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: AppLocalizations.authToggleLanguageSemantics(),
                child: InkWell(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(AppSpacing.radiusPill),
                  ),
                  onTap: () async {
                    await SettingsController.instance.toggleLanguage();
                    final prefs = await SharedPreferences.getInstance();
                    if (prefs.getBool('is_daily_reminder_on') ?? false) {
                      NotificationService().scheduleDailyStudyReminder(
                        globalLanguage.value,
                      );
                    }
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.minTapTarget,
                      minHeight: AppSpacing.minTapTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                          child: Text(
                            lang.toUpperCase(),
                            style: AppTextStyles.labelMedium.copyWith(
                              color: primaryColor,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(width: 1, height: 20, color: borderColor),
              Semantics(
                button: true,
                label: AppLocalizations.authToggleThemeSemantics(),
                child: InkWell(
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(AppSpacing.radiusPill),
                  ),
                  onTap: () async {
                    await SettingsController.instance.toggleTheme();
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.minTapTarget,
                      minHeight: AppSpacing.minTapTarget,
                    ),
                    child: Center(
                      child: Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        color: isDark
                            ? AppColors.accentDark
                            : AppColors.secondaryLight,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBrandHeader({
    required bool isDark,
    required String mascotAsset,
    required String jpGreeting,
    required String romajiGreeting,
    required Color primaryColor,
    required Color textColor,
    required Color subColor,
    required Color borderColor,
  }) {
    return Column(
      children: [
        IdleMochiHeaderAvatar(
          assetPath: mascotAsset,
          isDark: isDark,
          size: 92,
        ),
        const SizedBox(height: AppSpacing.sm),
        const MiraikuLogo(
          fontSize: 34,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        AlternatingJapaneseGreetingChip(
          jpGreeting: jpGreeting,
          romajiGreeting: romajiGreeting,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildSegmentedModeSelector({
    required bool isDark,
    required bool reduceMotion,
    required Color primaryColor,
    required Color textColor,
    required Color subColor,
    required Color fieldBg,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: fieldBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeSegmentTab(
              label: AppLocalizations.authTabSignIn(),
              selected: _isLoginMode,
              isDark: isDark,
              reduceMotion: reduceMotion,
              primaryColor: primaryColor,
              textColor: textColor,
              subColor: subColor,
              onTap: () => _switchAuthMode(true),
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Expanded(
            child: _ModeSegmentTab(
              label: AppLocalizations.authTabSignUp(),
              selected: !_isLoginMode,
              isDark: isDark,
              reduceMotion: reduceMotion,
              primaryColor: primaryColor,
              textColor: textColor,
              subColor: subColor,
              onTap: () => _switchAuthMode(false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthFormCardContent({
    required bool isDark,
    required bool reduceMotion,
    required Color primaryColor,
    required Color textColor,
    required Color subColor,
    required Color fieldBg,
    required Color borderColor,
    required Color successColor,
    required Color warningColor,
    required Color errorColor,
  }) {
    final String headingTitle = _isLoginMode
        ? AppLocalizations.authLoginTitle()
        : AppLocalizations.authSignUpTitle();
    final String headingSubtitle = _isLoginMode
        ? AppLocalizations.authLoginSubtitle()
        : AppLocalizations.authSignUpSubtitle();

    final String primaryCtaLabel = _rateLimitSecondsRemaining > 0
        ? AppLocalizations.authCooldownButtonLabel(_rateLimitSecondsRemaining)
        : (_isLoginMode
              ? AppLocalizations.authSignInCta()
              : AppLocalizations.authSignUpCta());

    return AutofillGroup(
      key: const ValueKey<String>('auth_form_content'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Segmented Tab Bar ("Masuk | Daftar")
          _buildSegmentedModeSelector(
            isDark: isDark,
            reduceMotion: reduceMotion,
            primaryColor: primaryColor,
            textColor: textColor,
            subColor: subColor,
            fieldBg: fieldBg,
            borderColor: borderColor,
          ),
          const SizedBox(height: AppSpacing.xl),

          // 2. Title & Subtitle
          Text(
            headingTitle,
            style: AppTextStyles.headlineMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            headingSubtitle,
            style: AppTextStyles.bodyMedium.copyWith(color: subColor),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 3. Inline Error or Cooldown Banner (if active)
          if (_rateLimitSecondsRemaining > 0) ...[
            _AuthStatusBanner(
              message: AppLocalizations.authCooldownBanner(
                _rateLimitSecondsRemaining,
              ),
              icon: Icons.timer_outlined,
              color: warningColor,
              containerColor: isDark
                  ? AppColors.warningContainerDark
                  : AppColors.warningContainerLight,
              textColor: textColor,
            ),
            const SizedBox(height: AppSpacing.md),
          ] else if (_bannerErrorMessage != null) ...[
            _AuthStatusBanner(
              message: _bannerErrorMessage!,
              icon: Icons.error_outline_rounded,
              color: errorColor,
              containerColor: isDark
                  ? AppColors.errorContainerDark
                  : AppColors.errorContainerLight,
              textColor: textColor,
              actionLabel: _canResendFromBanner
                  ? AppLocalizations.authVerifyEmailResendCta()
                  : null,
              onAction: _canResendFromBanner
                  ? () {
                      setState(() {
                        _isAwaitingEmailVerification = true;
                        _bannerErrorMessage = null;
                        _canResendFromBanner = false;
                      });
                      _handleResendVerificationEmail();
                    }
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // 4. Form Fields (Sign In vs Sign Up)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                if (!_isLoginMode) ...[
                  _AuthLabeledField(
                    label: AppLocalizations.authDisplayNameLabel(),
                    hintText: AppLocalizations.authDisplayNameHint(),
                    controller: _nameController,
                    focusNode: _nameFocus,
                    enabled: !_isLoading,
                    prefixIcon: Icons.person_outline_rounded,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    maxLength: AccountValidators.maxDisplayNameLength,
                    errorText: _visibleDisplayNameError,
                    textColor: textColor,
                    subColor: subColor,
                    fieldBg: fieldBg,
                    borderColor: borderColor,
                    primaryColor: primaryColor,
                    errorColor: errorColor,
                    onChanged: (_) {
                      setState(() {
                        if (!_nameTouched) _nameTouched = true;
                        _bannerErrorMessage = null;
                      });
                    },
                    onSubmitted: (_) => _emailFocus.requestFocus(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],

                // Email Field (shared across Sign In & Sign Up)
                _AuthLabeledField(
                  label: AppLocalizations.authEmailLabel(),
                  hintText: AppLocalizations.authEmailHint(),
                  controller: _emailController,
                  focusNode: _emailFocus,
                  enabled: !_isLoading,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: const [
                    AutofillHints.email,
                    AutofillHints.username,
                  ],
                  inputFormatters: [_emailFormatter],
                  errorText: _visibleEmailError,
                  textColor: textColor,
                  subColor: subColor,
                  fieldBg: fieldBg,
                  borderColor: borderColor,
                  primaryColor: primaryColor,
                  errorColor: errorColor,
                  onChanged: (_) {
                    setState(() {
                      if (!_emailTouched) _emailTouched = true;
                      _bannerErrorMessage = null;
                    });
                  },
                  onSubmitted: (_) => _passwordFocus.requestFocus(),
                ),
                const SizedBox(height: AppSpacing.md),

                // Password Field
                _AuthLabeledField(
                  label: AppLocalizations.authPasswordLabel(),
                  hintText: _isLoginMode
                      ? AppLocalizations.authLoginPasswordHint()
                      : AppLocalizations.authSignUpPasswordHint(),
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  enabled: !_isLoading,
                  prefixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  obscureText: _obscurePassword,
                  keyboardType: TextInputType.visiblePassword,
                  textInputAction: _isLoginMode
                      ? TextInputAction.done
                      : TextInputAction.next,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: _isLoginMode
                      ? const [AutofillHints.password]
                      : const [AutofillHints.newPassword],
                  inputFormatters:
                      _isLoginMode ? null : [_signUpPasswordFormatter],
                  errorText: _visiblePasswordError,
                  textColor: textColor,
                  subColor: subColor,
                  fieldBg: fieldBg,
                  borderColor: borderColor,
                  primaryColor: primaryColor,
                  errorColor: errorColor,
                  onToggleVisibility: () => setState(
                    () => _obscurePassword = !_obscurePassword,
                  ),
                  onChanged: (_) {
                    setState(() {
                      if (!_passwordTouched) _passwordTouched = true;
                      _bannerErrorMessage = null;
                    });
                  },
                  onSubmitted: (_) {
                    if (_isLoginMode) {
                      if (_canSubmitPrimary) _handlePrimarySubmit();
                    } else {
                      _confirmPasswordFocus.requestFocus();
                    }
                  },
                ),

                // Sign In: "Forgot password?" link
                if (_isLoginMode) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Semantics(
                      button: true,
                      label: AppLocalizations.authForgotPasswordLink(),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusSm,
                        ),
                        onTap: _isLoading
                            ? null
                            : _showForgotPasswordBottomSheet,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSpacing.minTapTarget,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppLocalizations.authForgotPasswordLink(),
                                  style: AppTextStyles.labelLarge.copyWith(
                                    color: primaryColor,
                                    letterSpacing: 0.2,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                // Sign Up: Real-Time Strength Bar, Rules Checklist, Confirm Password, Legal Consent
                if (!_isLoginMode) ...[
                  const SizedBox(height: AppSpacing.md),
                  if (_password.isNotEmpty) ...[
                    PasswordStrengthIndicator(
                      strength: _signUpPasswordStrength,
                      isDark: isDark,
                      errorColor: errorColor,
                      warningColor: warningColor,
                      successColor: successColor,
                      subTextColor: subColor,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  PasswordRulesChecklist(
                    rules: _signUpPasswordRules,
                    isDark: isDark,
                    successColor: successColor,
                    subTextColor: subColor,
                    textColor: textColor,
                    includeDifferentFromCurrent: false,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Confirm Password Field
                  _AuthLabeledField(
                    label: AppLocalizations.authConfirmPasswordLabel(),
                    hintText: AppLocalizations.authConfirmPasswordHint(),
                    controller: _confirmPasswordController,
                    focusNode: _confirmPasswordFocus,
                    enabled: !_isLoading,
                    prefixIcon: Icons.verified_user_outlined,
                    isPassword: true,
                    obscureText: _obscureConfirmPassword,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: const [AutofillHints.newPassword],
                    inputFormatters: [_confirmPasswordFormatter],
                    errorText: _visibleConfirmPasswordError,
                    textColor: textColor,
                    subColor: subColor,
                    fieldBg: fieldBg,
                    borderColor: borderColor,
                    primaryColor: primaryColor,
                    errorColor: errorColor,
                    onToggleVisibility: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                    onChanged: (_) {
                      setState(() {
                        if (!_confirmTouched) _confirmTouched = true;
                        _bannerErrorMessage = null;
                      });
                    },
                    onSubmitted: (_) {
                      if (_canSubmitPrimary) _handlePrimarySubmit();
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Legal Terms & Privacy Consent Checkbox
                  _buildLegalConsentRow(
                    isDark: isDark,
                    primaryColor: primaryColor,
                    textColor: textColor,
                    subColor: subColor,
                    borderColor: borderColor,
                    errorColor: errorColor,
                  ),
                ],
              ],
            ),

          const SizedBox(height: AppSpacing.xl),

          // 5. Primary Action Button ("Masuk" / "Daftar Akun")
          AppButton(
            label: primaryCtaLabel,
            isLoading: _isLoading,
            borderRadius: AppSpacing.radiusLg,
            onPressed: _canSubmitPrimary ? _handlePrimarySubmit : null,
          ),

          const SizedBox(height: AppSpacing.lg),

          // 6. "atau" / "or" Divider
          Row(
            children: [
              Expanded(child: Divider(color: borderColor)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  AppLocalizations.authOrDivider(),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: subColor,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Expanded(child: Divider(color: borderColor)),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // 7. Secondary Button: Continue with Google (Offline-first vector 'G' icon)
          AppButton(
            label: AppLocalizations.authContinueWithGoogle(),
            variant: AppButtonVariant.secondary,
            borderRadius: AppSpacing.radiusLg,
            onPressed: (_isLoading || _rateLimitSecondsRemaining > 0)
                ? null
                : _handleGoogleSignIn,
            customChild: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const GoogleGLogoIcon(size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    AppLocalizations.authContinueWithGoogle(),
                    style: AppTextStyles.titleMedium.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 8. Developer Quick Login (Debug Mode Only)
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: AppLocalizations.authDevQuickLogin(),
              variant: AppButtonVariant.secondary,
              icon: Icons.developer_mode_rounded,
              height: AppSpacing.minTapTarget,
              borderRadius: AppSpacing.radiusMd,
              backgroundColor: primaryColor.withValues(alpha: 0.08),
              borderColor: primaryColor.withValues(alpha: 0.45),
              foregroundColor: primaryColor,
              onPressed: _isLoading ? null : _handleDevQuickLogin,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegalConsentRow({
    required bool isDark,
    required Color primaryColor,
    required Color textColor,
    required Color subColor,
    required Color borderColor,
    required Color errorColor,
  }) {
    final bool showConsentError = _submitAttempted && !_agreedToLegal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: showConsentError ? errorColor : borderColor,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                checked: _agreedToLegal,
                label: AppLocalizations.authLegalConsentSemantics(),
                child: SizedBox(
                  width: AppSpacing.minTapTarget,
                  height: AppSpacing.minTapTarget,
                  child: Checkbox(
                    value: _agreedToLegal,
                    activeColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    onChanged: _isLoading
                        ? null
                        : (bool? checked) {
                            setState(() {
                              _agreedToLegal = checked ?? false;
                            });
                          },
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xs,
                    horizontal: AppSpacing.xxs,
                  ),
                  child: RichText(
                    text: TextSpan(
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: subColor,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(text: AppLocalizations.authLegalPrefix()),
                        TextSpan(
                          text: AppLocalizations.authLegalTermsLink(),
                          recognizer: _termsRecognizer,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: primaryColor,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                            decorationColor: primaryColor,
                          ),
                        ),
                        TextSpan(text: AppLocalizations.authLegalConnector()),
                        TextSpan(
                          text: AppLocalizations.authLegalPrivacyLink(),
                          recognizer: _privacyRecognizer,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: primaryColor,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                            decorationColor: primaryColor,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showConsentError) ...[
          const SizedBox(height: AppSpacing.xxs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              AppLocalizations.authLegalRequiredError(),
              style: AppTextStyles.labelMedium.copyWith(
                color: errorColor,
                letterSpacing: 0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVerifyEmailCardContent({
    required bool isDark,
    required Color primaryColor,
    required Color textColor,
    required Color subColor,
    required Color borderColor,
  }) {
    final String masked = AuthScreen.maskEmailAddress(_verificationEmail);
    final String resendLabel = _verificationResendSeconds > 0
        ? AppLocalizations.authVerifyEmailResendCooldown(
            _verificationResendSeconds,
          )
        : AppLocalizations.authVerifyEmailResendCta();

    return Column(
      key: const ValueKey<String>('verify_email_card'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              size: 40,
              color: primaryColor,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          AppLocalizations.authVerifyEmailTitle(),
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineMedium.copyWith(
            color: textColor,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          AppLocalizations.authVerifyEmailBody(masked),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: subColor,
            height: 1.55,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: resendLabel,
          icon: Icons.refresh_rounded,
          isLoading: _isResendingVerification,
          borderRadius: AppSpacing.radiusLg,
          onPressed: (_isResendingVerification || _verificationResendSeconds > 0)
              ? null
              : _handleResendVerificationEmail,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: AppLocalizations.authVerifyEmailBackToSignInCta(),
          variant: AppButtonVariant.secondary,
          borderRadius: AppSpacing.radiusLg,
          onPressed: () => _switchAuthMode(true),
        ),
      ],
    );
  }
}

class _ModeSegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDark;
  final bool reduceMotion;
  final Color primaryColor;
  final Color textColor;
  final Color subColor;
  final VoidCallback onTap;

  const _ModeSegmentTab({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.reduceMotion,
    required this.primaryColor,
    required this.textColor,
    required this.subColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color selectedBg =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: onTap,
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : AppSpacing.animNormal,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTapTarget,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? selectedBg : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              boxShadow: selected ? AppShadows.card(isDark) : null,
            ),
            child: Text(
              label,
              style: AppTextStyles.titleMedium.copyWith(
                color: selected ? primaryColor : subColor,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthStatusBanner extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color color;
  final Color containerColor;
  final Color textColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _AuthStatusBanner({
    required this.message,
    required this.icon,
    required this.color,
    required this.containerColor,
    required this.textColor,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                label: actionLabel!,
                variant: AppButtonVariant.text,
                expand: false,
                height: AppSpacing.minTapTarget,
                foregroundColor: color,
                onPressed: onAction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AuthLabeledField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final IconData prefixIcon;
  final bool isPassword;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final String? errorText;
  final Color textColor;
  final Color subColor;
  final Color fieldBg;
  final Color borderColor;
  final Color primaryColor;
  final Color errorColor;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback? onToggleVisibility;

  const _AuthLabeledField({
    required this.label,
    required this.hintText,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.prefixIcon,
    required this.keyboardType,
    required this.textInputAction,
    required this.textColor,
    required this.subColor,
    required this.fieldBg,
    required this.borderColor,
    required this.primaryColor,
    required this.errorColor,
    required this.onChanged,
    required this.onSubmitted,
    this.isPassword = false,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.errorText,
    this.onToggleVisibility,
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
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          textField: true,
          obscured: isPassword && obscureText,
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            obscureText: isPassword && obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autocorrect: autocorrect,
            enableSuggestions: enableSuggestions,
            autofillHints: autofillHints,
            inputFormatters: inputFormatters,
            maxLength: maxLength,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: AppTextStyles.bodyLarge.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: subColor.withValues(alpha: 0.72),
              ),
              counterText: '',
              errorText: errorText,
              errorMaxLines: 2,
              errorStyle: AppTextStyles.labelMedium.copyWith(
                color: errorColor,
                letterSpacing: 0,
                fontWeight: FontWeight.w700,
              ),
              filled: true,
              fillColor: fieldBg,
              prefixIcon: Icon(prefixIcon, color: subColor, size: 20),
              suffixIcon: isPassword
                  ? Semantics(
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
                          color: subColor,
                          size: 20,
                        ),
                        onPressed: enabled ? onToggleVisibility : null,
                      ),
                    )
                  : null,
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

class _ForgotPasswordBottomSheet extends StatefulWidget {
  final String initialEmail;
  final Future<bool> Function() hasNetworkConnection;
  final Future<void> Function(String email) onSendResetEmail;

  const _ForgotPasswordBottomSheet({
    required this.initialEmail,
    required this.hasNetworkConnection,
    required this.onSendResetEmail,
  });

  @override
  State<_ForgotPasswordBottomSheet> createState() =>
      _ForgotPasswordBottomSheetState();
}

class _ForgotPasswordBottomSheetState
    extends State<_ForgotPasswordBottomSheet> {
  late final TextEditingController _emailController;
  final FocusNode _emailFocus = FocusNode();

  bool _isSending = false;
  bool _hasSentOnce = false;
  bool _emailTouched = false;
  bool _submitAttempted = false;
  String? _forbiddenError;
  String? _bannerError;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  late final EmailInputFormatter _emailFormatter = EmailInputFormatter(
    onForbiddenInput: () {
      if (!mounted) return;
      final String msg = AppLocalizations.emailErrorNoSpacesOrEmoji();
      if (_forbiddenError != msg) {
        setState(() => _forbiddenError = msg);
      }
    },
    onValidInput: () {
      if (!mounted) return;
      if (_forbiddenError != null) {
        setState(() => _forbiddenError = null);
      }
    },
  );

  @override
  void initState() {
    super.initState();
    final String seed = widget.initialEmail;
    _emailController = TextEditingController(
      text: InputValidators.isAllowedPrintableAscii(seed) ? seed : '',
    );
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailFocus.dispose();
    _emailController.clear();
    _emailController.dispose();
    super.dispose();
  }

  String? get _visibleEmailError {
    if (_forbiddenError != null) {
      return AppLocalizations.emailErrorNoSpacesOrEmoji();
    }
    if (!_emailTouched && !_submitAttempted) return null;
    return InputValidators.validateEmail(_emailController.text);
  }

  bool get _isEmailValid =>
      _forbiddenError == null &&
      InputValidators.validateEmailError(_emailController.text) == null;

  void _startCooldown([int seconds = 60]) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds -= 1);
      }
    });
  }

  Future<void> _handleSend() async {
    if (_isSending || _cooldownSeconds > 0) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _submitAttempted = true;
      _bannerError = null;
    });

    if (!_isEmailValid) return;

    final bool online = await widget.hasNetworkConnection();
    if (!online) {
      if (!mounted) return;
      setState(() {
        _bannerError = AppLocalizations.authErrorOffline();
      });
      return;
    }

    setState(() => _isSending = true);
    try {
      await widget.onSendResetEmail(_emailController.text);
      if (!mounted) return;
      setState(() {
        _hasSentOnce = true;
      });
      _startCooldown(60);
    } on AuthException catch (e) {
      if (!mounted) return;
      final String msg = e.message.toLowerCase();
      if (e.statusCode == '429' ||
          msg.contains('rate limit') ||
          msg.contains('too many')) {
        _startCooldown(60);
        setState(() {
          _bannerError = AppLocalizations.authErrorRateLimited();
        });
      } else {
        // Keep response neutral even if Supabase rejects unregistered addresses
        setState(() {
          _hasSentOnce = true;
        });
        _startCooldown(60);
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _bannerError = AppLocalizations.authErrorNetworkTimeout();
      });
    } on SocketException {
      if (!mounted) return;
      setState(() {
        _bannerError = AppLocalizations.authErrorOffline();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _bannerError = AppLocalizations.authErrorGeneric();
      });
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = globalDarkMode.value;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color fieldBg =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color successColor =
        isDark ? AppColors.successDark : AppColors.successLight;
    final Color errorColor =
        isDark ? AppColors.errorDark : AppColors.errorLight;

    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxDialogWidth),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusXxl),
              ),
              border: Border.all(color: borderColor),
            ),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              MediaQuery.paddingOf(context).bottom + AppSpacing.xl,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: (_hasSentOnce ? successColor : primaryColor)
                            .withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _hasSentOnce
                            ? Icons.mark_email_read_outlined
                            : Icons.lock_reset_rounded,
                        size: 36,
                        color: _hasSentOnce ? successColor : primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Text(
                    _hasSentOnce
                        ? AppLocalizations.authForgotSentTitle()
                        : AppLocalizations.authForgotSheetTitle(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _hasSentOnce
                        ? AppLocalizations.authForgotSentNeutralBody()
                        : AppLocalizations.authForgotSheetSubtitle(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: subColor,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (_bannerError != null) ...[
                    _AuthStatusBanner(
                      message: _bannerError!,
                      icon: Icons.error_outline_rounded,
                      color: errorColor,
                      containerColor: isDark
                          ? AppColors.errorContainerDark
                          : AppColors.errorContainerLight,
                      textColor: textColor,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (!_hasSentOnce) ...[
                    _AuthLabeledField(
                      label: AppLocalizations.authEmailLabel(),
                      hintText: AppLocalizations.authEmailHint(),
                      controller: _emailController,
                      focusNode: _emailFocus,
                      enabled: !_isSending,
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      enableSuggestions: false,
                      autofillHints: const [AutofillHints.email],
                      inputFormatters: [_emailFormatter],
                      errorText: _visibleEmailError,
                      textColor: textColor,
                      subColor: subColor,
                      fieldBg: fieldBg,
                      borderColor: borderColor,
                      primaryColor: primaryColor,
                      errorColor: errorColor,
                      onChanged: (_) {
                        setState(() {
                          if (!_emailTouched) _emailTouched = true;
                          _bannerError = null;
                        });
                      },
                      onSubmitted: (_) {
                        if (_isEmailValid &&
                            !_isSending &&
                            _cooldownSeconds == 0) {
                          _handleSend();
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      label: _cooldownSeconds > 0
                          ? AppLocalizations.authVerifyEmailResendCooldown(
                              _cooldownSeconds,
                            )
                          : AppLocalizations.authForgotSendLinkCta(),
                      isLoading: _isSending,
                      borderRadius: AppSpacing.radiusLg,
                      onPressed:
                          (_isEmailValid &&
                              !_isSending &&
                              _cooldownSeconds == 0)
                          ? _handleSend
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: AppLocalizations.authAccountExistsCancelCta(),
                      variant: AppButtonVariant.text,
                      foregroundColor: subColor,
                      height: AppSpacing.minTapTarget,
                      onPressed: _isSending
                          ? null
                          : () => Navigator.pop(context),
                    ),
                  ] else ...[
                    AppButton(
                      label: _cooldownSeconds > 0
                          ? AppLocalizations.authVerifyEmailResendCooldown(
                              _cooldownSeconds,
                            )
                          : AppLocalizations.authForgotResendCta(),
                      icon: Icons.refresh_rounded,
                      isLoading: _isSending,
                      borderRadius: AppSpacing.radiusLg,
                      onPressed: (_isSending || _cooldownSeconds > 0)
                          ? null
                          : _handleSend,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: AppLocalizations.authForgotDoneCta(),
                      variant: AppButtonVariant.secondary,
                      borderRadius: AppSpacing.radiusLg,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _LoginEmailStatus {
  notFound,
  password,
  googleOnly,
  unknown;

  static _LoginEmailStatus fromRpcValue(dynamic raw) {
    final String normalized = (raw ?? '').toString().trim().toLowerCase();
    switch (normalized) {
      case 'not_found':
        return _LoginEmailStatus.notFound;
      case 'password':
        return _LoginEmailStatus.password;
      case 'google_only':
        return _LoginEmailStatus.googleOnly;
      default:
        return _LoginEmailStatus.unknown;
    }
  }
}

