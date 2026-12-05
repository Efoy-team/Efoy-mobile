/// Pure form validation functions mirroring backend rules.
abstract final class Validators {
  static const int maxEmailLength = 320;
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int maxFullNameLength = 120;

  static final RegExp _emailRegex = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$",
  );
  static final RegExp _hasLetterRegex = RegExp(r'[A-Za-z]');
  static final RegExp _hasNumberRegex = RegExp(r'[0-9]');

  /// Validates an email address: required, trimmed, valid format, max 320 chars.
  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (trimmed.length > maxEmailLength) {
      return 'Email address must be 320 characters or fewer.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Validates a registration password: required, 8-128 chars, >=1 letter and >=1 number.
  static String? validateRegisterPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter a password.';
    }
    if (password.length > maxPasswordLength) {
      return 'Password must be 128 characters or fewer.';
    }
    if (password.length < minPasswordLength ||
        !_hasLetterRegex.hasMatch(password) ||
        !_hasNumberRegex.hasMatch(password)) {
      return 'Password must be at least 8 characters and include a letter and a number.';
    }
    return null;
  }

  /// Validates a login password: required (non-empty) and max 128 chars.
  /// Strength rules are intentionally omitted so existing accounts can log in.
  static String? validateLoginPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    if (password.length > maxPasswordLength) {
      return 'Password must be 128 characters or fewer.';
    }
    return null;
  }

  /// Validates a full name: required, trimmed, non-empty, max 120 chars.
  static String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length > maxFullNameLength) {
      return 'Full name must be 120 characters or fewer.';
    }
    return null;
  }
}
