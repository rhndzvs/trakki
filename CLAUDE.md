# CLAUDE.md

Guidance for AI coding assistants working in this repository.

## Read first

Read these before making changes:

- `PRD.md`: what Trakki is, who it's for, scope, non-goals and presets
- `DESIGN.md`: visual and interaction rules
- `ARCHITECTURE.md`: layers, data model, key decisions and the phase plan

This file holds the rules for the code: formulas, conventions and workflow.

## Project

**Trakki** is a mobile app (Flutter, Android first) that helps people plan an allowance or income, split it into budgets, record actual spending and savings, and review how they are doing over time. It started as an internship allowance tracker and is becoming a general allowance and savings planner. Nothing about a specific user is hardcoded.

All data is stored on the device only. No backend, no login (accounts and sync are Stage 2, see `PRD.md`).

**Current state:** Stage 1 is in progress (see the phase table in `ARCHITECTURE.md`). Since Phase 3b, the app runs on the plan model, with the Intern preset's four categories; the preset picker, category editor and fixed monthly income come in later phases. The rules below describe the Stage 1 target. If code and rules disagree outside the current phase, ask before changing the code.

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

Flutter (stable) with Dart 3, `material_ui` (Material widgets; import `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`), `flutter_riverpod` (state), `go_router` (navigation), `drift` with `drift_flutter` (local DB on Android and web; SQLite comes bundled with `sqlite3` 3.x), `fl_chart` (charts), `intl` (formatting), `file_picker` (saving and opening backup files on Android and web). Ids come from Trakki's own UUID v4 generator (`Random.secure()`), not a package.

## Architecture

```
lib/
  core/       theme, formatters, messages, router, shared widgets
  domain/     pure Dart models + calculation engine (NO Flutter imports)
  data/       Drift database, repositories, backup, id generator
  features/   onboarding, setup, dashboard, months, month_detail, categories, settings
test/
```

See `ARCHITECTURE.md` for the data model and how the layers fit together.

- All money and budget math lives in `lib/domain`. Widgets only display results and send user input back. Never calculate budgets inside a widget.
- Providers expose domain results, so every screen (including the dashboard) updates live when any input changes.
- Storage stays behind the repository classes in `lib/data/repositories`. Nothing outside `lib/data` touches Drift.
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

### Plan

A plan has a name (1 to 40 characters, trimmed), a start date, an optional end date, an income mode and default income values. There is one active plan. Defaults for new plans come from the presets in `lib/domain/plan/presets.dart` (contents in `PRD.md`). Never hardcode defaults in UI code. Presets that use "today" get it from the injected clock.

**Income modes:**

- `fixedMonthly`: a fixed amount per month. A partial first or last month gets the **full** amount by default; the user can edit it for that month.
- `dailyRate`: daily rate × workdays (the original behavior). Default workdays = weekdays (Mon–Fri) inside the plan for that month.

The mode is stored on each month. Changing the plan's mode applies to the current month and later months only; past months keep theirs.

### Months

- Calendar months, clipped to the plan's start and end dates (so the first and last months may be partial).
- With an end date: every month from the start month to the end month exists, including future ones.
- Without an end date: months run from the start month to the later of the start month and the current month. On launch and when the date changes, missing months are created (backfilled) from the defaults.
- If dates change, keep existing records and flag months now outside the plan. Never silently delete user data.

### Categories

Each category has a name, a color token, an icon token, a position and one **kind**:

| Kind | Budget | Actual | Example |
|---|---|---|---|
| `savings` | percentage, plus any remainder | sum of entries | Savings |
| `percent` | percentage of `distributable` | sum of entries | Wants, Food |
| `fixedAmount` | a set amount, off the top | sum of entries | Rent & Bills |
| `perDay` | its monthly cap, off the top | days × rate (computed, never typed) | Commute |

- A plan has 2 to 8 active categories, exactly one of them `savings`.
- Names are 1 to 24 characters, trimmed, unique in the plan (case-insensitive). Savings can be renamed and recolored.
- Colors are unique among active categories. Colors and icons come from the sets in `DESIGN.md` and are stored as tokens.
- The kind can't change after creation. Savings can't be removed.
- Rename, color and icon changes apply to every month.
- A `perDay` category's rate and cap belong to the category and apply to every month (as the original commute settings did). A `perDay` category must have both a daily rate and a monthly cap: setup and the category editor ask "Set a daily rate" and "Set a monthly cap" and never save either as ₱0 silently. A `fixedAmount` category must have an amount ("Enter an amount"). A saved category is never missing these.
- **Adding** a category adds it from the current month onward. Past months don't get it, so their history doesn't change.
- **Removing** a category that has entries archives it from the current month onward: past months keep showing it. If the current month or a later one already has entries in it, it is archived from the month after the last such month instead, so no entry disappears from its month. It counts toward the 8-category limit until the month it leaves. A category with no entries is soft-deleted.

### Per-month inputs (editable)

Income (monthly amount, or daily rate and workdays); for each `savings`/`percent` category its percentage; for each `fixedAmount` category its amount (defaults to the category's amount); for each `perDay` category its days. New months start from the plan's and categories' defaults.

### Formulas

```
income          = fixedMonthly: monthlyIncome ?? 0
                  dailyRate:    (dailyRate ?? 0) × workdays
fixedTotal      = Σ amount(c)                        for c of kind fixedAmount
available       = income − fixedTotal
for c of kind perDay, in category order:             # a cap is a ceiling, not a commitment
  budget(c)     = min(monthlyCap(c), max(0, available))
  available     = available − budget(c)
  actual(c)     = days(c) × ratePerDay(c)
distributable   = max(0, available)                  # the base for every percentage
pctBudget(c)    = distributable × pct(c) / 100       for c of kind savings or percent
unallocated     = distributable − Σ pctBudget
budget(Savings) = pctBudget(Savings) + max(0, unallocated)   # leftover goes to savings
actual(c)       = Σ entries(c)                       for every kind except perDay
remaining(c)    = budget(c) − actual(c)
leftToSpend     = Σ remaining(c) for c of kind percent      # the month hero
```

Savings, `fixedAmount` and `perDay` never count toward `leftToSpend`.

### Validation and warnings

| Issue | Severity | When |
|---|---|---|
| Over-allocated | ERROR | Σ percentages (Savings included) > 100 |
| Fixed costs too high | ERROR | `fixedTotal > income`, only when income has been set (a typed ₱0 counts as set) |
| Over budget | WARNING | actual > budget, for `percent` and `fixedAmount` (red) |
| Cap exceeded | WARNING | `perDay` actual > budget |
| Near limit | WARNING | `percent` only, actual above 90% of budget (amber) |

- While income is not set, the month shows "Add income" instead of the fixed-costs error.
- Savings is a goal. Exceeding its budget is good (green), falling short is shown neutrally.
- Reject negative or non-numeric input. Percentages must be 0 to 100. Days must be 0 to the days in the month.

### Months, alerts, quick-add and dashboard

- **Default month** (Dashboard donut, quick-add): the current calendar month if it is inside the plan, otherwise the nearest plan month (the earlier one on a tie).
- **Dashboard alert:** errors count in any month; spending warnings only in the current month and later. Most urgent first: over-allocated and fixed costs too high, then over budget, cap exceeded, near limit; then the nearest month, with a later month before an earlier one at the same distance. A dismissal is saved on the device for that issue only (keyed by month, issue, category id and its numbers) and ends when its numbers change. Reset clears dismissals.
- **Quick-add** starts on the month on screen (a month detail page), otherwise the default month, and on the last used category.
- **Dashboard range:** the whole plan when it has an end date, otherwise the last 6 months up to the current month (up to the start month while the plan has not started yet). "The whole plan" includes months kept outside the dates after a date change, so the totals match the Months screen. The range is always labeled. Totals and the By category list include categories archived during the range.

### Worked examples (use in tests)

**1. Intern preset** (Commute `perDay` ₱220 a day, cap ₱1,760; Savings 30%, Wants 20%, Family Support 30%). Rate 500 × 20 days = 10,000 income; commute budget 1,760; distributable 8,240; Savings base 2,472, Wants 1,648, Family 2,472; unallocated 1,648, so savings budget 4,120. Onsite days 9 gives commute 1,980 and fires the cap warning. Percentages 50/30/30 fire the over-allocation error. Rate 50 × 10 days = 500 gives commute budget 500. These must match the internship-only calculator exactly (frozen copy in `test/domain/legacy_calculator.dart`). Plan dates for this example: Nov 3, 2026 to May 3, 2027, which gives 7 months.

**2. Fixed income with fixed and per-day costs.** Income ₱20,000 a month. Rent & Bills `fixedAmount` 6,000. Commute `perDay` ₱100 a day, cap 2,000. Food 30%, Family 15%, Wants 15%, Savings 20%. Fixed total 6,000; available 14,000; commute budget 2,000; distributable 12,000; Food 3,600, Family 1,800, Wants 1,800, Savings base 2,400; unallocated 2,400, so savings budget 4,800. All budgets add up to 20,000. Left to spend with no entries: 7,200. Commute 18 days = 1,800 (fine); 21 days = 2,100 fires the cap warning.

**3. Cap clamps.** Same plan, income ₱7,000: available 1,000, so commute budget 1,000; distributable 0; every percentage budget and Savings are 0. No error.

**4. Fixed costs too high.** Same plan, income ₱5,000: fires the fixed-costs error; commute budget 0, distributable 0. With income not set: no error, the month shows "Add income".

## Conventions

- Money: stored and calculated as **integer centavos** (`int`, ₱1.00 = 100). Convert to pesos only when formatting for display (`Formatters.currency`). Parse user input straight to centavos.
- Percentages allow up to 2 decimals and are stored and calculated as integer hundredths of a percent (`3000` = 30%). Percentage budgets round down to a whole centavo, so they never exceed `distributable` and any remainder falls into `unallocated` (so it goes to Savings).
- Currency formatting is `₱1,760.00` (thousands separators, 2 decimals). Percentages show with `%`. Dates use one format everywhere (`Nov 3, 2026`).
- Ids are UUID v4 strings from the injected `IdGenerator`. Timestamps are UTC epoch milliseconds from the injected `Clock`. Never call `DateTime.now()` or create ids in widgets.
- Every plan, category, month, month-category input and entry has `id`, `createdAt`, `updatedAt` and `deletedAt`. Every write sets `updatedAt`. Deleting sets `deletedAt`; nothing is hard-deleted except "Reset all data". Every read filters out deleted rows.
- Editable fields and calculated fields must look different (see `DESIGN.md`).
- Add unit tests for every domain rule. Add widget tests for key flows.
- Do not add dependencies or features outside the current phase without asking.
- If a package API behaves unexpectedly, check its current documentation instead of guessing.

## Workflow

Work in phases and stop after each one for review. After each phase, run analyze and tests, summarize what changed, and suggest a commit message. Be honest about anything you could not verify.

- Internship-era phases 0 to 7d are done.
- Stage 1 phases are listed, with status and commit messages, in `ARCHITECTURE.md`. Update a phase's status there when it is done.

## Commit messages

Format: `<type>: <description>`

- `<type>` is one of: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`.
- `<description>` is lowercase, imperative ("add", not "added"), with no trailing period, and 72 characters or fewer.
- Suggest exactly one commit message per phase or update, using the type that best describes the main change.

Example: `feat: add monthly budget calculation engine`
