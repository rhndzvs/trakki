import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../backup/backup_document.dart';
import '../backup/backup_file_service.dart';
import '../backup/backup_parser.dart';
import '../backup/backup_store.dart';
import '../models/budget_period.dart';

/// What a valid backup holds, shown before anything is replaced.
class BackupPreview {
  const BackupPreview({
    required this.exportedAt,
    required this.appVersion,
    required this.transactions,
    required this.categories,
    required this.incomeSources,
    required this.accounts,
    required this.allocations,
    required this.periodIncome,
    required this.periodBudgets,
  });

  factory BackupPreview.of(BackupDocument d) => BackupPreview(
    exportedAt: d.exportedAt,
    appVersion: d.appVersion,
    transactions: d.transactions.length,
    categories: d.categories.length,
    incomeSources: d.incomeSources.length,
    accounts: d.accounts.length,
    allocations: d.allocations.length,
    periodIncome: d.periodIncome.length,
    periodBudgets: d.periodBudgets.length,
  );

  /// UTC.
  final DateTime exportedAt;
  final String appVersion;
  final int transactions;
  final int categories;
  final int incomeSources;
  final int accounts;
  final int allocations;
  final int periodIncome;
  final int periodBudgets;
}

sealed class RestorePick {
  const RestorePick();
}

/// A valid file, ready to restore.
final class RestorePicked extends RestorePick {
  RestorePicked(this.document) : preview = BackupPreview.of(document);

  final BackupDocument document;
  final BackupPreview preview;
}

/// The user closed the picker. Not an error.
final class RestoreCancelled extends RestorePick {
  const RestoreCancelled();
}

/// The file cannot be restored. Nothing was changed.
final class RestoreRefused extends RestorePick {
  const RestoreRefused(this.problem, [this.detail = '']);

  final BackupProblem problem;
  final String detail;
}

class RestoreDone {
  const RestoreDone({required this.periodPrepared});

  /// Whether today's period got its income rows and plan right away. When
  /// false the restore still stands; the period is set up when it opens.
  final bool periodPrepared;
}

/// Picks, checks, and restores a backup (ARCHITECTURE.md, Backup and
/// restore). Restoring replaces everything; it never merges.
class RestoreBackup {
  RestoreBackup({
    required this._files,
    required this._writer,
    required this._prepareCurrentPeriod,
    required this._clock,
    required this._currentSchemaVersion,
  });

  final BackupFileService _files;
  final BackupWriter _writer;

  /// `PreparePeriod` for the given key.
  final Future<void> Function(String periodKey) _prepareCurrentPeriod;
  final Clock _clock;
  final int _currentSchemaVersion;

  /// Opens the file picker and checks the file. Changes nothing.
  Future<RestorePick> pick() async {
    final String? text;
    try {
      text = await _files.pickText(maxBytes: BackupFormat.maxBytes);
    } on BackupFileTooLargeException catch (e) {
      return RestoreRefused(BackupProblem.tooLarge, '$e');
    } on FormatException catch (e) {
      // Not UTF-8 text, so it cannot be a backup.
      return RestoreRefused(BackupProblem.notTrakkiBackup, e.message);
    }
    if (text == null) {
      return const RestoreCancelled();
    }
    return check(text);
  }

  /// Checks [text] as a backup file. Changes nothing.
  RestorePick check(String text) => switch (BackupParser.parse(
    text,
    currentSchemaVersion: _currentSchemaVersion,
    today: DateOnly.today(_clock),
  )) {
    BackupValid(:final document) => RestorePicked(document),
    BackupInvalid(:final problem, :final detail) => RestoreRefused(
      problem,
      detail,
    ),
  };

  /// Replaces all data with [document] in one transaction, then sets up
  /// today's period outside it, so a failure there never undoes the
  /// restore.
  Future<RestoreDone> restore(BackupDocument document) async {
    await _writer.replaceAll(document);
    try {
      final key = BudgetPeriod.containing(
        DateOnly.today(_clock),
        document.settings.periodStartDay,
      ).key;
      await _prepareCurrentPeriod(key);
      return const RestoreDone(periodPrepared: true);
    } on Object {
      return const RestoreDone(periodPrepared: false);
    }
  }
}
