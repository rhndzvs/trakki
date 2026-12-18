import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Screens and use cases go through `BackupFileService`; only the real
/// implementation touches the platform packages (AGENTS.md, Screen rules).
void main() {
  test('only platform_backup_file_service.dart imports the file packages', () {
    const allowed = 'platform_backup_file_service.dart';
    final packages = ['share_plus', 'file_picker', 'path_provider'];
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) {
        continue;
      }
      final text = file.readAsStringSync();
      for (final package in packages) {
        if (text.contains("import 'package:$package/") &&
            !file.path.endsWith(allowed)) {
          offenders.add('${file.path}: $package');
        }
      }
    }
    expect(offenders, isEmpty);

    final service = File('lib/data/backup/$allowed').readAsStringSync();
    for (final package in packages) {
      expect(service, contains("import 'package:$package/"), reason: package);
    }
  });
}
