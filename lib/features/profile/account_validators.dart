import '../../core/utils/input_validators.dart';

export '../../core/utils/input_validators.dart'
    show
        EmailValidationError,
        InputValidators,
        PasswordRulesResult,
        PasswordStrength,
        PasswordValidationError;

/// Pure, locale-independent validation rules for account management screens.
///
/// UI screens map returned error enums to localized strings via
/// `AppLocalizations` so validation logic stays cleanly testable.
enum DisplayNameError {
  empty,
  tooShort,
  tooLong,
  invalidCharacters,
  noAlphanumeric,
}

enum BioError {
  tooLong,
}

class AccountValidators {
  AccountValidators._();

  static const int minDisplayNameLength = 2;
  static const int maxDisplayNameLength = 30;
  static const int maxBioLength = 80;

  /// Letters (Latin, Japanese, etc.), digits, spaces, dot, hyphen, underscore.
  static final RegExp _allowedDisplayNamePattern = RegExp(
    r'^[\p{L}\p{N} ._-]+$',
    unicode: true,
  );

  /// Must contain at least one letter or digit (prevents names like "---").
  static final RegExp _hasLetterOrDigitPattern = RegExp(
    r'[\p{L}\p{N}]',
    unicode: true,
  );

  /// Normalizes a display name by trimming surrounding whitespace and
  /// collapsing repeated internal spaces.
  static String normalizeDisplayName(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Validates a user's display name in real time.
  /// Returns `null` when valid, or a [DisplayNameError] explaining why.
  static DisplayNameError? validateDisplayName(String? value) {
    final String normalized = normalizeDisplayName(value ?? '');
    if (normalized.isEmpty) {
      return DisplayNameError.empty;
    }
    if (normalized.length < minDisplayNameLength) {
      return DisplayNameError.tooShort;
    }
    if (normalized.length > maxDisplayNameLength) {
      return DisplayNameError.tooLong;
    }
    if (!_allowedDisplayNamePattern.hasMatch(normalized)) {
      return DisplayNameError.invalidCharacters;
    }
    if (!_hasLetterOrDigitPattern.hasMatch(normalized)) {
      return DisplayNameError.noAlphanumeric;
    }
    return null;
  }

  /// Validates an optional profile bio.
  static BioError? validateBio(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.length > maxBioLength) {
      return BioError.tooLong;
    }
    return null;
  }

  /// Extracts 1–2 uppercase initials from [displayName] for fallback avatars.
  static String extractInitials(String displayName) {
    final String normalized = normalizeDisplayName(displayName);
    if (normalized.isEmpty) return 'M';

    final List<String> words = normalized
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.isEmpty) return 'M';

    if (words.length == 1) {
      final String first = words.first;
      return first.substring(0, 1).toUpperCase();
    }

    final String firstInitial = words[0].substring(0, 1).toUpperCase();
    final String secondInitial = words[1].substring(0, 1).toUpperCase();
    return '$firstInitial$secondInitial';
  }

  // --- PASSWORD VALIDATION & STRENGTH (DELEGATED TO SHARED InputValidators) ---

  static const int minPasswordLength = InputValidators.minPasswordLength;

  /// Evaluates all password policy rules in real time (including no spaces/emoji).
  static PasswordRulesResult evaluatePasswordRules({
    required String newPassword,
    required String currentPassword,
  }) =>
      InputValidators.evaluatePasswordRules(
        newPassword: newPassword,
        currentPassword: currentPassword,
      );

  /// Computes a 3-level password strength indicator (never Medium/Strong if
  /// forbidden characters like spaces or emoji are present).
  static PasswordStrength evaluatePasswordStrength(String password) =>
      InputValidators.evaluatePasswordStrength(password);

  /// Returns `true` only when all Change Password fields satisfy every rule.
  static bool canSubmitPasswordChange({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    if (currentPassword.isEmpty || confirmPassword.isEmpty) {
      return false;
    }
    final rules = evaluatePasswordRules(
      newPassword: newPassword,
      currentPassword: currentPassword,
    );
    return rules.isValid && confirmPassword == newPassword;
  }

  /// Determines whether the signed-in account can change a local password.
  static PasswordChangeAvailability resolvePasswordAvailability({
    required bool isDevSession,
    required bool hasUser,
    String? appMetadataProvider,
    List<String>? appMetadataProviders,
    List<String>? identityProviders,
  }) {
    if (isDevSession) return PasswordChangeAvailability.devSession;
    if (!hasUser) return PasswordChangeAvailability.signedOut;

    final Set<String> providers = <String>{};
    if (identityProviders != null) {
      for (final p in identityProviders) {
        if (p.trim().isNotEmpty) providers.add(p.trim().toLowerCase());
      }
    }
    if (appMetadataProviders != null) {
      for (final p in appMetadataProviders) {
        if (p.trim().isNotEmpty) providers.add(p.trim().toLowerCase());
      }
    }
    if (appMetadataProvider != null && appMetadataProvider.trim().isNotEmpty) {
      providers.add(appMetadataProvider.trim().toLowerCase());
    }

    if (providers.isEmpty || providers.contains('email')) {
      return PasswordChangeAvailability.available;
    }
    if (providers.contains('google')) {
      return PasswordChangeAvailability.externalProviderGoogle;
    }
    return PasswordChangeAvailability.externalProviderOther;
  }

  /// Exact lowercase keyword required to confirm permanent account deletion.
  static const String deleteConfirmationKeyword = 'delete';

  /// Returns `true` when [confirmationInput] contains at least one uppercase
  /// letter (`A-Z`), allowing the UI to display a gentle lowercase hint
  /// ("Ketik dengan huruf kecil: delete" / "Type in lowercase: delete").
  static bool hasUppercaseInDeleteConfirmation(String confirmationInput) {
    final String trimmed = confirmationInput.trim();
    if (trimmed.isEmpty) return false;
    return RegExp(r'[A-Z]').hasMatch(trimmed);
  }

  /// Returns `true` only when the user typed the exact lowercase confirmation
  /// keyword (`"delete"`, case-sensitive, leading/trailing spaces ignored) and
  /// provided a non-empty password if required.
  ///
  /// Note: [passwordInput] is checked with `isEmpty` (NOT trimmed) so legacy
  /// accounts whose existing password contains leading/trailing spaces can
  /// still re-authenticate.
  static bool canConfirmAccountDeletion({
    required String confirmationInput,
    String expectedKeyword = deleteConfirmationKeyword,
    required bool requiresPassword,
    required String passwordInput,
  }) {
    final bool keywordMatches = confirmationInput.trim() == expectedKeyword;
    if (!keywordMatches) return false;
    if (requiresPassword && passwordInput.isEmpty) return false;
    return true;
  }
}

enum PasswordChangeAvailability {
  available,
  externalProviderGoogle,
  externalProviderOther,
  devSession,
  signedOut,
}
