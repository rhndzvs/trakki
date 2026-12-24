import 'package:material_ui/material_ui.dart';

import '../../../domain/validators/profile_validator.dart';
import 'app_text_field.dart';

/// The optional profile name, in onboarding and on the Profile screen.
/// Shows an error while [value] is too long. An empty name is fine, and so
/// is an older, longer [savedName] that has not been changed.
class ProfileNameField extends StatelessWidget {
  const ProfileNameField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.savedName,
  });

  static const String tooLongMessage =
      'Keep the name to ${ProfileValidator.maxNameLength} characters or '
      'fewer.';

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? savedName;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label,
    value: value,
    onChanged: onChanged,
    keyboardType: TextInputType.name,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.done,
    errorText: ProfileValidator.isTooLong(value, savedName: savedName)
        ? tooLongMessage
        : null,
  );
}
