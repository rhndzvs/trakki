# CLAUDE.md

Guidance for AI coding assistants working in this repository. Read this file and `DESIGN.md` before making changes.

## Read first

- `PRD.md`: what Trakki is, who it's for, scope and non-goals
- `DESIGN.md`: visual and interaction rules
- `ARCHITECTURE.md`: how the code is structured (once it exists)

## Project

**Trakki** is a mobile app (Flutter, Android first) that helps interns plan their allowance, split it into budgets, record actual spending and savings, and review overall financial performance across an internship. It was first built for a six-month internship (Nov 3, 2026 to May 3, 2027), but must work for anyone: nothing about a specific user is hardcoded.

All data is stored on the device only. No backend, no login.

## Commands

```bash
flutter pub get                                   # install dependencies
dart run build_runner build --delete-conflicting-outputs   # generate Drift code
flutter analyze                                   # must pass with no issues
flutter test                                      # must pass
flutter run                                       # run on a connected device or emulator
```

Run `flutter analyze` and `flutter test` before saying any task is done.

## Stack

Flutter (stable) with Dart 3, `material_ui` (Material widgets; import `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`), `flutter_riverpod` (state), `go_router` (navigation), `drift` with `drift_flutter` (local DB on Android and web; SQLite comes bundled with `sqlite3` 3.x), `fl_chart` (charts), `intl` (formatting), `file_picker` (saving and opening backup files on Android and web).

## Architecture

```
lib/
  core/       theme, formatters, constants, shared widgets
  domain/     pure Dart models + calculation engine (NO Flutter imports)
  data/       Drift database, repositories
  features/   onboarding, setup, dashboard, months, month_detail, settings
test/
```

- All money and budget math lives in `lib/domain`. Widgets only display results and send user input back. Never calculate budgets inside a widget.
- Providers expose domain results, so every screen (including the dashboard) updates live when any input changes.
- Prefer small files and clear names. Comment only where the logic is not obvious.

### File conventions

- Each feature folder uses this layout:
  ```
  features/<feature>/
    presentation/   screens and widgets
    providers/      Riverpod providers for that feature
  ```
- Files use `snake_case.dart`, and each file holds one main class or concern, named after it (for example `month_detail_screen.dart`).
- Screens end in `_screen.dart` and shared widgets in `_card.dart`, `_field.dart` and so on. Reusable widgets used by more than one feature go in `core/widgets/`.
- Tests mirror the `lib/` structure (for example, `lib/domain/budget_calculator.dart` is tested in `test/domain/budget_calculator_test.dart`).
- Keep files under about 300 lines. Split them if they grow larger.
- Don't put business logic in `presentation/`, and don't import Flutter in `domain/`.
- Providers used by more than one feature live in `data/providers/`. Providers used by a single feature live in that feature's `providers/` folder.

## Domain rules (source of truth)

Defaults live in a settings model. Never hardcode them in UI code.

| Setting | Default |
|---|---|
| Internship start / end | Nov 3, 2026 / May 3, 2027 |
| Commute rate per onsite day | ₱220 |
| Max monthly commute budget | ₱1,760 |
| Default daily rate | empty until the user sets it |
| Default Savings / Wants / Family % | 30 / 20 / 30 |

**Months** are calendar months, with partial first and last months (Nov 3, 2026 to May 3, 2027 is 7 records). Default internship days = weekdays (Mon–Fri) inside the internship period for that month. If dates change, keep existing records; never silently delete user data.

**Per-month inputs (editable):** daily rate, internship days, onsite days, Savings %, Wants %, Family %. Percentages are adjustable independently for each month.

```
monthlyAllowance = dailyRate × internshipDays
commuteBudget    = min(maxCommuteBudget, monthlyAllowance)
actualCommute    = onsiteDays × commuteRatePerDay
distributable    = monthlyAllowance − commuteBudget      # commute is excluded from the % base
savingsBase      = distributable × savingsPct / 100
wantsBudget      = distributable × wantsPct / 100
familyBudget     = distributable × familyPct / 100
unallocated      = distributable − (savingsBase + wantsBudget + familyBudget)
savingsBudget    = savingsBase + max(0, unallocated)     # leftover goes to savings
remaining(cat)   = budget(cat) − actual(cat)
leftToSpend      = remaining(Wants) + remaining(Family)  # the month hero; Savings and commute never count
```

**Actuals:** Savings, Wants and Family Support are itemized entries (date, note, amount); a category's actual is the sum of its entries. Commute actual is always computed, never typed.

**Validation and warnings:**
- ERROR: `savingsPct + wantsPct + familyPct > 100`.
- WARNING: `actualCommute > commuteBudget` (includes more than 8 onsite days with the defaults).
- WARNING: Wants or Family actual above budget (red); above 90% of budget (amber).
- Savings is a goal. Exceeding its budget is good (green), falling short is shown neutrally.
- Reject negative or non-numeric input. Percentages must be 0 to 100.

**Months, alerts and quick-add:**
- Default month (Dashboard donut, quick-add): the current calendar month if it is inside the internship, otherwise the nearest internship month (the earlier one on a tie).
- Dashboard alert: over-allocation counts in any month; spending warnings only in the current month and later. Most urgent first: over-allocation, over budget, commute over budget, near limit; then the nearest month, with a later month before an earlier one at the same distance. A dismissal is saved on the device for that issue only and ends when its numbers change. Reset clears dismissals.
- Quick-add starts on the month on screen (a month detail page), otherwise the default month.

**Worked example (use in tests):** rate 500 × 20 days = 10,000 allowance; commute budget 1,760; distributable 8,240; Savings base 2,472, Wants 1,648, Family 2,472; unallocated 1,648, so savings budget 4,120. Onsite days 9 gives commute 1,980 and fires the warning. Percentages 50/30/30 fire the over-allocation error. Rate 50 × 10 days = 500 gives commute budget 500.

## Conventions

- Money: stored and calculated as **integer centavos** (`int`, ₱1.00 = 100). Convert to pesos only when formatting for display (`Formatters.currency`). Parse user input straight to centavos. Percentages allow up to 2 decimals and are converted to integer hundredths for math. Percentage splits round down to a whole centavo, so the splits never exceed `distributable` and any remainder falls into `unallocated` (so it goes to savings).
- Currency formatting is `₱1,760.00` (thousands separators, 2 decimals). Percentages show with `%`. Dates use one format everywhere (`Nov 3, 2026`).
- Editable fields and calculated fields must look different (see `DESIGN.md`).
- Add unit tests for every domain rule. Add widget tests for key flows.
- Do not add dependencies or features outside the current phase without asking.
- If a package API behaves unexpectedly, check its current documentation instead of guessing.

## Workflow

Work in phases and stop after each one for review:

0. Setup: scaffold, README, `.gitignore`, dependencies, theme, formatters
1. Domain engine with unit tests
2. Data layer: Drift schema, repositories, providers
3. Setup and Months screens
4. Month detail: inputs, live calculations, warnings, itemized entries
5. Dashboard: 5 KPI cards and 4 charts, all reactive
6. Polish: validation messages, empty states, accessibility, JSON backup, widget tests
7. UX refresh (see "Visual direction" and "Onboarding" in `DESIGN.md`):
   - 7a. Onboarding and step-by-step setup
   - 7b. Dashboard refresh: donut chart of the budget split, dismissible alert banner, larger hero numbers
   - 7c. Center "Add entry" button with a quick-add sheet
   - 7d. Month detail and settings polish

All phases (0 to 7d) are done. New work is maintenance unless a new phase is added here.

After each phase, run analyze and tests, summarize what changed, and suggest a commit message. Be honest about anything you could not verify.

## Commit messages

Format: `<type>: <description>`

- `<type>` is one of: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`.
- `<description>` is lowercase, imperative ("add", not "added"), with no trailing period, and 72 characters or fewer.
- Suggest exactly one commit message per phase or update, using the type that best describes the main change.

Example: `feat: add monthly budget calculation engine`