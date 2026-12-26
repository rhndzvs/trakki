import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

enum CategoryKind {
  /// Money going out. Warn when over the allocation.
  spending,

  /// Money set aside. Never warn for saving too much.
  savings,
}

@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required String colorKey,
    required int sortOrder,
    required bool archived,
  }) = _Category;
}
