import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/large_text.dart';
import '../../../domain/plan/plan_domain.dart';

/// One entry: note, date, amount and a delete button. With large system
/// text the amount moves under the note, so the note keeps the full width.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, required this.onDelete});

  final PlanEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final note = entry.note.trim().isEmpty ? 'No note' : entry.note;
    final amount = Text(
      Formatters.currency(entry.amount),
      style: AppTextStyles.money,
    );
    final stacked = isLargeText(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note, style: AppTextStyles.body),
              if (stacked) amount,
              Text(Formatters.date(entry.date), style: AppTextStyles.caption),
            ],
          ),
        ),
        if (!stacked) ...[const SizedBox(width: AppSpacing.sm), amount],
        IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline_rounded),
          tooltip: 'Delete $note',
        ),
      ],
    );
  }
}
