import 'dart:convert';

import '../../core/utils/clock.dart';
import '../backup/backup_document.dart';
import '../backup/backup_file_names.dart';
import '../backup/backup_file_service.dart';
import '../backup/backup_store.dart';
import '../backup/transactions_csv.dart';

enum CsvExportResult {
  shared,
  dismissed,

  /// There are no transactions or transfers, so nothing was shared.
  empty,
}

/// Builds the transactions CSV and opens the share sheet for it.
class ExportTransactionsCsv {
  ExportTransactionsCsv({
    required this._reader,
    required this._files,
    required this._clock,
  });

  final BackupReader _reader;
  final BackupFileService _files;
  final Clock _clock;

  Future<CsvExportResult> call() async {
    // The backup read: one consistent read of transactions and category
    // names, with created_at to order same-day rows.
    final document = await _reader.readAll();
    if (document.transactions.isEmpty && document.transfers.isEmpty) {
      return CsvExportResult.empty;
    }
    final csv = TransactionsCsv.build(
      document.transactions,
      document.transfers,
      document.categories,
      document.accounts,
      document.incomeSources,
    );
    final outcome = await _files.share(
      fileName: BackupFileNames.transactionsCsv(_clock),
      bytes: utf8.encode(csv),
      mimeType: BackupFormat.csvMimeType,
    );
    return switch (outcome) {
      ShareOutcome.shared => CsvExportResult.shared,
      ShareOutcome.dismissed => CsvExportResult.dismissed,
    };
  }
}
