import '../localization/app_localizations.dart';

/// Pure, locale-independent allow-list validators for passwords and emails.
///
/// Uses an explicit printable-ASCII allow-list (`U+0021`..`U+007E`) rather than
/// block-listing emoji ranges, guaranteeing rejection of:
/// - All ASCII & Unicode whitespace (space `U+0020`, tab, newline, NBSP `U+00A0`,
///   zero-width space `U+200B`, ZWJ/ZWNJ `U+200C`/`U+200D`, ideographic space `U+3000`, BOM `U+FEFF`)
/// - Control characters (`U+0000`..`U+001F`, `U+007F`..`U+009F`)
/// - All simple and composite emoji (variation selectors `U+FE0F`, ZWJ sequences,
///   skin-tone modifiers, regional indicator flags)
/// - Non-ASCII characters (e.g. accented letters `é`, CJK/Japanese `日本語`)
enum PasswordValidationError {
  empty,
  forbiddenCharacters,
  tooShort,
  missingLetter,
  missingNumber,
  sameAsCurrent,
}

enum EmailValidationError {
  empty,
  forbiddenCharacters,
  tooLong,
  invalidFormat,
}

enum PasswordStrength {
  weak,
  medium,
  strong,
}

class PasswordRulesResult {
  final bool hasMinLength;
  final bool hasLetter;
  final bool hasNumber;
  final bool hasNoSpacesOrEmoji;
  final bool isDifferentFromCurrent;

  const PasswordRulesResult({
    required this.hasMinLength,
    required this.hasLetter,
    required this.hasNumber,
    required this.hasNoSpacesOrEmoji,
    required this.isDifferentFromCurrent,
  });

  bool get isValid =>
      hasMinLength &&
      hasLetter &&
      hasNumber &&
      hasNoSpacesOrEmoji &&
      isDifferentFromCurrent;
}

class InputValidators {
  InputValidators._();

  static const int minPasswordLength = 8;
  static const int maxEmailLength = 254;
  static const int maxEmailLocalPartLength = 64;

  /// Lower bound of allowed printable non-space ASCII (`!`, `U+0021`).
  static const int minPrintableAscii = 0x21;

  /// Upper bound of allowed printable non-space ASCII (`~`, `U+007E`).
  static const int maxPrintableAscii = 0x7E;

  static final RegExp _hasAsciiLetterPattern = RegExp(r'[A-Za-z]');
  static final RegExp _hasAsciiUppercasePattern = RegExp(r'[A-Z]');
  static final RegExp _hasAsciiLowercasePattern = RegExp(r'[a-z]');
  static final RegExp _hasAsciiDigitPattern = RegExp(r'[0-9]');
  static final RegExp _hasAsciiSymbolPattern = RegExp(r'[^A-Za-z0-9]');

  /// Allowed characters in an email local-part label (RFC 5322 unquoted subset).
  static final RegExp _emailLocalAtomPattern = RegExp(
    r"^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+$",
  );

  /// Allowed characters in a domain label (letters, digits, internal hyphens).
  static final RegExp _emailDomainLabelPattern = RegExp(
    r'^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$',
  );

  /// Top-level domain must contain at least 2 characters and at least one letter.
  static final RegExp _emailTldHasLetterPattern = RegExp(r'[A-Za-z]');

  /// Returns `true` if every code unit in [value] is printable non-space ASCII
  /// (`U+0021` through `U+007E`, inclusive).
  ///
  /// Returns `true` for an empty string (emptiness is checked separately).
  static bool isAllowedPrintableAscii(String value) {
    for (int i = 0; i < value.length; i++) {
      final int unit = value.codeUnitAt(i);
      if (unit < minPrintableAscii || unit > maxPrintableAscii) {
        return false;
      }
    }
    return true;
  }

  /// Returns `true` if [value] contains any character outside `U+0021..U+007E`
  /// (such as spaces, tabs, newlines, NBSP, zero-width spaces, emoji, or non-ASCII).
  static bool containsForbiddenCharacters(String value) =>
      !isAllowedPrintableAscii(value);

  /// Evaluates all password policy rules for a new/updated password in real time.
  ///
  /// When [currentPassword] is `null` (e.g. during registration),
  /// [PasswordRulesResult.isDifferentFromCurrent] is `true` whenever
  /// [newPassword] is non-empty.
  static PasswordRulesResult evaluatePasswordRules({
    required String newPassword,
    String? currentPassword,
  }) {
    final bool hasNoSpacesOrEmoji =
        newPassword.isNotEmpty && isAllowedPrintableAscii(newPassword);
    final bool hasMinLength = newPassword.length >= minPasswordLength;
    final bool hasLetter = _hasAsciiLetterPattern.hasMatch(newPassword);
    final bool hasNumber = _hasAsciiDigitPattern.hasMatch(newPassword);
    final bool isDifferentFromCurrent = currentPassword == null
        ? newPassword.isNotEmpty
        : (newPassword.isNotEmpty && newPassword != currentPassword);

    return PasswordRulesResult(
      hasMinLength: hasMinLength,
      hasLetter: hasLetter,
      hasNumber: hasNumber,
      hasNoSpacesOrEmoji: hasNoSpacesOrEmoji,
      isDifferentFromCurrent: isDifferentFromCurrent,
    );
  }

  /// Computes a 3-level password strength indicator.
  ///
  /// Never returns [PasswordStrength.medium] or [PasswordStrength.strong] if
  /// [password] contains any forbidden character (spaces, emoji, non-ASCII).
  static PasswordStrength evaluatePasswordStrength(String password) {
    if (password.isEmpty || !isAllowedPrintableAscii(password)) {
      return PasswordStrength.weak;
    }

    final bool meetsBasics = password.length >= minPasswordLength &&
        _hasAsciiLetterPattern.hasMatch(password) &&
        _hasAsciiDigitPattern.hasMatch(password);
    if (!meetsBasics) {
      return PasswordStrength.weak;
    }

    final bool hasMixedCase = _hasAsciiUppercasePattern.hasMatch(password) &&
        _hasAsciiLowercasePattern.hasMatch(password);
    final bool hasSymbol = _hasAsciiSymbolPattern.hasMatch(password);

    if (password.length >= 12 ||
        (password.length >= 10 && hasMixedCase) ||
        (hasMixedCase && hasSymbol)) {
      return PasswordStrength.strong;
    }

    return PasswordStrength.medium;
  }

  /// Validates a new or updated password against the allow-list and policy rules.
  ///
  /// Returns `null` when valid, or a [PasswordValidationError] describing the
  /// highest-priority violation.
  static PasswordValidationError? validatePasswordError(
    String? value, {
    String? currentPassword,
  }) {
    final String raw = value ?? '';
    if (raw.isEmpty) {
      return PasswordValidationError.empty;
    }
    if (!isAllowedPrintableAscii(raw)) {
      return PasswordValidationError.forbiddenCharacters;
    }
    if (raw.length < minPasswordLength) {
      return PasswordValidationError.tooShort;
    }
    if (!_hasAsciiLetterPattern.hasMatch(raw)) {
      return PasswordValidationError.missingLetter;
    }
    if (!_hasAsciiDigitPattern.hasMatch(raw)) {
      return PasswordValidationError.missingNumber;
    }
    if (currentPassword != null && raw == currentPassword) {
      return PasswordValidationError.sameAsCurrent;
    }
    return null;
  }

  /// Form-field validator for new/registration passwords returning a localized
  /// message (ID/EN) or `null` when valid.
  static String? validatePassword(
    String? value, {
    String? currentPassword,
    String? langCode,
  }) {
    final PasswordValidationError? error = validatePasswordError(
      value,
      currentPassword: currentPassword,
    );
    return switch (error) {
      null => null,
      PasswordValidationError.empty =>
        AppLocalizations.passwordErrorEmpty(langCode),
      PasswordValidationError.forbiddenCharacters =>
        AppLocalizations.passwordErrorNoSpacesOrEmoji(langCode),
      PasswordValidationError.tooShort =>
        AppLocalizations.passwordErrorMinLength(langCode),
      PasswordValidationError.missingLetter =>
        AppLocalizations.passwordErrorNeedsLetter(langCode),
      PasswordValidationError.missingNumber =>
        AppLocalizations.passwordErrorNeedsNumber(langCode),
      PasswordValidationError.sameAsCurrent =>
        AppLocalizations.changePassSamePasswordError(langCode),
    };
  }

  /// Validates an email address against the printable-ASCII allow-list and
  /// structural rules:
  /// - Non-empty, max 254 chars, every character within `U+0021..U+007E`
  /// - Exactly one `@` separating a 1..64 char local part and a domain part
  /// - No leading, trailing, or consecutive dots (`..`) in local or domain part
  /// - Domain contains at least one dot, valid labels, and a TLD >= 2 chars
  static EmailValidationError? validateEmailError(String? value) {
    final String raw = value ?? '';
    if (raw.isEmpty) {
      return EmailValidationError.empty;
    }
    if (!isAllowedPrintableAscii(raw)) {
      return EmailValidationError.forbiddenCharacters;
    }
    if (raw.length > maxEmailLength) {
      return EmailValidationError.tooLong;
    }

    final int atIndex = raw.indexOf('@');
    if (atIndex <= 0 ||
        atIndex != raw.lastIndexOf('@') ||
        atIndex == raw.length - 1) {
      return EmailValidationError.invalidFormat;
    }

    final String local = raw.substring(0, atIndex);
    final String domain = raw.substring(atIndex + 1);

    if (local.length > maxEmailLocalPartLength ||
        local.startsWith('.') ||
        local.endsWith('.') ||
        local.contains('..')) {
      return EmailValidationError.invalidFormat;
    }

    for (final String atom in local.split('.')) {
      if (atom.isEmpty || !_emailLocalAtomPattern.hasMatch(atom)) {
        return EmailValidationError.invalidFormat;
      }
    }

    if (!domain.contains('.') ||
        domain.startsWith('.') ||
        domain.endsWith('.') ||
        domain.contains('..')) {
      return EmailValidationError.invalidFormat;
    }

    final List<String> domainLabels = domain.split('.');
    if (domainLabels.length < 2) {
      return EmailValidationError.invalidFormat;
    }

    for (final String label in domainLabels) {
      if (label.isEmpty || !_emailDomainLabelPattern.hasMatch(label)) {
        return EmailValidationError.invalidFormat;
      }
    }

    final String tld = domainLabels.last;
    if (tld.length < 2 || !_emailTldHasLetterPattern.hasMatch(tld)) {
      return EmailValidationError.invalidFormat;
    }

    return null;
  }

  /// Form-field validator for email inputs returning a localized message
  /// (ID/EN) or `null` when valid.
  static String? validateEmail(String? value, [String? langCode]) {
    final EmailValidationError? error = validateEmailError(value);
    return switch (error) {
      null => null,
      EmailValidationError.empty => AppLocalizations.emailErrorEmpty(langCode),
      EmailValidationError.forbiddenCharacters =>
        AppLocalizations.emailErrorNoSpacesOrEmoji(langCode),
      EmailValidationError.tooLong =>
        AppLocalizations.emailErrorTooLong(langCode),
      EmailValidationError.invalidFormat =>
        AppLocalizations.emailErrorInvalidFormat(langCode),
    };
  }
}
