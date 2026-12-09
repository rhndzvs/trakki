import 'dart:convert';

import '../../domain/domain.dart';

/// Why a file could not be read as a backup.
enum BackupProblem {
  /// Not readable text or not JSON.
  notJson,

  /// JSON, but not a Trakki backup.
  notTrakki,

  /// Made by a newer version of Trakki than this one.
  newerVersion,

  /// A Trakki backup with missing or impossible values.
  invalidData,

  /// Far bigger than any real backup.
  tooLarge,
}

class BackupException implements Exception {
  const BackupException(this.problem, [this.detail]);

  final BackupProblem problem;

  /// Where the problem is, for debugging. Not shown to the user.
  final String? detail;

  @override
  String toString() => 'BackupException($problem, $detail)';
}

/// Reads and writes the backup file format. Version 1:
///
/// ```json
/// {"format": "trakki-backup", "version": 1, "exportedAt": "...",
///  "settings": {...}, "months": [{..., "entries": [...]}]}
/// ```
///
/// Money is integer centavos and dates are `YYYY-MM-DD`, as in the database.
/// Reading checks every value, so an import never stores data the app itself
/// could not have saved.
abstract final class BackupCodec {
  static const format = 'trakki-backup';
  static const version = 1;

  /// A backup of a full internship is a few hundred KB at most.
  static const maxBytes = 5 * 1024 * 1024;

  static String encode(BackupSnapshot s, {required DateTime exportedAt}) {
    final settings = s.settings;
    return const JsonEncoder.withIndent('  ').convert({
      'format': format,
      'version': version,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'settings': {
        'internshipStart': _date(settings.internshipStart),
        'internshipEnd': _date(settings.internshipEnd),
        'commuteRatePerDay': settings.commuteRatePerDay,
        'maxMonthlyCommuteBudget': settings.maxMonthlyCommuteBudget,
        'defaultDailyRate': settings.defaultDailyRate,
        'defaultSavingsPct': settings.defaultSavingsPct,
        'defaultWantsPct': settings.defaultWantsPct,
        'defaultFamilyPct': settings.defaultFamilyPct,
      },
      'months': [
        for (final m in s.months)
          {
            'year': m.year,
            'month': m.month,
            'dailyRate': m.inputs.dailyRate,
            'internshipDays': m.inputs.internshipDays,
            'onsiteDays': m.inputs.onsiteDays,
            'savingsPct': m.inputs.savingsPct,
            'wantsPct': m.inputs.wantsPct,
            'familyPct': m.inputs.familyPct,
            'entries': [
              for (final e in m.entries)
                {
                  'category': e.category.name,
                  'date': _date(e.date),
                  'note': e.note,
                  'amount': e.amount,
                },
            ],
          },
      ],
    });
  }

  /// Reads a backup file's bytes. Throws [BackupException] if they are not
  /// a valid backup.
  static BackupSnapshot decodeBytes(List<int> bytes) {
    if (bytes.length > maxBytes) {
      throw const BackupException(BackupProblem.tooLarge);
    }
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      throw const BackupException(BackupProblem.notJson, 'not UTF-8');
    }
    return decode(text);
  }

  static BackupSnapshot decode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const BackupException(BackupProblem.notJson);
    }
    if (json is! Map<String, dynamic> || json['format'] != format) {
      throw const BackupException(BackupProblem.notTrakki);
    }
    final v = json['version'];
    if (v is! int || v < 1) _invalid('version');
    if (v > version) throw const BackupException(BackupProblem.newerVersion);

    final settings = _settings(_map(json['settings'], 'settings'));
    final seen = <String>{};
    final months = <BackupMonth>[];
    final list = _list(json['months'], 'months');
    for (var i = 0; i < list.length; i++) {
      final m = _month(_map(list[i], 'months[$i]'), 'months[$i]');
      if (!seen.add(monthKey(m.year, m.month))) _invalid('months[$i] repeats');
      months.add(m);
    }
    months.sort((a, b) => (a.year * 12 + a.month) - (b.year * 12 + b.month));
    return BackupSnapshot(settings: settings, months: months);
  }

  static BudgetSettings _settings(Map<String, dynamic> j) {
    final s = BudgetSettings(
      internshipStart: _parseDate(j['internshipStart'], 'internshipStart'),
      internshipEnd: _parseDate(j['internshipEnd'], 'internshipEnd'),
      commuteRatePerDay: _money(j['commuteRatePerDay'], 'commuteRatePerDay'),
      maxMonthlyCommuteBudget: _money(
        j['maxMonthlyCommuteBudget'],
        'maxMonthlyCommuteBudget',
      ),
      defaultDailyRate: j['defaultDailyRate'] == null
          ? null
          : _money(j['defaultDailyRate'], 'defaultDailyRate'),
      defaultSavingsPct: _pct(j['defaultSavingsPct'], 'defaultSavingsPct'),
      defaultWantsPct: _pct(j['defaultWantsPct'], 'defaultWantsPct'),
      defaultFamilyPct: _pct(j['defaultFamilyPct'], 'defaultFamilyPct'),
    );
    if (s.validate().isNotEmpty) _invalid('settings: ${s.validate()}');
    return s;
  }

  static BackupMonth _month(Map<String, dynamic> j, String at) {
    final year = j['year'];
    final month = j['month'];
    if (year is! int || year < 2000 || year > 2100) _invalid('$at.year');
    if (month is! int || month < 1 || month > 12) _invalid('$at.month');
    final days = DateTime.utc(year, month + 1, 0).day;

    final inputs = MonthInputs(
      dailyRate: j['dailyRate'] == null
          ? null
          : _money(j['dailyRate'], '$at.dailyRate'),
      internshipDays: _days(j['internshipDays'], days, '$at.internshipDays'),
      onsiteDays: _days(j['onsiteDays'], days, '$at.onsiteDays'),
      // Each month's split may total over 100%: the app saves it and shows
      // the over-allocation error, so a backup may contain it too.
      savingsPct: _pct(j['savingsPct'], '$at.savingsPct'),
      wantsPct: _pct(j['wantsPct'], '$at.wantsPct'),
      familyPct: _pct(j['familyPct'], '$at.familyPct'),
    );

    final entries = <Entry>[];
    final list = _list(j['entries'], '$at.entries');
    for (var i = 0; i < list.length; i++) {
      final where = '$at.entries[$i]';
      final e = _map(list[i], where);
      final category = BudgetCategory.itemized
          .where((c) => c.name == e['category'])
          .firstOrNull;
      if (category == null) _invalid('$where.category');
      final date = _parseDate(e['date'], '$where.date');
      if (date.year != year || date.month != month) _invalid('$where.date');
      final note = e['note'];
      if (note is! String || note.length > 80) _invalid('$where.note');
      final amount = _money(e['amount'], '$where.amount');
      if (amount == 0) _invalid('$where.amount');
      entries.add(
        Entry(category: category, date: date, note: note, amount: amount),
      );
    }
    return BackupMonth(
      year: year,
      month: month,
      inputs: inputs,
      entries: entries,
    );
  }

  // Money is whole centavos, never negative, and below ₱10 billion.
  static int _money(Object? v, String at) {
    if (v is! int || v < 0 || v >= 1000000000000) _invalid(at);
    return v;
  }

  static int _days(Object? v, int max, String at) {
    if (v is! int || v < 0 || v > max) _invalid(at);
    return v;
  }

  // 0 to 100 with at most 2 decimals, as the percentage fields allow.
  static double _pct(Object? v, String at) {
    if (v is! num || v < 0 || v > 100) _invalid(at);
    final hundredths = v * 100;
    if ((hundredths - hundredths.round()).abs() > 1e-6) _invalid(at);
    return v.toDouble();
  }

  static final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static DateTime _parseDate(Object? v, String at) {
    if (v is! String || !_datePattern.hasMatch(v)) _invalid(at);
    final [y, m, d] = v.split('-').map(int.parse).toList();
    final date = DateTime.utc(y, m, d);
    // Rejects dates like 2026-02-30, which DateTime would roll over.
    if (date.year != y || date.month != m || date.day != d) _invalid(at);
    return date;
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static Map<String, dynamic> _map(Object? v, String at) {
    if (v is! Map<String, dynamic>) _invalid(at);
    return v;
  }

  static List<Object?> _list(Object? v, String at) {
    if (v is! List) _invalid(at);
    return v;
  }

  static Never _invalid(String detail) =>
      throw BackupException(BackupProblem.invalidData, detail);
}
