/// Rules for the optional profile name (ARCHITECTURE.md section 11).
abstract final class ProfileValidator {
  /// The most a user can type.
  static const int maxNameLength = 15;

  /// The most a backup file can hold. The app once allowed this many, so
  /// names saved then must still load and restore.
  static const int maxStoredNameLength = 30;

  /// The name to save: trimmed, or null when there is nothing in it.
  static String? clean(String? name) {
    final trimmed = name?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Whether a typed [name] is too long. Spaces around it do not count. An
  /// older, longer [savedName] is fine until the user changes it.
  static bool isTooLong(String name, {String? savedName}) {
    final cleaned = clean(name);
    return cleaned != null &&
        cleaned != savedName &&
        cleaned.length > maxNameLength;
  }
}
