# Trakki

Trakki helps interns plan their allowance across an internship: split each month's allowance into budgets, record what they actually spend and save, and see how the whole internship is going.

- Android first; also runs on web (Chrome).
- All data stays on the device. No account, no backend, nothing uploaded.

## Features

- **Onboarding:** a three-slide intro, then a step-by-step setup (internship dates, daily rate, commute, budget split, review). Settings can replay the intro.
- **Months:** one record per calendar month of the internship, including partial first and last months. Each month has its own daily rate, internship days, onsite days and Savings / Wants / Family Support split.
- **Budgets:** the allowance (rate × days) pays for commute first (₱220 per onsite day, up to ₱1,760 a month by default); the rest is split by percentage, and any unsplit amount goes to Savings.
- **Month detail:** a "Left to spend" hero, live calculations, progress bars, warnings with a next step, and itemized entries for Savings, Wants and Family Support.
- **Quick add:** a center "Add entry" button on every tab opens a sheet to pick the category, month, amount, note and date.
- **Dashboard:** the total allowance, category totals, a donut of one month's budget split, four charts across the internship, and a dismissible alert for the most urgent issue.
- **Validation:** plain-language messages under each field. Negative amounts, invalid numbers and splits over 100% are never saved.
- **Backup and reset:** export to and import from a JSON file, or delete everything and start over.

The budget rules, with a worked example, are in [`CLAUDE.md`](CLAUDE.md); the visual guidelines are in [`DESIGN.md`](DESIGN.md).

## Stack

Flutter (stable) with Dart 3 · `material_ui` · `flutter_riverpod` (state) · `go_router` (navigation) · `drift` with `drift_flutter` (on-device SQLite) · `fl_chart` (charts) · `intl` (formatting) · `file_picker` (backup files). Font: Plus Jakarta Sans, bundled.

## Run it

Requirements: Flutter (stable), plus Chrome for web or the Android SDK for a phone or emulator.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # only after changing the database tables
flutter run -d chrome                                     # or: flutter run   (Android device)
```

The generated Drift code (`lib/data/app_database.g.dart`) is committed, so `build_runner` is only needed after changing `lib/data/tables/` or `lib/data/app_database.dart`.

## Tests

```bash
flutter analyze   # must report no issues
flutter test      # unit tests for every budget rule, widget tests for the key flows
```

## Backup and reset

Settings → Data has **Export backup**, **Import backup** and **Reset all data**.

- **Export** saves one JSON file, `trakki-backup-YYYY-MM-DD.json`, with the settings, every month and every entry. Money is in integer centavos and dates are `YYYY-MM-DD`. The file has `"format": "trakki-backup"` and a `version` (currently 1); see `lib/data/backup/backup_codec.dart`.
- Files are saved and opened with `file_picker`: a save dialog on Android, a download and a file picker on web.
- **Import** checks every value first. An invalid file changes nothing. A valid one replaces all data only after you confirm, and the confirmation says how many months and entries will be replaced.
- **Reset** asks first, then deletes the settings, months, entries and dismissed alerts, and opens setup (the intro is not shown again).

## Web files

On web, Drift needs two files in `web/` that must match the installed package versions:

| File | Matches package | Currently |
|---|---|---|
| `web/sqlite3.wasm` | `sqlite3` | 3.9.3 |
| `web/drift_worker.js` | `drift` | 2.35.4 |

After upgrading `drift` or `sqlite3`, replace both:

1. Find the resolved versions in `pubspec.lock` (`drift:` and `sqlite3:`).
2. Download `https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-<version>/sqlite3.wasm`.
3. Download `https://github.com/simolus3/drift/releases/download/drift-<version>/drift_worker.js`.
4. Overwrite the files in `web/`, update the table above, and run `flutter run -d chrome` to check that the app still opens its data.

In Chrome, data is stored in IndexedDB. (The faster OPFS storage needs COOP/COEP headers that `flutter run` does not send; that is fine for development.)

## Project layout

```
lib/
  core/       theme, formatters, messages, router, shared widgets
  domain/     pure Dart models and the budget engine (no Flutter imports)
  data/       Drift database, repositories, shared providers, backup
  features/   onboarding, setup, dashboard, months, month_detail, settings
test/         mirrors lib/
```
