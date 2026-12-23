import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/currencies.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/models/category_order.dart';

/// Active and archived categories, each in sort order, for Settings.
class CategoryLists {
  const CategoryLists({required this.active, required this.archived});

  final List<Category> active;
  final List<Category> archived;
}

List<Category> _sorted(Iterable<Category> categories) =>
    [...categories]..sort(compareCategories);

final categoryListsProvider = StreamProvider.autoDispose<CategoryLists>(
  (ref) => ref
      .watch(categoryRepositoryProvider)
      .watchAll()
      .map(
        (all) => CategoryLists(
          active: _sorted(all.where((c) => !c.archived)),
          archived: _sorted(all.where((c) => c.archived)),
        ),
      ),
);

/// How many categories are active, for the Settings row. Not auto-disposed,
/// so coming back to the tab shows the last count at once while the stream
/// checks for a newer one.
final activeCategoryCountProvider = StreamProvider<int>((ref) {
  ref.watch(dataEpochProvider);
  return ref
      .watch(categoryRepositoryProvider)
      .watchActive()
      .map((active) => active.length);
});

/// How many income sources are active. Kept like
/// [activeCategoryCountProvider].
final activeIncomeSourceCountProvider = StreamProvider<int>((ref) {
  ref.watch(dataEpochProvider);
  return ref
      .watch(incomeSourceRepositoryProvider)
      .watchActive()
      .map((active) => active.length);
});

/// The kind as the user sees it.
String categoryKindLabel(CategoryKind kind) => switch (kind) {
  CategoryKind.spending => 'Spending',
  CategoryKind.savings => 'Savings',
  CategoryKind.rateQuantity => 'Per-unit cost',
};

/// The currency saved in settings, for showing a money field's symbol.
final settingsCurrencyProvider = Provider.autoDispose<Currency?>((ref) {
  final code = ref.watch(settingsStreamProvider).value?.currencyCode;
  return code == null ? null : Currencies.byCode(code);
});
