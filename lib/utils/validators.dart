/// Field validators shared by auth and contact forms. Return null when valid.
abstract final class Validators {
  static String? fullName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter your full name';
    if (!RegExp(
      r"^[\p{L}\p{M} .'\u2019-]+$",
      unicode: true,
    ).hasMatch(v.trim())) {
      return 'Use letters, spaces, hyphens, periods, or apostrophes only';
    }
    return null;
  }

  /// Digits after +256: 9-10 digits starting 7.
  static String? ugPhone(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Enter your phone number';
    if (digits.length < 9 || !RegExp(r'^7\d{8,9}$').hasMatch(digits)) {
      return 'Enter a valid Ugandan phone number';
    }
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Enter your password';
    if (v.length < 8) return 'At least 8 characters';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Confirm your password';
    if (v != original) return "Passwords don't match";
    return null;
  }

  static bool isEmail(String v) =>
      RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v.trim());
}
