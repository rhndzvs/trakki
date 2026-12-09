import 'package:material_ui/material_ui.dart';

import '../../../core/messages/validation_messages.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/date_field.dart';
import '../../../core/widgets/money_field.dart';
import '../../../domain/domain.dart';

/// Opens a sheet to record one [category] entry within [span]'s calendar
/// month. Returns the new entry, or null if cancelled.
Future<Entry?> showAddEntrySheet(
  BuildContext context, {
  required BudgetCategory category,
  required MonthSpan span,
}) {
  return showModalBottomSheet<Entry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AddEntryForm(category: category, span: span),
  );
}

class _AddEntryForm extends StatefulWidget {
  const _AddEntryForm({required this.category, required this.span});

  final BudgetCategory category;
  final MonthSpan span;

  @override
  State<_AddEntryForm> createState() => _AddEntryFormState();
}

class _AddEntryFormState extends State<_AddEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();
  final _amount = TextEditingController();

  // Entries may fall on any day of the calendar month, weekends included.
  late final _first = DateTime(widget.span.year, widget.span.month);
  late final _last = DateTime(widget.span.year, widget.span.month + 1, 0);
  late DateTime _date = _defaultDate();

  /// Today when it falls in this month, otherwise the month's first day.
  DateTime _defaultDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return today.isBefore(_first) || today.isAfter(_last) ? _first : today;
  }

  @override
  void dispose() {
    _note.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      Entry(
        category: widget.category,
        date: _date,
        note: _note.text.trim(),
        amount: parseEntryAmount(_amount.text).value!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final verb = widget.category == BudgetCategory.savings
        ? 'saving'
        : 'expense';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        AppSpacing.screenPadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add ${widget.category.label} $verb',
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: AppSpacing.lg),
              MoneyField(
                controller: _amount,
                label: 'Amount',
                validator: (text) {
                  final r = parseEntryAmount(text ?? '');
                  return r.isOk ? null : ValidationMessages.money(r.error!);
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'For example: Groceries',
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 80,
              ),
              const SizedBox(height: AppSpacing.sm),
              DateField(
                label: 'Date',
                value: _date,
                firstDate: _first,
                lastDate: _last,
                onChanged: (d) => setState(() => _date = d),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(onPressed: _save, child: const Text('Add entry')),
            ],
          ),
        ),
      ),
    );
  }
}
