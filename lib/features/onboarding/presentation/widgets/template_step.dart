import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/templates/starter_template.dart';
import '../../../../domain/templates/starter_templates.dart';
import '../../../../shared/widgets/cards/choice_tile.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../providers/onboarding_controller.dart';
import 'step_heading.dart';

class TemplateStep extends ConsumerWidget {
  const TemplateStep({super.key});

  static String _description(StarterTemplate template) => switch (template.id) {
    'fifty_thirty_twenty' => 'Needs 50%, wants 30%, and savings 20%.',
    'intern' => 'Commute, savings, wants, and family support, paid per day.',
    _ => 'Start empty and add your own categories.',
  };

  static IconData _icon(StarterTemplate template) => switch (template.id) {
    'fifty_thirty_twenty' => AppIcons.chartPieSlice,
    'intern' => AppIcons.graduationCap,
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
          intro: 'You can rename, change, or remove any category later.',
        ),
        for (final template in StarterTemplates.all) ...[
          ChoiceTile(
            title: template.name,
            description: _description(template),
            icon: _icon(template),
            selected: selected.id == template.id,
            onTap: () => controller.selectTemplate(template),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
