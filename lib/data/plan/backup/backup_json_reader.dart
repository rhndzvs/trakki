import '../../../domain/plan/plan_domain.dart';
import 'plan_backup_codec.dart';

/// Throws the [PlanBackupProblem.invalidData] error for [detail].
Never invalidBackup(String detail) =>
    throw PlanBackupException(PlanBackupProblem.invalidData, detail);

/// Turns the JSON of a format 2 backup into a snapshot, checking the type
/// and range of every value. What the values mean together is checked
/// afterwards by [validatePlanSnapshot].
PlanSnapshot backupJsonToSnapshot(Map<String, dynamic> json) {
  final p = _map(json['plan'], 'plan');
  final plan = Plan(
    id: _text(p['id'], 'plan.id'),
    name: _text(p['name'], 'plan.name'),
    startDate: _date(p['startDate'], 'plan.startDate'),
    endDate: p['endDate'] == null ? null : _date(p['endDate'], 'plan.endDate'),
    incomeMode: _enum(IncomeMode.values, p['incomeMode'], 'plan.incomeMode'),
    defaultMonthlyIncome: _moneyOrNull(
      p['defaultMonthlyIncome'],
      'plan.defaultMonthlyIncome',
    ),
    defaultDailyRate: _moneyOrNull(
      p['defaultDailyRate'],
      'plan.defaultDailyRate',
    ),
    createdAt: _stamp(p['createdAt'], 'plan.createdAt'),
    updatedAt: _stamp(p['updatedAt'], 'plan.updatedAt'),
  );

  final categories = <Category>[];
  for (final (i, item) in _list(json['categories'], 'categories').indexed) {
    final at = 'categories[$i]';
    final c = _map(item, at);
    final rule = CategoryDraft(
      name: _text(c['name'], '$at.name'),
      kind: _enum(CategoryKind.values, c['kind'], '$at.kind'),
      colorKey: _text(c['color'], '$at.color'),
      iconKey: _text(c['icon'], '$at.icon'),
      defaultPct: _intOrNull(c['defaultPct'], '$at.defaultPct'),
      defaultAmount: _moneyOrNull(c['defaultAmount'], '$at.defaultAmount'),
      ratePerDay: _moneyOrNull(c['ratePerDay'], '$at.ratePerDay'),
      monthlyCap: _moneyOrNull(c['monthlyCap'], '$at.monthlyCap'),
    ).toRule();
    if (rule == null) invalidBackup('$at: values do not fit its kind');
    // A value that belongs to another kind is as wrong as a missing one.
    final extra = switch (rule) {
      SavingsRule() ||
      PercentRule() => ['defaultAmount', 'ratePerDay', 'monthlyCap'],
      FixedAmountRule() => ['defaultPct', 'ratePerDay', 'monthlyCap'],
      PerDayRule() => ['defaultPct', 'defaultAmount'],
    };
    if (extra.any((key) => c[key] != null)) invalidBackup('$at: extra values');
    final archived = c['archivedFrom'];
    final archivedFrom = archived == null
        ? null
        : (archived is String ? MonthRef.tryParse(archived) : null) ??
              invalidBackup('$at.archivedFrom');
    categories.add(
      Category(
        id: _text(c['id'], '$at.id'),
        planId: plan.id,
        name: c['name'] as String,
        colorKey: c['color'] as String,
        iconKey: c['icon'] as String,
        position: _int(c['position'], '$at.position'),
        rule: rule,
        archivedFrom: archivedFrom,
        createdAt: _stamp(c['createdAt'], '$at.createdAt'),
        updatedAt: _stamp(c['updatedAt'], '$at.updatedAt'),
      ),
    );
  }

  final months = <PlanMonth>[];
  final entries = <PlanEntry>[];
  for (final (i, item) in _list(json['months'], 'months').indexed) {
    final at = 'months[$i]';
    final m = _map(item, at);
    final id = _text(m['id'], '$at.id');
    final month = _int(m['month'], '$at.month');
    if (month < 1 || month > 12) invalidBackup('$at.month');
    months.add(
      PlanMonth(
        id: id,
        planId: plan.id,
        year: _int(m['year'], '$at.year'),
        month: month,
        incomeMode: _enum(IncomeMode.values, m['incomeMode'], '$at.incomeMode'),
        monthlyIncome: _moneyOrNull(m['monthlyIncome'], '$at.monthlyIncome'),
        dailyRate: _moneyOrNull(m['dailyRate'], '$at.dailyRate'),
        workdays: _int(m['workdays'], '$at.workdays'),
        createdAt: _stamp(m['createdAt'], '$at.createdAt'),
        updatedAt: _stamp(m['updatedAt'], '$at.updatedAt'),
        inputs: [
          for (final (j, x) in _list(m['categories'], '$at.categories').indexed)
            _input(_map(x, '$at.categories[$j]'), id, '$at.categories[$j]'),
        ],
      ),
    );
    for (final (j, x) in _list(m['entries'], '$at.entries').indexed) {
      final where = '$at.entries[$j]';
      final e = _map(x, where);
      entries.add(
        PlanEntry(
          id: _text(e['id'], '$where.id'),
          monthId: id,
          categoryId: _text(e['categoryId'], '$where.categoryId'),
          date: _date(e['date'], '$where.date'),
          note: _text(e['note'], '$where.note', allowEmpty: true),
          amount: _money(e['amount'], '$where.amount'),
          createdAt: _stamp(e['createdAt'], '$where.createdAt'),
          updatedAt: _stamp(e['updatedAt'], '$where.updatedAt'),
        ),
      );
    }
  }
  return PlanSnapshot(
    plan: plan,
    categories: categories,
    months: months,
    entries: entries,
  );
}

MonthCategoryInput _input(Map<String, dynamic> j, String monthId, String at) =>
    MonthCategoryInput(
      id: _text(j['id'], '$at.id'),
      monthId: monthId,
      categoryId: _text(j['categoryId'], '$at.categoryId'),
      pct: _intOrNull(j['pct'], '$at.pct'),
      amount: _moneyOrNull(j['amount'], '$at.amount'),
      days: _intOrNull(j['days'], '$at.days'),
      createdAt: _stamp(j['createdAt'], '$at.createdAt'),
      updatedAt: _stamp(j['updatedAt'], '$at.updatedAt'),
    );

String _text(Object? v, String at, {bool allowEmpty = false}) {
  if (v is! String || (!allowEmpty && v.trim().isEmpty) || v.length > 200) {
    invalidBackup(at);
  }
  return v;
}

int _int(Object? v, String at) {
  if (v is! int) invalidBackup(at);
  return v;
}

int? _intOrNull(Object? v, String at) => v == null ? null : _int(v, at);

/// Whole centavos, never negative, below ₱10 billion.
int _money(Object? v, String at) {
  if (v is! int || v < 0 || v >= 1000000000000) invalidBackup(at);
  return v;
}

int? _moneyOrNull(Object? v, String at) => v == null ? null : _money(v, at);

/// UTC epoch milliseconds, never negative.
int _stamp(Object? v, String at) {
  if (v is! int || v < 0) invalidBackup(at);
  return v;
}

T _enum<T extends Enum>(List<T> values, Object? v, String at) =>
    values.where((e) => e.name == v).firstOrNull ?? invalidBackup(at);

final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

DateTime _date(Object? v, String at) {
  if (v is! String || !_datePattern.hasMatch(v)) invalidBackup(at);
  final [y, m, d] = v.split('-').map(int.parse).toList();
  final date = DateTime.utc(y, m, d);
  // Rejects dates like 2026-02-30, which DateTime would roll over.
  if (date.year != y || date.month != m || date.day != d) invalidBackup(at);
  return date;
}

Map<String, dynamic> _map(Object? v, String at) {
  if (v is! Map<String, dynamic>) invalidBackup(at);
  return v;
}

List<Object?> _list(Object? v, String at) {
  if (v is! List) invalidBackup(at);
  return v;
}
