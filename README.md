# Trakki

Trakki helps interns plan their allowance, split it into budgets, record what they actually spend and save, and see how the whole internship went.

- Android first, also runs on web (Chrome) for development.
- All data stays on the device. No account, no backend.

## Requirements

- Flutter (stable channel) with Dart 3
- Chrome, for running on web
- Android SDK, for running on a phone or emulator

## Getting started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generate Drift database code
flutter run -d chrome                                     # or: flutter run (Android device)
```

## Database

Data is stored on the device with [Drift](https://drift.simonbinder.eu/), opened through `drift_flutter`. Generated code (`lib/data/app_database.g.dart`) is committed. Run `build_runner` again after changing `lib/data/tables/` or `lib/data/app_database.dart`.

### Web files

On web, Drift needs two files in `web/` that must match the installed package versions:

| File | Matches package | Currently |
|---|---|---|
| `web/sqlite3.wasm` | `sqlite3` | 3.9.3 |
| `web/drift_worker.js` | `drift` | 2.35.4 |

**After upgrading `drift` or `sqlite3`**, replace both files:

1. Find the resolved versions in `pubspec.lock` (`drift:` and `sqlite3:` entries).
2. Download `sqlite3.wasm` from the sqlite3 release with that version:
   `https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-<version>/sqlite3.wasm`
3. Download `drift_worker.js` from the drift release with that version:
   `https://github.com/simolus3/drift/releases/download/drift-<version>/drift_worker.js`
4. Overwrite the files in `web/`, update the table above, and run `flutter run -d chrome` to check that the app still opens its data.

In Chrome, Drift stores data in IndexedDB. The faster OPFS storage needs special server headers (COOP/COEP) that `flutter run` does not send. That is fine for development.

## Backup and reset

Settings has **Export backup**, **Import backup** and **Reset all data**.

- A backup is one JSON file (`trakki-backup-YYYY-MM-DD.json`) with the settings, every month and every entry. Money is in integer centavos and dates are `YYYY-MM-DD`, as in the database. The file has `"format": "trakki-backup"` and a `version` number (currently 1); see `lib/data/backup/backup_codec.dart`.
- Files are saved and opened with `file_picker`: a save dialog on Android, a download and a file picker on web. Nothing is uploaded anywhere.
- Importing checks every value first. An invalid file changes nothing, and a valid one replaces all data only after the user confirms.
- Reset deletes everything after a confirmation and returns to setup.

## Checks

```bash
flutter analyze
flutter test
```

## Project layout

```
lib/
  core/       theme, formatters, constants, shared widgets
  domain/     pure Dart models and the budget calculation engine
  data/       Drift database and repositories
  features/   setup, dashboard, months, month_detail, settings
test/
```

See `CLAUDE.md` for the budget rules and conventions, and `DESIGN.md` for the visual guidelines.
