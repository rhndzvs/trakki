import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_text_styles.dart';

/// One intro tour page: the illustration, then a heading and description,
/// then an optional extra (the backup button on page 1).
///
/// The illustration gets what is left after room for the text, scaled by
/// the text size, so it shrinks first on small screens and with large
/// text. If the page still does not fit, it scrolls.
class TourPage extends StatelessWidget {
  const TourPage({
    required this.demo,
    required this.title,
    required this.description,
    super.key,
    this.extra,
  });

  final Widget demo;
  final String title;
  final String description;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final more = extra;
    return LayoutBuilder(
      builder: (context, constraints) {
        final demoHeight =
            (constraints.maxHeight - AppTourSize.textReserve * textScale)
                .clamp(AppTourSize.demoMinHeight, AppTourSize.demoMaxHeight);
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: demoHeight,
                  child: Center(child: demo),
                ),
                const SizedBox(height: AppSpacing.xl),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppTextStyles.headline,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  description,
                  style: AppTextStyles.body,
                  textAlign: TextAlign.center,
                ),
                if (more != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  more,
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
