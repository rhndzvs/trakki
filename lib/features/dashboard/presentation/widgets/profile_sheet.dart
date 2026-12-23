import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/providers.dart';
import '../../../../domain/validators/profile_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/profile_name_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';

/// Adds, changes, or removes the name Home greets the user with (PRD 6.13).
class ProfileSheet extends ConsumerStatefulWidget {
  const ProfileSheet({required this.savedName, super.key});

  /// The name when the sheet opened. The form starts from it once.
  final String? savedName;

  static Future<void> open(BuildContext context, String? savedName) async {
    // "Name saved" from a moment ago would cover this sheet's buttons.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => ProfileSheet(savedName: savedName),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  @override
  ConsumerState<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends ConsumerState<ProfileSheet> {
  late String _name = widget.savedName ?? '';
  bool _saving = false;
  bool _failed = false;

  bool get _canSave =>
      !_saving &&
      !ProfileValidator.isTooLong(_name) &&
      ProfileValidator.clean(_name) != widget.savedName;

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
        Navigator.of(context)
            .pop(saved.profileName == null ? 'Name removed' : 'Name saved');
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
  Widget build(BuildContext context) => AppSheetBody(
    title: 'Your name',
    footer: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: 'Save',
          expand: true,
          isLoading: _saving,
          onPressed: _canSave ? () => _save(_name) : null,
        ),
        if (widget.savedName != null) ...[
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: 'Remove name',
            variant: AppButtonVariant.text,
            expand: true,
            onPressed: _saving ? null : () => _save(null),
          ),
        ],
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ProfileNameField(
          label: 'Name',
          value: _name,
          onChanged: (text) => setState(() => _name = text),
        ),
        if (_failed) ...[
          const SizedBox(height: AppSpacing.md),
          const WarningBanner(
            message: "We couldn't save that. Please try again.",
          ),
        ],
      ],
    ),
  );
}
