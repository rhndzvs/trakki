import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';

/// The category icons from DESIGN.md, by the token stored for each
/// category.
const categoryIcons = <String, IconData>{
  'bus': Icons.directions_bus_rounded,
  'savings': Icons.savings_rounded,
  'shopping_bag': Icons.shopping_bag_rounded,
  'favorite': Icons.favorite_rounded,
  'home': Icons.home_rounded,
  'food': Icons.restaurant_rounded,
  'groceries': Icons.local_grocery_store_rounded,
  'school': Icons.school_rounded,
  'books': Icons.menu_book_rounded,
  'travel': Icons.flight_rounded,
  'bolt': Icons.bolt_rounded,
  'wifi': Icons.wifi_rounded,
  'phone': Icons.smartphone_rounded,
  'health': Icons.medical_services_rounded,
  'fitness': Icons.fitness_center_rounded,
  'games': Icons.sports_esports_rounded,
  'coffee': Icons.local_cafe_rounded,
  'pets': Icons.pets_rounded,
  'gift': Icons.card_giftcard_rounded,
  'child': Icons.child_care_rounded,
};

/// The icon for a stored icon token; an unknown token falls back to a
/// generic category icon.
IconData categoryIcon(String token) =>
    categoryIcons[token] ?? Icons.category_rounded;

/// Each category's one icon, used everywhere.
extension CategoryIcon on Category {
  IconData get icon => categoryIcon(iconKey);
}

extension CategoryDraftIcon on CategoryDraft {
  IconData get icon => categoryIcon(iconKey);
}
