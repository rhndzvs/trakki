import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A titled group of content inside a card.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
  });

  /// Null leaves the title out, for screens whose heading already names the
  /// content (such as a setup step).
  final String? title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Semantics(
                header: true,
                child: Text(title!, style: AppTextStyles.sectionTitle),
              ),
            if (subtitle != null) ...[
              if (title != null) const SizedBox(height: AppSpacing.xs),
              Text(subtitle!, style: AppTextStyles.label),
            ],
            if (title != null || subtitle != null)
              const SizedBox(height: AppSpacing.lg),
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.lg),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
