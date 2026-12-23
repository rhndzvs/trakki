/// Rules for the optional profile name (ARCHITECTURE.md section 11).
abstract final class ProfileValidator {
  static const int maxNameLength = 30;

  /// The name to save: trimmed, or null when there is nothing in it.
  static String? clean(String? name) {
    final trimmed = name?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Spaces around the name do not count.
  static bool isTooLong(String name) => name.trim().length > maxNameLength;
}
