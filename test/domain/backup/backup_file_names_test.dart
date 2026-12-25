import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/constants/app_info.dart';
import 'package:trakki/domain/backup/backup_file_names.dart';

void main() {
  test('file names carry the local date', () {
    // Midday UTC is Dec 18 in any common time zone.
    DateTime clock() => DateTime.utc(2026, 12, 18, 12);
    expect(BackupFileNames.backup(clock), 'trakki-backup-2026-12-18.json');
    expect(
      BackupFileNames.transactionsCsv(clock),
      'trakki-transactions-2026-12-18.csv',
    );
  });

  test('only our own exports count as leftovers', () {
    expect(BackupFileNames.isExport('trakki-backup-2026-12-18.json'), isTrue);
    expect(
      BackupFileNames.isExport('trakki-transactions-2026-12-18.csv'),
      isTrue,
    );
    expect(BackupFileNames.isExport('photo.jpg'), isFalse);
    expect(BackupFileNames.isExport('my-trakki-backup.json'), isFalse);
  });

  test('AppInfo.version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match?.group(1), AppInfo.version);
  });

  test('AppInfo.versionLabel shows the version and build in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*([^+\s]+)\+(\d+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(AppInfo.versionLabel, '${match!.group(1)} (${match.group(2)})');
  });
}
