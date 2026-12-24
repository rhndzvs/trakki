import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/inputs/profile_name_field.dart';
import '../providers/onboarding_controller.dart';
import 'restore_backup_button.dart';
import 'step_heading.dart';

class NameStep extends ConsumerWidget {
  const NameStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      onboardingControllerProvider.select((s) => s.profileName),
    );
    final controller = ref.read(onboardingControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(title: 'What should we call you?'),
        ProfileNameField(
          label: 'Your name (optional)',
          value: name,
          onChanged: controller.setProfileName,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        // The tour's Skip jumps past page 1, so the backup way back is here
        // too. It scrolls with the step: pinned, it would leave no room for
        // the field above the keyboard at large text.
        const RestoreBackupButton(),
      ],
    );
  }
}
