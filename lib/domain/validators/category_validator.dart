import '../../core/money/money.dart';
import '../models/category.dart';
import '../models/category_style_keys.dart';

enum CategoryValidationError {
  nameEmpty,
  nameTooLong,
  unknownIcon,
  unknownColor,
  rateMissing,
  rateNegative,
  unitLabelEmpty,
  unitLabelTooLong,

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
  static const int maxUnitLabelLength = 20;

  /// The first broken rule, in field order, or null when it can be saved.
  /// [unitRate] and [unitLabel] are only checked for rate × quantity.
  static CategoryValidationError? check({
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required String colorKey,
    Money? unitRate,
    String? unitLabel,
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
    if (kind != CategoryKind.rateQuantity) {
      return null;
    }
    if (unitRate == null) {
      return CategoryValidationError.rateMissing;
    }
    if (unitRate.isNegative) {
      return CategoryValidationError.rateNegative;
    }
    final label = unitLabel?.trim() ?? '';
    if (label.isEmpty) {
      return CategoryValidationError.unitLabelEmpty;
    }
    if (label.length > maxUnitLabelLength) {
      return CategoryValidationError.unitLabelTooLong;
    }
    return null;
  }
}
