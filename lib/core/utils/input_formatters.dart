import 'package:flutter/services.dart';
import 'input_validators.dart';

/// Rejects any password edit (typing or pasting) that introduces characters
/// outside the printable non-space ASCII allow-list (`U+0021`..`U+007E`).
///
/// Never silently strips characters from a password — if the resulting string
/// contains any space, control character, emoji, or non-ASCII character, the
/// entire edit is rejected (`oldValue` is returned) and [onForbiddenInput] is
/// invoked so the UI can show an inline localized explanation.
class PasswordInputFormatter extends TextInputFormatter {
  final VoidCallback? onForbiddenInput;
  final VoidCallback? onValidInput;

  const PasswordInputFormatter({
    this.onForbiddenInput,
    this.onValidInput,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String nextText = newValue.text;
    if (nextText.isEmpty || InputValidators.isAllowedPrintableAscii(nextText)) {
      onValidInput?.call();
      return newValue;
    }

    onForbiddenInput?.call();
    return oldValue;
  }
}

/// Enforces the printable non-space ASCII allow-list (`U+0021`..`U+007E`) on
/// email inputs while automatically trimming leading/trailing whitespace on
/// multi-character paste operations.
///
/// - When the user **pastes** an email with surrounding spaces/tabs/newlines
///   (e.g. `"  rina@miraiku.app \n"`), surrounding whitespace is trimmed
///   automatically.
/// - If the email still contains internal spaces, emoji, or any character
///   outside `U+0021..U+007E` (or the user types a space/emoji directly), the
///   edit is rejected (`oldValue` is returned) and [onForbiddenInput] is called.
class EmailInputFormatter extends TextInputFormatter {
  final VoidCallback? onForbiddenInput;
  final VoidCallback? onValidInput;

  const EmailInputFormatter({
    this.onForbiddenInput,
    this.onValidInput,
  });

  static final RegExp _edgeWhitespacePattern = RegExp(
    r'^[\s\u00A0\u200B-\u200D\uFEFF\u3000]+|[\s\u00A0\u200B-\u200D\uFEFF\u3000]+$',
  );

  static String _trimUnicodeWhitespace(String input) =>
      input.replaceAll(_edgeWhitespacePattern, '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String nextText = newValue.text;
    if (nextText.isEmpty) {
      onValidInput?.call();
      return newValue;
    }

    if (InputValidators.isAllowedPrintableAscii(nextText)) {
      onValidInput?.call();
      return newValue;
    }

    // Detect a paste / multi-character insertion that contains surrounding whitespace.
    // Single-character space typing (e.g. pressing Spacebar at the end) has
    // `netInsertedChars == 1` and a trimmed result identical to `oldValue.text`,
    // so it must be rejected as forbidden input rather than silently ignored.
    final int netInsertedChars = nextText.length - oldValue.text.length;
    final bool isMultiCharPaste = netInsertedChars > 1 ||
        (oldValue.selection.isValid &&
            !oldValue.selection.isCollapsed &&
            nextText != oldValue.text);

    if (isMultiCharPaste) {
      final String trimmed = _trimUnicodeWhitespace(nextText);
      if (trimmed.isNotEmpty &&
          trimmed != nextText &&
          trimmed != oldValue.text &&
          InputValidators.isAllowedPrintableAscii(trimmed)) {
        onValidInput?.call();
        return TextEditingValue(
          text: trimmed,
          selection: TextSelection.collapsed(offset: trimmed.length),
        );
      }
    }

    onForbiddenInput?.call();
    return oldValue;
  }
}
