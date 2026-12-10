import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../messages/validation_messages.dart';
import '../theme/app_spacing.dart';
import 'allocation_section.dart';
import 'commute_settings_section.dart';
import 'daily_rate_section.dart';
import 'internship_dates_section.dart';
import 'settings_controllers.dart';
import 'settings_topic.dart';

/// Edits [BudgetSettings], or only one [topic] of it on a page whose app bar
/// names it. First-run setup asks the same questions one step at a time with the
/// same sections. Saving always checks the whole settings, so the rules live
/// in one place; the other topics keep their [initial] values.
class SettingsForm extends StatefulWidget {
  const SettingsForm({
    super.key,
    required this.initial,
    required this.submitLabel,
    required this.onSubmit,
    this.isEditing = false,
    this.topic,
  });

  /// The one part to edit, or null for every part, each under its own title.
  final SettingsTopic? topic;

  final BudgetSettings initial;
  final String submitLabel;
  final Future<void> Function(BudgetSettings settings) onSubmit;

  /// Shows notes about how changes affect months that already exist.
  final bool isEditing;

  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late final _fields = SettingsControllers(widget.initial);
  bool _saving = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    final fieldsOk = _formKey.currentState!.validate();
    final settings = _fields.input.toSettings();
    if (!fieldsOk || settings == null) {
      return _showSnack(ValidationMessages.fixFields);
    }

    setState(() => _saving = true);
    try {
      await widget.onSubmit(settings);
    } catch (_) {
      if (mounted) _showSnack(ValidationMessages.settingsNotSaved);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final single = widget.topic != null;
    final topics = single ? [widget.topic!] : SettingsTopic.values;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final topic in topics) ...[
            switch (topic) {
              SettingsTopic.dates => InternshipDatesSection(
                title: single ? null : SettingsTopic.dates.sectionTitle,
                start: _fields.start,
                end: _fields.end,
                onStartChanged: (d) => setState(() => _fields.start = d),
                onEndChanged: (d) => setState(() => _fields.end = d),
                isEditing: widget.isEditing,
              ),
              SettingsTopic.dailyRate => DailyRateSection(
                title: single ? null : SettingsTopic.dailyRate.sectionTitle,
                controller: _fields.dailyRate,
                isEditing: widget.isEditing,
              ),
              SettingsTopic.commute => CommuteSettingsSection(
                title: single ? null : SettingsTopic.commute.sectionTitle,
                commuteRate: _fields.commuteRate,
                maxCommute: _fields.maxCommute,
              ),
              SettingsTopic.split => AllocationSection(
                title: single ? null : SettingsTopic.split.sectionTitle,
                savings: _fields.savings,
                wants: _fields.wants,
                family: _fields.family,
                isEditing: widget.isEditing,
              ),
            },
            const SizedBox(height: AppSpacing.lg),
          ],
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}
