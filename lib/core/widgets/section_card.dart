import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'icon_badge.dart';

/// A titled group of content inside a card, optionally with an [icon] badge
/// next to the title.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.framed = true,
  });

  /// Null leaves the title out, for screens whose heading already names the
  /// content (such as a setup step).
  final String? title;
  final String? subtitle;
  final List<Widget> children;
  final IconData? icon;
  final Color? iconColor;

  /// False drops the card, so the fields stand alone on a screen that
  /// already frames them (such as a setup step) instead of drawing a border
  /// inside a border.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final heading = title == null
        ? null
        : Semantics(
            header: true,
            child: Text(title!, style: AppTextStyles.sectionTitle),
          );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading != null)
          icon == null
              ? heading
              : CardHeading(
                  icon: icon!,
                  color: iconColor ?? Theme.of(context).colorScheme.primary,
                  child: heading,
                ),
        if (subtitle != null) ...[
          if (title != null) const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle!,
            style: framed ? AppTextStyles.label : AppTextStyles.labelOnPage,
          ),
        ],
        if (title != null || subtitle != null)
          const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.lg),
          children[i],
        ],
      ],
    );
    if (!framed) return content;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: content,
      ),
    );
  }
}

/// An icon badge followed by a card's title.
class CardHeading extends StatelessWidget {
  const CardHeading({
    super.key,
    required this.icon,
    required this.color,
    required this.child,
  });

  final IconData icon;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBadge(icon: icon, color: color),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: child),
      ],
    );
  }
}
