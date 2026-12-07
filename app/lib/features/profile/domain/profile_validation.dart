/// Why a profile field value is not acceptable.
enum ProfileFieldError { required, tooLong, invalidPhone, invalidEmail }

/// Validation rules for profile fields.
///
/// These mirror the check constraints on `public.profiles`, so the app can
/// show friendly errors before the database would reject the value.
abstract final class ProfileValidation {
  static const int maxNameLength = 100;
  static const int maxTitleLength = 100;
  static const int maxBioLength = 500;
  static const int maxLocationLength = 100;
  static const int maxEmailLength = 254;

  // Same patterns as the database check constraints.
  static final RegExp _phonePattern = RegExp(r'^\+[1-9][0-9]{6,14}$');
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Removes the spaces, dashes and brackets people type for readability,
  /// so "+260 97-123 4567" is stored as "+260971234567".
  static String normalisePhone(String input) =>
      input.replaceAll(RegExp(r'[\s\-()]'), '');

  static ProfileFieldError? fullName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return ProfileFieldError.required;
    return _length(trimmed, maxNameLength);
  }

  /// For optional free-text fields such as title, bio and location.
  static ProfileFieldError? optionalText(String value, int maxLength) =>
      _length(value.trim(), maxLength);

  /// Optional: an empty value is valid.
  static ProfileFieldError? phone(String value) {
    final normalised = normalisePhone(value);
    if (normalised.isEmpty) return null;
    return _phonePattern.hasMatch(normalised)
        ? null
        : ProfileFieldError.invalidPhone;
  }

  /// Optional: an empty value is valid.
  static ProfileFieldError? email(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (_length(trimmed, maxEmailLength) != null) {
      return ProfileFieldError.tooLong;
    }
    return _emailPattern.hasMatch(trimmed)
        ? null
        : ProfileFieldError.invalidEmail;
  }

  // Counts Unicode code points, like Postgres char_length().
  static ProfileFieldError? _length(String value, int maxLength) =>
      value.runes.length > maxLength ? ProfileFieldError.tooLong : null;
}
