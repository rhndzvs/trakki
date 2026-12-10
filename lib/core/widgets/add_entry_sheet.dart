import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../formatters/formatters.dart';
import '../messages/validation_messages.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'category_choice_field.dart';
import 'date_field.dart';
import 'money_field.dart';
import 'month_switcher.dart';

/// What the add-entry sheet returns: the entry and the month it belongs to.
class NewEntry {
  const NewEntry({required this.month, required this.entry});

  final MonthView month;
  final Entry entry;
}

/// Opens a sheet to record one itemized entry. Returns it, or null if
/// cancelled. Saving is up to the caller (see `addEntryFlow`).
///
/// - With a [category] the sheet is for that category only; without one the
///   user picks Savings, Wants or Family Support.
/// - [months] (oldest first) are the months the entry may go in, starting
///   at [initialIndex]. With more than one, arrows switch month.
Future<NewEntry?> showAddEntrySheet(
  BuildContext context, {
  required List<MonthView> months,
  required int initialIndex,
  required DateTime today,
  BudgetCategory? category,
}) {
  return showModalBottomSheet<NewEntry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    // Above the app's bottom bar and its center button.
    useRootNavigator: true,
    builder: (_) => _AddEntryForm(
      months: months,
      initialIndex: initialIndex,
      today: today,
      category: category,
    ),
  );
}

class _AddEntryForm extends StatefulWidget {
  const _AddEntryForm({
    required this.months,
    required this.initialIndex,
    required this.today,
    required this.category,
  });

  final List<MonthView> months;
  final int initialIndex;
  final DateTime today;
  final BudgetCategory? category;

  @override
  State<_AddEntryForm> createState() => _AddEntryFormState();
}

class _AddEntryFormState extends State<_AddEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();
  final _amount = TextEditingController();
  late int _index = widget.initialIndex;
  late BudgetCategory? _category = widget.category;
  late DateTime _date = _defaultDateFor(_month);

  MonthView get _month => widget.months[_index];

  DateTime _defaultDateFor(MonthView m) =>
      defaultEntryDate(m.record.year, m.record.month, widget.today);

  @override
  void dispose() {
    _note.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _moveTo(int index) => setState(() {
    _index = index;
    final range = entryDateRange(_month.record.year, _month.record.month);
    // Keep a date the user picked only if it fits the new month.
    if (_date.isBefore(range.first) || _date.isAfter(range.last)) {
      _date = _defaultDateFor(_month);
    }
  });

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      NewEntry(
        month: _month,
        entry: Entry(
          category: _category!,
          date: _date,
          note: _note.text.trim(),
          amount: parseEntryAmount(_amount.text).value!,
        ),
      ),
    );
  }

  String get _title {
    final c = widget.category;
    if (c == null) return 'Add entry';
    return 'Add ${c.label} ${c == BudgetCategory.savings ? 'saving' : 'expense'}';
  }

  @override
  Widget build(BuildContext context) {
    final range = entryDateRange(_month.record.year, _month.record.month);
    final canSwitch = widget.months.length > 1;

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
              Semantics(
                header: true,
                child: Text(_title, style: AppTextStyles.sectionTitle),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (widget.category == null) ...[
                CategoryChoiceField(
                  onChanged: (c) => setState(() => _category = c),
                  validator: (c) =>
                      c == null ? ValidationMessages.chooseCategory : null,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (canSwitch) ...[
                const Text('Month', style: AppTextStyles.label),
                MonthSwitcher(
                  label: Formatters.monthYear(_month.span.start),
                  onPrevious: _index > 0 ? () => _moveTo(_index - 1) : null,
                  onNext: _index < widget.months.length - 1
                      ? () => _moveTo(_index + 1)
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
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
                // A new field per month, so the picker opens on that month.
                key: ValueKey(_index),
                label: 'Date',
                value: _date,
                firstDate: range.first,
                lastDate: range.last,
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
