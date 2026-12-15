import '../../domain/repositories/allocation_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/templates/starter_template.dart';
import '../../domain/templates/template_applier.dart';
import '../database/app_database.dart';

/// Builds a starter template through the normal repositories, so the same
/// validation and timestamps apply. Everything runs in one database
/// transaction; the repositories' own transactions nest inside it, so any
/// failure rolls back every category and allocation.
class LocalTemplateApplier implements TemplateApplier {
  LocalTemplateApplier(
    this._db, {
    required this._categories,
    required this._allocations,
  });

  final AppDatabase _db;
  final CategoryRepository _categories;
  final AllocationRepository _allocations;

  @override
  Future<void> apply(StarterTemplate template, String firstPeriodKey) =>
      _db.transaction(() async {
        for (final item in template.categories) {
          final category = await _categories.add(
            name: item.name,
            kind: item.kind,
            iconKey: item.iconKey,
            colorKey: item.colorKey,
            unitRate: item.unitRate,
            unitLabel: item.unitLabel,
          );
          await _allocations.set(
            periodKey: firstPeriodKey,
            categoryId: category.id,
            mode: item.allocationMode,
            value: item.allocationValue,
            // The first period's price, for rate × quantity categories.
            unitRate: item.unitRate,
          );
        }
      });
}
