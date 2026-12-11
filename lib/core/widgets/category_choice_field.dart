import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/category_colors.dart';
import '../theme/category_icons.dart';

/// Pick one of [categories] (the ones that take entries). Chips wrap onto
/// more lines with large text. The picked chip shows a check mark as well
/// as a fill, so the choice never depends on color alone.
class CategoryChoiceField extends FormField<Category> {
  CategoryChoiceField({
    super.key,
    required List<Category> categories,
    super.validator,
    ValueChanged<Category>? onChanged,
  }) : super(
         // Clears the "choose one" message as soon as a category is picked.
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (field) => Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             const Text('Category', style: AppTextStyles.label),
             const SizedBox(height: AppSpacing.sm),
             Wrap(
               spacing: AppSpacing.sm,
               runSpacing: AppSpacing.sm,
               children: [
                 for (final c in categories)
                   ChoiceChip(
                     label: Text(c.name),
                     // The check mark takes the icon's place when picked.
                     avatar: field.value?.id == c.id
                         ? null
                         : Icon(c.icon, color: c.color, size: 20),
                     selected: field.value?.id == c.id,
                     onSelected: (_) {
                       field.didChange(c);
                       onChanged?.call(c);
                     },
                   ),
               ],
             ),
             if (field.hasError) ...[
               const SizedBox(height: AppSpacing.sm),
               Text(
                 field.errorText!,
                 style: AppTextStyles.caption.copyWith(color: AppColors.error),
               ),
             ],
           ],
         ),
       );
}
