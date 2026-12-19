import 'category.dart';

/// The one order for categories everywhere: `sortOrder`, then name, then id.
///
/// The id makes it a total order, so two categories never tie. A list then
/// never depends on the order rows were read or inserted in, and a restored
/// backup (which keeps every id) shows the same order as the original.
int compareCategories(Category a, Category b) {
  final bySort = a.sortOrder.compareTo(b.sortOrder);
  if (bySort != 0) {
    return bySort;
  }
  final byName = a.name.compareTo(b.name);
  return byName != 0 ? byName : a.id.compareTo(b.id);
}
