import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_spacing.dart';

/// Holds a tour illustration: drawn on a fixed canvas and scaled to the
/// space it gets, so it keeps its shape and never overflows. It is
/// decorative, so it takes no taps and screen readers skip it. The text
/// scale is held at 1.0 inside, so large system text cannot break the
/// drawing; the page's title and description still scale normally.
class TourDemoFrame extends StatelessWidget {
  const TourDemoFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1,
          child: FittedBox(
            child: SizedBox.fromSize(size: AppTourSize.canvas, child: child),
          ),
        ),
      ),
    );
  }
}
