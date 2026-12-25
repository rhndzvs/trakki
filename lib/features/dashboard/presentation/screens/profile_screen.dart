import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/providers.dart';
import '../../../../domain/validators/profile_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/profile_name_field.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';

/// Adds, changes, or removes the name Home greets the user with (PRD 6.13).
/// Opened from the first row of Settings, and returns there.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const String path = '/overview/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    title: 'Profile',
    leading: AppIconButton(
      icon: AppIcons.arrowLeft,
      semanticLabel: 'Back',
      onPressed: () => context.pop(),
    ),
    body: switch (ref.watch(settingsStreamProvider)) {
      AsyncValue(:final value?) => _ProfileForm(savedName: value.profileName),
      AsyncValue(hasError: true) => EmptyState(
        icon: AppIcons.warning,
        message: "We couldn't load your profile. Please try again.",
        actionLabel: 'Try again',
        onAction: () => ref.invalidate(settingsStreamProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    },
  );
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.savedName});

  final String? savedName;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  /// The name when the screen opened. The form starts from it once, so the
  /// buttons do not change while the screen closes after a save.
  late final String? _savedName = widget.savedName;
  late String _name = _savedName ?? '';
  bool _saving = false;
  bool _failed = false;

  bool get _canSave =>
      !_saving &&
      !ProfileValidator.isTooLong(_name, savedName: _savedName) &&
      ProfileValidator.clean(_name) != _savedName;

  Future<void> _save(String? name) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      final saved = await ref
          .read(settingsRepositoryProvider)
          .setProfileName(name);
      if (mounted) {
        AppSnackbar.show(
          context,
          saved.profileName == null ? 'Name removed' : 'Name saved',
        );
        context.pop();
      }
    } on Object catch (error) {
      debugPrint('Saving the name failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    children: [
      ProfileNameField(
        label: 'Name',
        value: _name,
        savedName: _savedName,
        onChanged: (text) => setState(() => _name = text),
      ),
      if (_failed) ...[
        const SizedBox(height: AppSpacing.md),
        const WarningBanner(
          message: "We couldn't save that. Please try again.",
        ),
      ],
      const SizedBox(height: AppSpacing.sectionGap),
      AppButton(
        label: 'Save',
        expand: true,
        isLoading: _saving,
        onPressed: _canSave ? () => _save(_name) : null,
      ),
      if (_savedName != null) ...[
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          label: 'Remove name',
          variant: AppButtonVariant.text,
          expand: true,
          onPressed: _saving ? null : () => _save(null),
        ),
      ],
    ],
  );
}
