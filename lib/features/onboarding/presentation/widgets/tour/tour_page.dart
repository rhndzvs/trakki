import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_palette.dart';
import '../../../../../app/theme/app_spacing.dart';

/// One intro tour page: the illustration, then a heading and description.
///
/// The heading and description sit in the same place on every page, so
/// nothing jumps on a swipe:
/// - The illustration area's height comes only from the screen and the text
///   size, never from this page's own text.
/// - The heading keeps the height of the tallest of all [titles], because
///   with large text some wrap and others do not.
///
/// A longer description only grows downward. The illustration shrinks first
/// on small screens and with large text. If the page still does not fit, it
/// scrolls.
class TourPage extends StatelessWidget {
  const TourPage({
    required this.demo,
    required this.titles,
    required this.index,
    required this.description,
    super.key,
  });

  final Widget demo;

  /// The headings of every tour page. Only the one at [index] shows.
  final List<String> titles;

  final int index;
  final String description;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final areaHeight = math.max(
          constraints.maxHeight - AppTourSize.textReserve * textScale,
          AppTourSize.demoMinHeight,
        );
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: areaHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: AppTourSize.demoMaxHeight,
                    ),
                    child: demo,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              // As tall as its tallest child; the others are not drawn or
              // read by screen readers.
              IndexedStack(
                index: index,
                alignment: Alignment.topCenter,
                children: [
                  for (final title in titles)
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: context.textStyles.headline,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                description,
                style: context.textStyles.body,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}
