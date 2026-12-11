import 'package:material_ui/material_ui.dart';

/// Text scale from which side-by-side layouts stack, so that words are not
/// broken in narrow columns.
const largeTextScale = 1.3;

/// Whether the system text size is large enough to stack side-by-side
/// layouts.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) >= largeTextScale;
