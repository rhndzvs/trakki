import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/currencies.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/category.dart';

/// Active and archived categories, each in sort order, for Settings.
class CategoryLists {
  const CategoryLists({required this.active, required this.archived});

  final List<Category> active;
  final List<Category> archived;
}

List<Category> _sorted(Iterable<Category> categories) =>
    [...categories]..sort((a, b) {
      final byOrder = a.sortOrder.compareTo(b.sortOrder);
      return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
    });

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
