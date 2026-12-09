import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/domain.dart';

/// One entry: note, date, amount and a delete button.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, required this.onDelete});

  final Entry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final note = entry.note.trim().isEmpty ? 'No note' : entry.note;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note, style: AppTextStyles.body),
              Text(Formatters.date(entry.date), style: AppTextStyles.caption),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(Formatters.currency(entry.amount), style: AppTextStyles.money),
        IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete $note',
        ),
      ],
    );
  }
}
