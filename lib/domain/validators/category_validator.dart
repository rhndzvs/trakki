import '../models/category_style_keys.dart';

enum CategoryValidationError {
  nameEmpty,
  nameTooLong,
  unknownIcon,
  unknownColor,

  /// A category's kind is fixed once it exists.
  kindChanged,

  /// A reorder must list exactly the active categories.
  orderMismatch,
}

class CategoryValidationException implements Exception {
  const CategoryValidationException(this.error);

  final CategoryValidationError error;

  @override
  String toString() => 'CategoryValidationException(${error.name})';
}

/// Rules for adding and editing a category (ARCHITECTURE.md section 11).
abstract final class CategoryValidator {
  static const int maxNameLength = 30;

  /// The first broken rule, in field order, or null when it can be saved.
  static CategoryValidationError? check({
    required String name,
    required String iconKey,
    required String colorKey,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return CategoryValidationError.nameEmpty;
    }
    if (trimmed.length > maxNameLength) {
      return CategoryValidationError.nameTooLong;
    }
    if (!CategoryIconKeys.all.contains(iconKey)) {
      return CategoryValidationError.unknownIcon;
    }
    if (!CategoryColorKeys.all.contains(colorKey)) {
      return CategoryValidationError.unknownColor;
    }
    return null;
  }
}
