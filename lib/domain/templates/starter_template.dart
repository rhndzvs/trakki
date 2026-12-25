import '../../core/money/money.dart';
import '../models/allocation.dart';
import '../models/category.dart';

/// One category a template creates, with its first-period allocation.
class TemplateCategory {
  const TemplateCategory({
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorKey,
    required this.allocationMode,
    required this.allocationValue,
    this.unitRate,
    this.unitLabel,
  });

  final String name;
  final CategoryKind kind;
  final String iconKey;
  final String colorKey;

  /// Only for [CategoryKind.rateQuantity].
  final Money? unitRate;
  final String? unitLabel;

  final AllocationMode allocationMode;

  /// Basis points for percent, centavos for fixed.
  final int allocationValue;
}

/// A starter set of categories and allocations chosen at onboarding.
class StarterTemplate {
  const StarterTemplate({
    required this.id,
    required this.name,
    required this.categories,
  });

  /// Stable id, for example `with_family`. Not a database id.
  final String id;
  final String name;

  /// In display order.
  final List<TemplateCategory> categories;
}
