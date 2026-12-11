import 'dart:convert';

import '../../../domain/plan/plan_domain.dart';
import 'backup_json_reader.dart';
import 'snapshot_validation.dart';

/// Why a file could not be read as a format 2 backup.
enum PlanBackupProblem {
  /// Not readable text or not JSON.
  notJson,

  /// JSON, but not a Trakki backup.
  notTrakki,

  /// A backup from the internship-only version (format 1), which Stage 1
  /// can't import.
  unsupportedOldVersion,

  /// Made by a newer version of Trakki than this one.
  newerVersion,

  /// A Trakki backup with missing or impossible values.
  invalidData,

  /// Far bigger than any real backup.
  tooLarge,
}

class PlanBackupException implements Exception {
  const PlanBackupException(this.problem, [this.detail]);

  final PlanBackupProblem problem;

  /// Where the problem is, for debugging. Not shown to the user.
  final String? detail;

  @override
  String toString() => 'PlanBackupException($problem, $detail)';
}

/// Reads and writes backup format 2:
///
/// ```json
/// {"format": "trakki-backup", "version": 2, "exportedAt": "...",
///  "plan": {...}, "categories": [...],
///  "months": [{..., "categories": [...], "entries": [...]}]}
/// ```
///
/// Ids are UUIDs, timestamps UTC epoch milliseconds, money centavos,
/// percentages hundredths, dates `YYYY-MM-DD`. Only live records are
/// written. Reading checks every value, so an import never stores data the
/// app itself could not have saved.
abstract final class PlanBackupCodec {
  static const format = 'trakki-backup';
  static const version = 2;
  static const maxBytes = 5 * 1024 * 1024;

  static String encode(PlanSnapshot s, {required DateTime exportedAt}) {
    final p = s.plan;
    return const JsonEncoder.withIndent('  ').convert({
      'format': format,
      'version': version,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'plan': {
        'id': p.id,
        'name': p.name,
        'startDate': _dateText(p.startDate),
        'endDate': p.endDate == null ? null : _dateText(p.endDate!),
        'incomeMode': p.incomeMode.name,
        'defaultMonthlyIncome': p.defaultMonthlyIncome,
        'defaultDailyRate': p.defaultDailyRate,
        ..._stamps(p),
      },
      'categories': [
        for (final c in s.categories)
          if (!c.isDeleted) _category(c),
      ],
      'months': [
        for (final m in s.months)
          if (!m.isDeleted)
            {
              'id': m.id,
              'year': m.year,
              'month': m.month,
              'incomeMode': m.incomeMode.name,
              'monthlyIncome': m.monthlyIncome,
              'dailyRate': m.dailyRate,
              'workdays': m.workdays,
              ..._stamps(m),
              'categories': [
                for (final i in m.inputs)
                  if (!i.isDeleted)
                    {
                      'id': i.id,
                      'categoryId': i.categoryId,
                      'pct': i.pct,
                      'amount': i.amount,
                      'days': i.days,
                      ..._stamps(i),
                    },
              ],
              'entries': [
                for (final e in s.entries)
                  if (e.monthId == m.id && !e.isDeleted)
                    {
                      'id': e.id,
                      'categoryId': e.categoryId,
                      'date': _dateText(e.date),
                      'note': e.note,
                      'amount': e.amount,
                      ..._stamps(e),
                    },
              ],
            },
      ],
    });
  }

  static Map<String, Object?> _category(Category c) {
    final d = c.toDraft();
    return {
      'id': c.id,
      'name': c.name,
      'kind': c.kind.name,
      'color': c.colorKey,
      'icon': c.iconKey,
      'position': c.position,
      'defaultPct': d.defaultPct,
      'defaultAmount': d.defaultAmount,
      'ratePerDay': d.ratePerDay,
      'monthlyCap': d.monthlyCap,
      'archivedFrom': c.archivedFrom?.key,
      ..._stamps(c),
    };
  }

  static Map<String, int> _stamps(SyncRecord r) => {
    'createdAt': r.createdAt,
    'updatedAt': r.updatedAt,
  };

  /// Reads a backup file's bytes. Throws [PlanBackupException].
  static PlanSnapshot decodeBytes(List<int> bytes) {
    if (bytes.length > maxBytes) {
      throw const PlanBackupException(PlanBackupProblem.tooLarge);
    }
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      throw const PlanBackupException(PlanBackupProblem.notJson, 'not UTF-8');
    }
    return decode(text);
  }

  static PlanSnapshot decode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const PlanBackupException(PlanBackupProblem.notJson);
    }
    if (json is! Map<String, dynamic> || json['format'] != format) {
      throw const PlanBackupException(PlanBackupProblem.notTrakki);
    }
    final v = json['version'];
    if (v is! int || v < 1) invalidBackup('version');
    if (v < version) {
      throw const PlanBackupException(PlanBackupProblem.unsupportedOldVersion);
    }
    if (v > version) {
      throw const PlanBackupException(PlanBackupProblem.newerVersion);
    }

    final snapshot = backupJsonToSnapshot(json);
    final problems = validatePlanSnapshot(snapshot);
    if (problems.isNotEmpty) invalidBackup(problems.first);
    return snapshot;
  }

  static String _dateText(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
