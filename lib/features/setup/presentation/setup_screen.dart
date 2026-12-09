import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/messages/validation_messages.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/allocation_section.dart';
import '../../../core/widgets/commute_settings_section.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/daily_rate_section.dart';
import '../../../core/widgets/internship_dates_section.dart';
import '../../../core/widgets/settings_controllers.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/domain.dart';
import 'setup_progress.dart';
import 'setup_review.dart';
import 'setup_step.dart';

/// First-run setup, one question per step. Uses the same fields and checks
/// as the Settings form. Saving creates the months; the router then shows
/// the welcome screen.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fields = SettingsControllers(BudgetSettings.defaults());
  SetupStep _step = SetupStep.values.first;
  bool _saving = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  /// The domain check for everything a step asks.
  bool _stepValid(SetupStep step) {
    final input = _fields.input;
    return switch (step) {
      SetupStep.dates => input.datesOk,
      SetupStep.dailyRate => input.dailyRateOk,
      SetupStep.commute => input.commuteOk,
      SetupStep.split => input.splitOk,
      SetupStep.review => input.toSettings() != null,
    };
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _goTo(SetupStep step) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _step = step);
  }

  void _back() => _goTo(SetupStep.values[_step.index - 1]);

  void _next() {
    // Shows the messages under this step's fields.
    final fieldsOk = _formKey.currentState!.validate();
    if (!fieldsOk || !_stepValid(_step)) {
      return _showSnack(ValidationMessages.fixFields);
    }
    _goTo(SetupStep.values[_step.index + 1]);
  }

  Future<void> _finish() async {
    final settings = _fields.input.toSettings();
    if (settings == null) {
      // Only reachable if a step was skipped; send the user to fix it.
      _goTo(SetupStep.values.firstWhere((s) => !_stepValid(s)));
      return _showSnack(ValidationMessages.fixFields);
    }
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).save(settings);
    } catch (_) {
      if (mounted) _showSnack(ValidationMessages.settingsNotSaved);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _content() => switch (_step) {
    SetupStep.dates => InternshipDatesSection(
      title: null,
      start: _fields.start,
      end: _fields.end,
      onStartChanged: (d) => setState(() => _fields.start = d),
      onEndChanged: (d) => setState(() => _fields.end = d),
    ),
    SetupStep.dailyRate => DailyRateSection(
      title: null,
      controller: _fields.dailyRate,
    ),
    SetupStep.commute => CommuteSettingsSection(
      title: null,
      commuteRate: _fields.commuteRate,
      maxCommute: _fields.maxCommute,
    ),
    SetupStep.split => AllocationSection(
      title: null,
      savings: _fields.savings,
      wants: _fields.wants,
      family: _fields.family,
    ),
    // Every earlier step was checked before reaching this one.
    SetupStep.review => SetupReview(
      settings: _fields.input.toSettings()!,
      onEdit: _goTo,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final step = _step;
    return PopScope(
      // System back goes to the previous step.
      canPop: step.isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: AnimatedSwitcher(
              duration: AppMotion.of(context),
              switchInCurve: AppMotion.curve,
              child: SingleChildScrollView(
                key: ValueKey(step),
                padding: ContentWidth.padding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    SetupProgress(
                      step: step.index,
                      count: SetupStep.values.length,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        step.question,
                        style: AppTextStyles.screenTitle,
                      ),
                    ),
                    if (step.description != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        step.description!,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    _content(),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: ContentWidth.padding(context),
            child: Row(
              children: [
                if (!step.isFirst) ...[
                  OutlinedButton(
                    onPressed: _saving ? null : _back,
                    child: const Text('Back'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : (step.isLast ? _finish : _next),
                    child: _saving
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(step.isLast ? 'Start planning' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
