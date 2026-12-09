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
