import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/templates/starter_template.dart';
import '../../../../domain/templates/starter_templates.dart';
import '../../../../shared/widgets/cards/choice_tile.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../providers/onboarding_controller.dart';
import 'step_heading.dart';
import 'template_split_bar.dart';

class TemplateStep extends ConsumerWidget {
  const TemplateStep({super.key});

  static String _description(StarterTemplate template) => switch (template.id) {
    'fifty_thirty_twenty' => 'Needs 50%, wants 30%, and savings 20%.',
    'with_family' =>
      'Needs 50%, family support 20%, wants 15%, and savings 15%.',
    _ => 'Start empty and add your own categories.',
  };

  static IconData _icon(StarterTemplate template) => switch (template.id) {
    'fifty_thirty_twenty' => AppIcons.chartPieSlice,
    'with_family' => AppIcons.heart,
    _ => AppIcons.squaresFour,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      onboardingControllerProvider.select((s) => s.template),
    );
    final controller = ref.read(onboardingControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(
          title: 'Pick a starting plan',
          hint: 'How your money gets split. You can change it later.',
        ),
        for (final template in StarterTemplates.all) ...[
          ChoiceTile(
            title: template.name,
            description: _description(template),
            icon: _icon(template),
            footer: template.categories.isEmpty
                ? null
                : TemplateSplitBar(categories: template.categories),
            selected: selected.id == template.id,
            onTap: () => controller.selectTemplate(template),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
