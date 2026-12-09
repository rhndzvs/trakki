import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/content_width.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/settings_form.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/budget_settings.dart';

/// First-run setup. Saving creates the months; the router then opens the app.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: ContentWidth.padding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                child: const Text(
                  'Welcome to Trakki',
                  style: AppTextStyles.screenTitle,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Tell us about your internship and Trakki will set up a '
                'budget for each month. You can change any of this later.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.xl),
              SettingsForm(
                initial: BudgetSettings.defaults(),
                submitLabel: 'Start planning',
                onSubmit: (settings) =>
                    ref.read(settingsRepositoryProvider).save(settings),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
