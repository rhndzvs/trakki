import '../../core/money/money.dart';
import '../models/category.dart';

abstract interface class CategoryRepository {
  /// Categories that are not archived, in sort order.
  Stream<List<Category>> watchActive();

  /// All categories including archived ones, in sort order.
  Stream<List<Category>> watchAll();

  Future<Category?> getById(String id);

  /// Adds a category at the end of the sort order.
  Future<Category> add({
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required String colorKey,
    Money? unitRate,
    String? unitLabel,
  });

  Future<void> rename(String id, String name);

  Future<void> recolor(String id, String colorKey);

  Future<void> changeIcon(String id, String iconKey);

  /// Sets the sort order to match [idsInOrder].
  Future<void> reorder(List<String> idsInOrder);

  /// Hides the category from active lists. Its history stays.
  Future<void> archive(String id);

  Future<void> unarchive(String id);

  /// Soft delete.
  Future<void> delete(String id);
}
