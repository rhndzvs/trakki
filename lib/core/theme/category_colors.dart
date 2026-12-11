import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';
import 'category_palette.dart';

/// The palette color for a stored color token such as `sky`. An unknown
/// token (only possible in hand-edited data) falls back to the first
/// palette color.
Color categoryColor(String token) =>
    CategoryPalette.values.asNameMap()[token]?.color ??
    CategoryPalette.values.first.color;

/// Each category's palette color, from its token.
extension CategoryColor on Category {
  Color get color => categoryColor(colorKey);
}

extension CategoryDraftColor on CategoryDraft {
  Color get color => categoryColor(colorKey);
}
