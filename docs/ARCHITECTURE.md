# Trakki: Architecture

Status: Draft v1
Related docs: PRD.md, DESIGN.md, AGENTS.md

---

## 1. Principles

1. **Local-first.** The app works fully offline. The device database is the source of truth in v1.
2. **Money is an integer.** Amounts are stored as centavos (minor units). Never `double`.
3. **Totals are derived.** Category totals, remaining balances, and dashboard numbers are calculated from transactions and allocations. Never stored.
4. **Sync-ready from day one.** Every record has a UUID, timestamps, and a soft-delete flag, so cloud sync can be added without rewriting the data model.
5. **Logic lives outside the UI.** Calculations are pure Dart classes with unit tests. Widgets only display results.
6. **Reusable UI first.** Shared widgets live in one place and every screen builds from them.

## 2. Tech stack

| Area | Choice | Notes |
|---|---|---|
| Framework | Flutter (Dart), latest stable | Android first, iOS later from the same code |
| Material widgets | `material_ui` | Flutter 3.47+ moved Material out of the SDK. Import `package:material_ui/material_ui.dart`, never the deprecated `package:flutter/material.dart`. go_router routes use `pageBuilder` with a `material_ui` `MaterialPage`, because go_router only detects the old MaterialApp. |
| State management | Riverpod (`flutter_riverpod`) | Use `Notifier` and `AsyncNotifier`. No code generation for Riverpod. |
| Navigation | `go_router` | `ShellRoute` for the bottom navigation |
| Local database | Drift on SQLite (`drift`, `drift_flutter`) | Typed queries, migrations |
| Charts | `fl_chart` | Bar, line, and stacked charts |
| Icons | `phosphor_flutter` | Used for its bundled fonts only. Its Dart classes do not compile on Flutter 3.50, so icons go through `AppIcons` (see DESIGN.md section 7) |
| Fonts | Plus Jakarta Sans, bundled as assets | Bundled so it works offline. Do not use runtime font downloading. |
| Models | `freezed` for immutable models | Optional. Plain immutable classes are fine for small models. |
| IDs | `uuid` (v4) | |
| Formatting | `intl` | Currency and date formatting |
| Sharing files | `share_plus` 13.3.1 | Opens the Android share sheet for a backup or CSV file (see 16) |
| Picking files | `file_picker` 13.4.1 | Picks a backup to restore with the system document picker. `file_selector` 1.1.0 was tried first and dropped: its release build fails on Flutter 3.50 (Android lint crashes in `file_selector_android`) |
| Cache folder | `path_provider` 2.1.6 | Where export files are written (the app cache). Already came in through drift_flutter |
| Tests | `flutter_test`, `mocktail` | |
| Later: backend | Supabase (Postgres, Auth, RLS) | Not in v1.0 |
| Later: auth | Google and email sign-in via Supabase | Guest stays the default |

Pin exact versions in `pubspec.yaml` at project start. Do not use `any`.

## 3. Layers

```
Presentation  (screens, widgets, Riverpod notifiers)
      |
Domain        (models, repository interfaces, calculators)   <- pure Dart, no Flutter imports
      |
Data          (Drift database, DAOs, repository implementations)
```

Rules:

- Presentation talks to repositories through their interfaces, and to calculators for numbers.
- Domain imports nothing from Flutter, Drift, or Riverpod.
- Data implements the domain interfaces. Nothing outside `data/` imports Drift.
- A future `SyncedRepository` swaps in behind the same interfaces. Screens do not change.

## 4. Folder structure

```
lib/
  main.dart
  app/
    app.dart                  # MaterialApp.router, theme wiring
    router.dart               # go_router config
    theme/
      app_colors.dart         # color tokens, light (AppColors) and dark (AppDarkColors)
      app_palette.dart        # AppPalette, one theme's colors, and how widgets read them: context.colors, context.textStyles
      app_text_styles.dart    # type scale
      app_spacing.dart        # spacing and radius tokens
      app_elevation.dart      # surface levels and the pressed overlay's strength
      app_gradients.dart      # the app's only gradient, on Home's Balance card
      app_motion.dart         # animation duration and curve, and the tour, "all set" (AppCheerMotion), and splash (AppSplashMotion) timelines
      app_system_bars.dart    # status and navigation bar style (edge to edge)
      app_night_mode.dart     # tells Android 12+ the chosen theme, for its own splash (see 14)
      app_theme.dart          # builds the light and dark ThemeData from the two palettes
  core/
    money/
      money.dart              # Money value type (int centavos)
      money_formatter.dart
      money_parser.dart       # typed text to Money, integer math only
      currencies.dart         # the fixed currency list (code, symbol, name, emoji flag)
    utils/                    # clock.dart (injectable clock), date_only.dart, date_formatter.dart (the one date format), percent_parser.dart (typed percent to basis points, integer math), extensions
    constants/                # app_info.dart (AppInfo.version, kept equal to pubspec.yaml by a test, and versionLabel, the same number as Settings shows it)
  domain/
    backup/                   # backup format (backup_document.dart), parser and validator (backup_parser.dart),
                              # upgrade steps (backup_upgrades.dart), unit_cost_conversion.dart (old rate × quantity
                              # costs into expenses, see 7, Migrations), transactions_csv.dart, file names, and the
                              # BackupReader, BackupWriter, and BackupFileService interfaces (see 16)
    models/                   # Category, IncomeSource, Allocation, Transaction, BudgetPeriod...
    repositories/             # abstract interfaces
    calculators/              # pure calculation logic, including period_categories.dart (which categories a period shows, see 9)
                              # getting_started.dart (which first steps are done, see 9), account_balances.dart,
                              # payday_schedule.dart (which paydays are open, see 9), last_used_account.dart, transfer_preview.dart, and balance.dart (see 9), budget_alerts.dart (the Notifications list, see 9),
                              # week_spending.dart (spending by day this week, see 9),
                              # and greeting.dart (Home's greeting for a local time)
    validators/               # pure input validators (see 11)
    templates/                # starter template definitions and the TemplateApplier interface
    usecases/                 # multi-repository actions: account_actions.dart, category_actions.dart, change_start_day.dart, create_backup.dart, export_transactions_csv.dart, finish_onboarding.dart, income_actions.dart, payday_actions.dart, prepare_period.dart, restore_backup.dart, save_allocation.dart, transaction_actions.dart, transfer_actions.dart
  data/
    backup/                   # backup_exporter.dart (BackupReader), backup_restorer.dart (BackupWriter, the one hard delete),
                              # platform_backup_file_service.dart (the only file that imports share_plus, file_picker, path_provider)
    database/
      app_database.dart       # Drift database
      tables/                 # no DAOs: repositories query the database directly
    repositories/             # implementations of domain interfaces
    seed/                     # local_template_applier.dart (applies a template in one transaction)
    drift_transaction_runner.dart  # implements the domain TransactionRunner
    providers.dart            # Riverpod providers for the database, repositories (typed to domain interfaces), use cases, the settings stream,
                              # the backup services, and dataEpochProvider (see 10)
  shared/
    widgets/                  # REUSABLE UI COMPONENTS (see 5)
  features/
    shell/                    # startup screen, bottom-navigation shell, tab list, and the viewed period
                              # shared by Budget and Activity (providers/period_providers.dart, widgets/period_header.dart)
    splash/                   # the splash, above the router (see 10): widgets splash_gate.dart (plays it once),
                              # splash_scene.dart (one moment of the splash), splash_images.dart (loads and frees the pictures)
    backup/                   # used by Settings: providers/backup_flow_provider.dart (busy and error
                              # state), widgets/restore_preview_sheet.dart, backup_messages.dart (every line of copy)
    onboarding/               # presentation/providers: onboarding_controller.dart (steps and the intro tour page,
                              # never saved), setup_celebration_provider.dart (see 10); screens: onboarding_screen,
                              # all_set_screen (/all-set), with widgets/all_set/ (cheer_pose (time to pose),
                              # cheer_guide (the mascot's layers), confetti); widgets: the six setup steps (name_step, currency_step, start_day_step,
                              # template_step, accounts_step, income_step), setup_account_sheet.dart (one account of
                              # accounts_step), start_day_grid.dart and budget_month_preview.dart
                              # (the two parts of start_day_step), template_split_bar.dart (the bar on
                              # template_step's cards), setup_progress.dart ("Step 1 of 6"),
                              # onboarding_actions.dart (the pinned buttons), and tour/
                              # (intro_tour, tour_page, tour_controls, tour_playback (the one clock per page, stops at its end),
                              # tour_setup_fade (the fade from "Get started" into step 1),
                              # tour_steps (time to whole steps, integer money), tour_demo_data, tour_demo_frame,
                              # tour_category_row, welcome_demo, plan_demo, track_demo, speech_bubble, and the mascot:
                              # tour_guide, tour_guide_peek, tour_guide_pose (time to pose), tour_guide_images)
    accounts/                 # accounts_screen (/overview/accounts), account_sheet, transfer_sheet, account_amount (an amount
                              # with its below-zero icon), providers/account_providers.dart (accountsViewProvider, see 10)
    income/                   # payday_card (Home's cards), providers/payday_providers.dart (paydayViewProvider, see 10)
    budget/
    transactions/             # the Activity tab (activity_screen, activity_list, activity_filter_bar, transfer_tile), transaction_sheet, and pay_sheet (received pay)
    dashboard/                # the Home and Insights tabs, which share one provider. Home's code keeps its first names:
                              # overview_screen, AppTab.overview, /overview; insights_screen (/insights);
                              # profile_screen (/overview/profile), notifications_screen (/overview/notifications);
                              # Home's widgets: home_header (date, greeting, profile circle, and bell),
                              # getting_started_card, balance_card, where_it_went_card (category totals and shares),
                              # recent_card (the 3 latest transactions);
                              # Insights' widgets: week_card, range_chips, custom_range_sheet,
                              # kpi_grid (Planned income, Spent, Saved), insights_charts; and notification_tile
    settings/                 # settings_screen, income_sources_screen (/settings/income), income_source_sheet,
                              # categories_screen (/settings/categories), category_sheet, currency_sheet,
                              # start_day_sheet, appearance_section (System, Light, Dark),
                              # data_section (the Data group), providers/settings_providers.dart,
                              # providers/income_source_providers.dart
      # each feature has:
      #   presentation/screens/
      #   presentation/widgets/     (feature-only widgets)
      #   presentation/providers/
test/
  core/
  domain/calculators/
  domain/backup/              # parser rules, CSV, file names; backup_fixtures.dart builds valid files to break
  shared/widgets/
  data/backup/                # round trip, replace, all or nothing, refusals, 5,000-row timing, package import guard
  data/database/              # schema_test.dart, one migration test per version (migration_v1_to_v2_test.dart to migration_v6_to_v7_test.dart) on
                              # migration_harness.dart; generated/ holds drift_dev's schema helpers (see 7, Migrations)
  fixtures/v1/ to v6/         # a database, its backup, and its screen numbers, all written by the app of that schema version. Never regenerate them
  features/
  support/                    # app_test_cleanup.dart: widget-test tear-downs (AGENTS.md, Testing);
                              # app_fonts.dart: loads the real app font, for tests that check what fits;
                              # fake_backup_file_service.dart: records shares, returns a chosen file text;
                              # intern_template.dart: the PRD 6.5 reference plan, which the app does not offer;
                              # screen_numbers.dart: every Budget and Home number as text
drift_schemas/                # one saved schema dump per shipped schema version
assets/
  brand/                      # logo pictures for the splash (DESIGN.md section 7)
  fonts/                      # Plus Jakarta Sans
  images/
```

## 5. Reusable components

This is the rule for reusable UI. It is repeated in AGENTS.md so the AI follows it.

**Where they live:** `lib/shared/widgets/`, grouped by purpose:

```
shared/widgets/
  buttons/       app_button.dart, app_icon_button.dart
  cards/         app_card.dart, choice_tile.dart, currency_tile.dart, kpi_card.dart, chart_card.dart
  charts/        chart_series.dart, chart_style.dart (ChartStyle, ChartScale),
                 app_bar_chart.dart, app_line_chart.dart, chart_legend.dart
  inputs/        app_text_field.dart, profile_name_field.dart, amount_field.dart, percent_field.dart,
                 amount_input_formatter.dart (commas while typing, on the text only), account_picker.dart,
                 account_fields.dart, payday_fields.dart,
                 calculated_field.dart, count_field.dart, date_field.dart,
                 app_segmented_control.dart, app_switch_tile.dart
  display/       app_icon.dart, app_icons.dart, money_text.dart,
                 section_header.dart, category_tile.dart,
                 transaction_tile.dart, entry_row.dart, app_progress_bar.dart,
                 status_chip.dart, status_style.dart, profile_avatar.dart
  feedback/      warning_banner.dart, empty_state.dart, app_snackbar.dart
  navigation/    month_switcher.dart, app_bottom_sheet.dart, app_scaffold.dart,
                 app_page_indicator.dart
```

**Rules:**

1. Before building any UI, check `shared/widgets/` and the component list in DESIGN.md.
2. Do not use raw `Card`, `ElevatedButton`, `TextField`, or `Text` for money in feature code. Use the `App*` wrappers and `MoneyText`.
3. If a widget is used in two or more features, move it into `shared/widgets/`.
4. Shared widgets take data and callbacks through constructor parameters. They never read providers or the database.
5. Shared widgets use theme tokens only. No hardcoded colors, sizes, or text styles.
6. A widget used by one feature only stays in that feature's `presentation/widgets/`.
7. Every new shared widget gets added to the component list in DESIGN.md and gets a basic widget test.

## 6. Money

```dart
// core/money/money.dart
class Money {
  final int minor;            // centavos. 150000 = 1,500.00
  const Money(this.minor);
  Money operator +(Money o) => Money(minor + o.minor);
  Money operator -(Money o) => Money(minor - o.minor);
  Money times(int n) => Money(minor * n);
  Money percent(int basisPoints) {         // 3000 = 30.00%
    final p = minor * basisPoints;          // integer math only, no double
    return p >= 0 ? Money((p + 5000) ~/ 10000)
                  : Money(-((-p + 5000) ~/ 10000));
  }
}
```

- Percentages are stored as **basis points** (integers). 30% is `3000`.
- Rounding: round half up to the nearest centavo, once per allocation. Negative amounts round half away from zero. The rounding uses integer math only, never `double`.
- Because each allocation is rounded on its own, the sum of allocations can differ from a total by a centavo. The Unallocated line absorbs the difference.
- Formatting happens only in `MoneyFormatter` and `MoneyText`. `MoneyFormatter.compact` gives short chart-axis text ("₱15k") with integer math. `MoneyFormatter.grouped` gives the text inside an amount field ("1,760.00", no symbol). `MoneyFormatter.prefixFor` is the one place that decides what goes before the digits: the symbol, plus a non-breaking space when it ends in a letter ("AED 1,760.00").
- **One narrow exception to "no double":** fl_chart positions bars and points with `double`, so `ChartScale` in `lib/shared/widgets/charts/chart_style.dart` turns centavos into `double` (`plotY`, `maxY`, `interval`) for plot positions and axis scaling only. No displayed amount ever comes from that double: axis labels are formatted from a `Money` tick (`tickAt`) and tooltips from the original `Money`. Nowhere else may money become a `double`.
- v1 assumes currencies with two decimal places. The list is `Currencies.all`. Only the code is stored, so adding a currency needs no schema or backup format change. Never remove one or change its code: saved settings and backups use it. An older app refuses a backup whose currency it does not know, so update the app before restoring.

## 7. Data model

Every table has these base columns:

| Column | Type | Notes |
|---|---|---|
| `id` | text (UUID v4) | Primary key, generated on the client |
| `created_at` | datetime (UTC) | |
| `updated_at` | datetime (UTC) | Set on every write |
| `deleted_at` | datetime, nullable | Soft delete. Normal queries filter `deleted_at IS NULL`. The only hard delete is a backup restore, which replaces every row (see 16). |

**Every list has a total order, ending in `id`.** Each query that returns a list (and each in-memory sort of one) orders by its meaningful columns first (`sort_order`, `period_key`, `occurred_on`, `created_at`, and so on) and then by `id` as the last tiebreaker, so two rows never tie. Orders use only stored values, never insertion order (SQLite returns ties in rowid order), so a restored backup, which keeps every `id` and `created_at`, lists everything in the same order as the original phone (see 16). Categories everywhere use `compareCategories` (`domain/models/category_order.dart`): `sort_order`, then name, then `id`. Single-row lookups by id and one-value queries (an earliest key or date) need no tiebreaker.

The base columns live in one Drift mixin (`BaseColumns`). Timestamps are written in UTC and stored as ISO-8601 text. Generated row classes use a `Row` suffix (`TransactionRow`, `CategoryRow`) so they never clash with domain models or Drift's own `Transaction`. Database CHECK constraints back up the main rules: `amount_minor > 0` on transactions and `period_start_day BETWEEN 1 AND 28` on settings.

### Tables

**app_settings** (single live row, still with a UUID `id`, created with defaults on first read)

| Column | Type | Notes |
|---|---|---|
| currency_code | text | Default `PHP` |
| period_start_day | int | 1 to 28, default 1 |
| onboarding_done | bool | |
| profile_name | text, nullable | Added in schema 2. What Home calls the user: trimmed, at most 15 characters when typed. Older and restored names can have up to 30. Null means no name, never an empty text |
| theme_mode | text, not null | Added in schema 3. The Appearance choice: `system` (default), `light`, or `dark` (`AppThemeMode`) |

**income_sources**

| Column | Type | Notes |
|---|---|---|
| name | text | |
| pay_model | text | `fixed` or `per_day` |
| amount_minor | int | Fixed amount per period, or daily rate for `per_day`. Only the default for a source's first row |
| archived | bool | |
| starts_in_period | text, not null | The first period (`YYYY-MM`) the source earns in |
| ends_in_period | text, nullable, CHECK `IS NULL OR >= starts_in_period` | The last period it earns in, set when it is archived. Null while active |
| payday_first, payday_second | int, nullable | Added in schema 7, like the two below. Days 1 to 31 (`Paydays`), the earlier one first. Both null: no set date |
| account_id | text, nullable | FK. "Goes to" |
| paydays_from | text `YYYY-MM-DD`, nullable | The first payday the app may ask about: the day the paydays were set or changed, or the source was restored. Setup (`FinishOnboarding`) saves the day after instead, because the amounts typed there already include that day's pay |

A source earns only from `starts_in_period` through `ends_in_period` (or with no end while it is active). Keys are zero-padded `YYYY-MM`, so comparing the text compares the months (`"2026-09" < "2026-11"`); `BudgetPeriod.monthsBetween` and `nextKey` do month math on keys. The pay model never changes after a source is created.

**period_income** (each income source's pay in each period: a snapshot)

| Column | Type | Notes |
|---|---|---|
| period_key | text | `YYYY-MM`, see 8 |
| income_source_id | text | FK |
| amount_minor | int, not null, CHECK `>= 0` | This period's pay: the fixed amount, or the daily rate for `per_day`. An input the user can edit, not a stored total. |
| units | int, nullable | Number of workdays for `per_day`. Null for `fixed`, or not entered yet. |
| paydays | int, nullable | Added in schema 7. How many times a fixed amount is paid in this period, 1 or 2 (`PeriodIncome.timesPaid`). Null means once |

`paydays` is a snapshot like the amount, and the two always come from the same earlier period or change together (`setFixedPay`), so a period never pays an old amount a new number of times.

Each period keeps its own `amount_minor`. Changing a source's default amount, or archiving the source, never touches existing rows, so past periods keep their income. `ensurePeriod(periodKey)` creates a row for every source whose first and last period include `periodKey` and that has none (`starts_in_period <= periodKey` and `ends_in_period` null or `>= periodKey`); a source added today never gets a row in an earlier month. It copies the amount from that source's latest earlier period, or uses the source's current amount if there is no earlier one. Units start empty. Calling it twice creates nothing new. `ensureSource(sourceId, fromKey, toKey)` does the same for one source over a range of periods, oldest first, so each new row copies the one before. `setUnits` and `setAmount` change any existing row, but create a missing one only inside the source's range (`ValidationError.outsideSourcePeriods` otherwise).

Sources change through `IncomeActions` (see 10):

- **Add:** creates the source with the chosen first period, then `ensureSource` from it through today's period, in one transaction. A fixed source counts its amount in each of those periods; a per-day source adds nothing until workdays are entered.
- **Edit:** name, paydays, and account. New days set `paydays_from` to today. A fixed source that changes between one and two paydays needs a new amount, saved in today's row together with the count, and as the default.
- **Archive:** sets `archived` and `ends_in_period` to today's period. Existing rows are never touched, so this and past periods keep their income.
- **Restore:** clears `ends_in_period`, sets `starts_in_period` to today's period and `paydays_from` to today, and creates today's row. The periods between the archive and today stay empty: the app cannot know what was earned then, and a fixed source would invent its full amount in each of them. Income from that time can be logged as a one-off income transaction. Rows from before the archive keep counting.

A start day change (`ChangeStartDay`, see 8) uses two more methods:

- `IncomeSourceRepository.clampToPeriod(key)`: every live source (archived ones too) whose `starts_in_period` or `ends_in_period` is after `key` gets that value set to `key`. Nothing else changes.
- `PeriodIncomeRepository.removeUnusedAfter(key)`: soft deletes each row in a period after `key` that holds nothing the user entered (`units` null, and `amount_minor` and `paydays` equal to what `ensurePeriod` would give it again). Rows with workdays or a typed amount are kept and returned. Because a removed row equals its default, removing it never changes a later row's default.

**categories**

| Column | Type | Notes |
|---|---|---|
| name | text | |
| kind | text | `spending` or `savings`. Schema 6 turned the old `rate_quantity` into `spending` |
| icon_key | text | Key into the icon registry |
| color_key | text | Key into the category palette |
| unit_rate_minor | int, nullable | **Unused** since schema 6. Keeps the old value; never read or written |
| unit_label | text, nullable | **Unused** since schema 6, the same |
| sort_order | int | |
| archived | bool | |

`kind` never changes after a category is created. `add` puts a new category at the end of the sort order, and so does `unarchive` (restore). `reorder(ids)` rewrites the order 0 to n−1 in one transaction.

**period_budgets**

| Column | Type | Notes |
|---|---|---|
| period_key | text | Unique |
| add_unallocated_to_savings | bool | Default true |

**allocations**

| Column | Type | Notes |
|---|---|---|
| period_key | text | |
| category_id | text | FK |
| mode | text | `percent` or `fixed` |
| value | int | Basis points if `percent`, minor units if `fixed` |
| units | int, nullable | **Unused** since schema 6. Keeps the old quantity; never read or written |
| unit_rate_minor | int, nullable, CHECK `IS NULL OR >= 0` | **Unused** since schema 6, the same |

The unused columns here and in `categories` stay because dropping them means rebuilding both tables, and because the schema 6 conversion is one-way: the old values are the only way to check or repair it on a phone. New rows leave them null. They are in no model and no new backup, and a later version can drop them.

Unique on `(period_key, category_id)` among live rows only: a partial unique index `WHERE deleted_at IS NULL`, so a soft-deleted row never blocks a new one. `period_budgets.period_key` and `period_income (period_key, income_source_id)` use the same kind of index.

Plan copying uses two `AllocationRepository` methods:

- `findNearestPeriodWithAllocations(periodKey)` returns the closest period key, counted in months, that has at least one live allocation on a live, non-archived category. The period itself counts (distance 0). On a tie the earlier period wins. It returns null when no period has one.
- `copyAllocations(from, to)` copies live allocations on live, non-archived categories with new ids. It does nothing if the target already has a live allocation.

**transactions**

| Column | Type | Notes |
|---|---|---|
| type | text | `income` or `expense` |
| amount_minor | int | Always positive. `type` gives the direction. |
| category_id | text, nullable | Required for expenses. Null for income. |
| income_source_id | text, nullable | Set only on **received pay** (`Transaction.isPay`). It keeps the pay out of the expected income (see 9) |
| occurred_on | text `YYYY-MM-DD` | Decides the period. Stored as a date string, not a timestamp, so time zones can never move a transaction to another day. Sorts correctly as text. |
| note | text, nullable | |
| account_id | text, nullable | FK. Added in schema 4. The account an expense is paid from or income goes to. Null means none: always for savings deposits, and for everything logged before accounts |
| payday | text `YYYY-MM-DD`, nullable | Added in schema 7. The payday this received pay settles, matched by date and never by period, so a new start day cannot open it again. Null for everything else, and for pay from a source with no set date |

A partial unique index on `(income_source_id, payday)`, over live rows with a payday, makes it impossible to receive one payday twice.

**payday_answers** (added in schema 7)

| Column | Type | Notes |
|---|---|---|
| income_source_id | text | FK |
| payday | text `YYYY-MM-DD` | |
| hidden_on | text `YYYY-MM-DD`, nullable | The day "Not yet" was tapped. Hides the payday on that day only |
| skipped | bool | "Skip this payday": never ask again |

What the user said about a payday that is not received. One live row per source and payday (a partial unique index). Receiving the pay soft deletes it, so undoing that asks again at once.

**accounts** (added in schema 4)

| Column | Type | Notes |
|---|---|---|
| name | text | |
| icon_key | text | `AccountIconKeys`: `wallet`, `money`, `bank`, `deviceMobile`, `creditCard`, `piggyBank` |
| opening_amount_minor | int, CHECK `>= 0` | What the user typed when adding it. Never changed later |
| archived | bool | |

Listed by `created_at`, then `id`. Setup saves several at once, each a millisecond after the one before (`AccountRepository.add` takes an optional `createdAt`), so they keep the order the user typed them in. Not a microsecond: times are compared as text, and one without microseconds is shorter and would sort last. There is no amount column: an account's amount is always worked out (see 9).

**account_corrections** (added in schema 4)

| Column | Type | Notes |
|---|---|---|
| account_id | text | FK |
| amount_minor | int, CHECK `<> 0` | The difference, up or down. An input like a transaction, not a stored total, and neither income nor an expense |
| occurred_on | text `YYYY-MM-DD` | The day it was made. Decides which period's change it counts in |

**transfers** (added in schema 5)

| Column | Type | Notes |
|---|---|---|
| from_account_id | text | FK |
| to_account_id | text, CHECK `<> from_account_id` | FK |
| amount_minor | int, CHECK `> 0` | Always positive |
| occurred_on | text `YYYY-MM-DD` | Decides which period's Activity it is in |

A table of its own, never rows in `transactions`: everything that adds up transactions then leaves transfers out without having to know about them. Listed by `occurred_on`, `created_at`, then `id`, newest first.

Index `transactions(occurred_on)` and `transactions(category_id, occurred_on)`.

**Reads for many periods (Home and Insights).** These load a whole range in one query each, live rows only, and never write:

- `AllocationRepository.watchInKeyRange(fromKey, toKey)`, `PeriodIncomeRepository.watchInKeyRange(fromKey, toKey)`, `PeriodBudgetRepository.watchInKeyRange(fromKey, toKey)`: rows whose `period_key` is between the two keys, both included (text comparison works because keys are `YYYY-MM`). A period with no `period_budgets` row uses the default (leftover goes to savings), as the calculator already does for `null`.
- `AllocationRepository.watchAll()`: every live allocation in any period, for the getting-started steps (see 9).
- `PeriodIncomeRepository.watchEarliestKey()`: the earliest `period_key` that has an income row, or null.
- `TransactionRepository.watchEarliestDate()`: the earliest `occurred_on`, or null. Transactions for a range use the existing `watchInRange(from, to)`.

### Migrations

- Schema version 1 is the first shipped schema, saved in `drift_schemas/drift_schema_v1.json`. Never edit a shipped schema version or a migration that has shipped.
- Schema version 2 adds the nullable column `app_settings.profile_name`. No existing row is rewritten.
- Schema version 3 adds `app_settings.theme_mode` with the default `system`, so existing users keep following the phone.
- Schema version 4 adds the tables `accounts` and `account_corrections`, both empty, and the nullable column `transactions.account_id`. Existing transactions keep null, so they never move an account.
- Schema version 5 adds the empty table `transfers`. No existing row is rewritten.
- Schema version 7 (current) adds the paydays: four nullable columns on `income_sources`, `period_income.paydays`, `transactions.payday`, the empty table `payday_answers`, and two unique indexes. Existing sources have no set date and existing rows count once, so no number changes. It also clears `transactions.income_source_id`: the app never set one before, and from now on it means received pay, which Budget leaves out.
- Schema version 6 changes no table. It converts data, the first migration that does: every `rate_quantity` category becomes `spending`, and each cost becomes an expense (PRD 6.3).
  - `UnitCostConversion.expenseFor` (`domain/backup/unit_cost_conversion.dart`, pure Dart) decides each expense. The migration and `BackupUpgrades.schemaSteps[5]` both use it, so an updated phone and a restored backup get the same rows.
  - One expense per live allocation of a live category with `unit_rate_minor × units` above zero, using the allocation's own values, never the category's default. It takes the allocation's `id`, and its `updated_at` as both timestamps. No account and no income source.
  - Dated the 28th of the key's month for a past period: that day is inside the period for every start day from 1 to 28, so a later start day change never moves it. For today's period, its first day. For a period that has not started, no expense.
  - Categories and allocations keep every other column, `updated_at` included.
  - "Today" comes from `AppDatabase`'s optional `clock` (default: the phone's).
- **All steps and the new version number are saved in one transaction** (`onUpgrade` sets `PRAGMA user_version` itself, because Drift does it only afterwards). An update cut short leaves a complete old database that upgrades on the next start. An app older than the database refuses to open it and changes nothing.
- `migration_v1_to_v2_test.dart` to `migration_v6_to_v7_test.dart` run the upgrade on `test/fixtures/v1/trakki_v1.sqlite` to `v6/trakki_v6.sqlite`, files the code of that schema version wrote. Each upgrades to the current version, and compares every column of every row before and after, and every Budget and Home number with what the old app showed. Make the next fixture before changing the schema, while the code still writes the old version.
- Every schema change, from now on:
  1. bumps `schemaVersion` in `app_database.dart`;
  2. adds a migration step for it in `MigrationStrategy.onUpgrade`;
  3. saves a new dump and regenerates the test helpers:
     ```
     dart run drift_dev schema dump lib/data/database/app_database.dart drift_schemas/
     dart run drift_dev schema generate drift_schemas/ test/data/database/generated/
     ```
  4. adds a test that opens the previous version with data in it (`SchemaVerifier.startAt`), migrates it, checks the schema with `migrateAndValidate`, and checks the data survived;
  5. adds a backup upgrade step from the previous version in `BackupUpgrades.schemaSteps` (see 16), so older backup files still restore. A test fails without it.
- `test/data/database/schema_test.dart` fails when the newest dump's version is not `schemaVersion`, or when the live tables differ from the dump of their version. A table change without a version bump and a new dump never passes.

## 8. Budget periods

A period is a month-long window decided by `period_start_day` (S).

- `period_key` is `YYYY-MM` of the month the period **starts** in.
- Period start date: day S of that month. Period end date: the day before day S of the next month.
- Example with S = 3: key `2026-11` covers Nov 3, 2026 to Dec 2, 2026.
- A transaction belongs to the period whose range contains `occurred_on`.
- With S = 1 this is a normal calendar month.
- If the user changes S later, existing keys keep working but ranges shift. Show a warning before the change is applied.
- A new S can give today's period an earlier key (Dec 16 with S = 3 is `2026-12`; with S = 20 it is `2026-11`). Keys stored for sources and rows still mean the old ranges, so the change goes through the `ChangeStartDay` use case, in one transaction:
  1. save S;
  2. clamp every source's first and last period that is after today's new key back to it (`clampToPeriod`). A source that started in today's old key keeps counting this month, and an archived source never earns in a period that starts after it was archived;
  3. `ensurePeriod` for today's new key;
  4. remove the untouched rows in later periods (`removeUnusedAfter`). They are made again, from the latest amount, when their period begins. Rows with user data stay.
  
  Allocations and period budgets under later keys stay as they are: they are often the only plan, and `PreparePeriod` copies the nearest plan into today's period anyway. When today's key stays the same or gets later, steps 2 and 4 change nothing.
- The latest period the app works with is the one containing today (`DateOnly.today(clock)`). Later periods are never shown or set up: no `period_income` rows and no copied allocations are written for them. A row written early would freeze today's rate and plan into that month. `PreparePeriod` checks this itself, so no caller can set up a future period.
- Each income source covers only the periods from its first to its last (`starts_in_period`, `ends_in_period`, see 7). A new source can start in today's period or up to 24 periods earlier (`BudgetPeriod.maxPeriodsBack`, the same limit as browsing back), never later.

`BudgetPeriod` is a domain model with `key`, `start`, `end`, and helper methods `previous()`, `next()`, and `containing(DateTime, startDay)`. For keys alone it has `monthsBetween(fromKey, toKey)`, `nextKey(key)`, and `maxPeriodsBack` (24).

## 9. Calculation rules

All of these are pure functions in `domain/calculators/`, one class per area, each with unit tests.

```
incomeFor(source, period):
  row = period_income for (period.key, source.id)
  no row   -> 0
  fixed    -> row.amount * (row.paydays or 1)
  per_day  -> row.amount * row.units        # empty units -> 0
  # source.amount is never read here; it is only the default for new periods

oneOffIncome(period)   = sum(income transactions in period with no income source)
receivedIncome(period) = sum(all income transactions in period)

totalIncome(period) =                       # expected: Budget and Insights
    sum(incomeFor(source, period) for each source given, archived included)
  + oneOffIncome(period)
# receivedIncome is for Home only. The two are never added together, so one
# salary cannot count as expected and again as received.

allocatedAmount(allocation, totalIncome):
  percent -> totalIncome.percent(value)      # rounded per allocation
  fixed   -> Money(value)

totalAllocated = sum(allocatedAmount)        # rounded amounts
rawUnallocated = totalIncome - totalAllocated

# Over-allocation is decided exactly, before any rounding, by cross-multiplying:
#   F = sum of fixed values (centavos), P = sum of percent basis points, I = income
excess          = F*10000 + I*P - I*10000    # in 1/10000 of a centavo
isOverAllocated = excess > 0
overAllocatedBy = ceil(excess / 10000) if excess > 0 else 0   # whole centavos, rounded up
# Percentages adding up to 100% or less, with no fixed amounts, are never flagged.

unallocated (shown) =
  0              if not isOverAllocated and rawUnallocated < 0   # rounding drift, never shown as negative
  rawUnallocated otherwise
# When over-allocated, rawUnallocated can differ from -overAllocatedBy by a few
# centavos of rounding. Error messages use overAllocatedBy.

savingsTarget(savingsCategory) =
  allocatedAmount(savingsCategory)
  + (unallocated if add_unallocated_to_savings and unallocated > 0 else 0)
  # if there are several savings categories, the extra goes to the first by
  # sort_order (ties: name, then id, as everywhere; see 7)

actual(category, period):
  sum(expense transactions in category and period)     # spending and savings

remaining(category) = allocated(or target) - actual        # can be negative

progress(category) = actual.basisPointsOf(allocated or target)
  # whole basis points, truncated, not clamped (the UI clamps)
  # null when allocated (or target) is zero

status(category, period, today):          # integer math only, no double
  spending:
    allocated == 0            -> ok if actual == 0, else over
    actual > allocated        -> over
    actual == allocated       -> atLimit      # neutral, not a warning
    actual*10 >= allocated*9  -> nearLimit    # 90% up to, not including, 100%
    otherwise                 -> ok
  savings:                                    # never over or atLimit
    today <= period.end       -> inProgress
    actual < target           -> behindTarget
    otherwise                 -> onTarget
```

`today` is passed in, so calculators never read the clock. `PeriodSummaryCalculator` combines all of the above into one `PeriodSummary` for the Budget screen. Besides the totals and one `CategoryLine` per category (with `hasAllocation`, so "not set" differs from an allocation of zero), it has `incomeLines` (each source's entry and income for the period: every source that has an entry, archived or not; a source counts in a period only through its entry, and entries exist only from its first to its last period, so a source that started later shows no line) `oneOffIncome` (income transactions with no source in the period, already part of the total), and `receivedIncome` (for Home, never part of the total), so every number on the screen comes from one result. `hasTotals` decides whether Budget shows its summary card: true when there is an income line, a total income above zero, or a total allocated above zero. An income line counts even at zero, so the card does not appear and move the fields while the user types the first workdays. An over-allocated plan always has an allocated amount, so its warning is never hidden. Calculators use only the lists they are given: callers leave out soft-deleted rows and choose which categories and sources to pass. `IncomeCalculator` counts every source it is given, archived or not, and uses the source only for its pay model. Callers pass all sources (`watchAll()`), so a past period keeps counting a source that was archived later.

Which categories a period shows comes from `PeriodCategories` (`domain/calculators/period_categories.dart`), never from `watchActive()`:

- `forPeriod(all, periodKey, allocations, transactions)` (Budget): every active category, plus each archived one that has an allocation or a transaction in the period. Allocations always count in the totals, so their lines must be shown too, and the leftover bonus stays on the same Savings category it went to before the archive.
- `forActivityFilter(all, transactions)` (Activity chips): every active category, plus archived ones with a transaction in the period. An allocation alone would give a filter that never matches anything.
- Both sort by `sortOrder` (then name and id, `compareCategories`, see 7). Callers pass all categories (`watchAll()`).

Edge cases the tests must cover:

- Zero income (percent allocations resolve to zero, no divide-by-zero).
- Allocation of zero.
- Percent allocations totaling over 100%.
- Fixed allocations larger than income.
- A period with no allocations (new user).
- Archived categories that still have transactions.
- Soft-deleted transactions are ignored.
- Rounding differences of one centavo.

### Activity list

`ActivityCalculator.summarize(transactions, transfers, categories, filter)` builds the Activity screen from the period's transactions and transfers:

- `filter` is `AllActivity`, `IncomeActivity`, `TransfersActivity`, or `CategoryActivity(categoryId)`. Transfers show only under the first and third.
- Each `ActivityDay` holds `ActivityEntry`s: a `TransactionEntry` or a `TransferEntry`. Days come newest first, and within a day the last one logged comes first (`loggedAt`, the row's `created_at`), then the highest `id`. The input order never matters.
- `spent` adds expenses outside Savings-kind categories. `saved` adds expenses in Savings-kind categories, because saving is not spending. `income` adds income transactions. All three cover the filtered transactions only, and never a transfer.
- `hasAnyInPeriod` (transfers included) tells "nothing logged yet" apart from "nothing matches this filter". `hasTransfers` decides whether the Transfers chip shows.

### Dashboard aggregation

`DashboardAggregator` takes a date range and returns, for each period in range, income, spend per category, savings, and allocated per category. KPI cards and charts read from this one result so numbers can never disagree between widgets.

As built (`domain/calculators/`):

- `PeriodSummaryBatch.build(periods, today, categories, sources, allocations, periodIncomes, periodBudgets, transactions)` takes rows loaded for many periods at once, gives each period only its own rows, and runs exactly the Budget path for it: `PeriodCategories.forPeriod`, then `PeriodSummaryCalculator`. It returns one `PeriodResult(period, summary, transactionCount)` per period. A period is **active** when its total income is above zero or it has a transaction. There is no second calculation path: the aggregator does no income or allocation math.
- `DashboardRange` (`dashboard_range.dart`) is `ThisPeriodRange`, `LastPeriodsRange(n)`, `AllTimeRange`, or `CustomRange(fromKey, toKey)`. `resolve(currentKey, firstActiveKey)` gives the keys: never after today's period, never before the first active period, every key in between kept. It is empty when nothing is active or the range ends before the first active period. `CustomRange.validate` refuses From after To, From more than 24 periods back, and To after today's period. `clamped` moves a saved range back into those bounds.
- `DashboardAggregator.summarize(results, range, currentKey)` finds the first active period among all loaded results, resolves the range, and returns a `DashboardSummary`:
  - totals over the active periods in range only: income (`totalIncome`), spent (`PeriodSummary.totalSpent`: actual of spending lines), saved (actual of savings lines), and per category the actual, the budget (allocated, or the target for savings, leftover included), and `shareBasisPoints` (its actual as a share of every category's actual, savings included: whole basis points, rounded down, zero when they add up to zero);
  - categories: every category any period in range shows (so `PeriodCategories.forPeriod` decides about archived ones), active ones in `sortOrder`, then archived ones;
  - series, one value per period in range, zero for inactive periods: income, spending per spending category, and cumulative saved and cumulative target (the sum of the savings lines' targets).

Edge cases the tests cover: the PRD 6.5 reference case equals its `PeriodSummary`; inactive periods ignored; the start clamped to the first active period; gaps as zeros; nothing after today; archived categories with and without data; savings never spent; cumulative series; no data at all; custom range validation and clamping.

### Getting-started steps

`GettingStarted.from(sources, categories, allocations, transactions)` (`domain/calculators/getting_started.dart`) decides which of Home's three first steps are done (PRD 6.11). It takes live rows from **every** period, never only the current one, and archived sources and categories are passed too:

- `addIncome`: any income source, or any income transaction.
- `planBudget`: any allocation with `value > 0` on a category that is not deleted, in either mode and with or without income. A zero is not a plan.
- `logExpense`: any expense transaction, savings deposits included.

`hasActiveCategory` decides where "Plan your budget" goes. Nothing is stored.

### Paydays

`PaydaySchedule` (`domain/calculators/payday_schedule.dart`) decides everything about paydays (PRD 6.18) from every live source, `period_income` row, received pay, and answer, plus the start day and today. Nothing about it is stored.

- `datesIn(period, paydays)`: the payday dates in a period. A day past the month's end is its last day, and a day before the start day falls in the next month, so each payday of the year is in exactly one period.
- A payday is **open** until received pay has its date. Pay for a day that is no longer a payday still uses up one payday of its period, so a changed schedule never asks for more pay than the period has.
- `waiting()`: the open paydays that have been reached, are not before `paydays_from`, expect more than zero, and are not skipped or hidden today; oldest first, then by source id. At most 24 periods back. `asksAgainWithout(pay)` runs the same check as if `pay` were deleted.
- The expected amount shares the period's expected income over its paydays, the first getting the remainder, so the shares always add up to what Budget plans with. For a per-day source the workdays are shared, and it is null while they are empty. A period with no row yet uses what `ensurePeriod` would give it.
- `choicesFor(source)`, `suggestedFor(source)`, and `payable` are for logging pay by hand.
- `mayAlreadyInclude(account, corrections, date)`: the account was added or corrected on or after `date`.

### Balance

`AccountBalances.from(accounts, corrections, transactions, transfers, period)` (`domain/calculators/account_balances.dart`) works out every account (PRD 6.16) from all live rows, whatever their period:

```
amount(account) = opening_amount
                + sum(corrections of the account)
                + sum(income transactions with the account)
                - sum(expense transactions with the account)
                + sum(transfers to the account)
                - sum(transfers from the account)
change(account) = the corrections and transactions above, dated inside `period`
total, change   = sums over the accounts that are not archived
```

- A transaction with no account, or one that is not in the list, is ignored. Income sources are never passed in: only received pay, a transaction, moves an account.
- A transfer is never part of `change`. The two sides would cancel out anyway, except when one of them is archived, and then the pill would show money that was neither earned nor spent.
- Amounts can be negative.
- `TransferPreview.belowZero(balances, draft, existing)` (`transfer_preview.dart`) gives the accounts a transfer that is not saved yet would lower to below zero, for the sheet's warning. When editing, it first takes the saved transfer out of the amounts.
- `LastUsedAccount.idFrom(accounts, logged)` (`last_used_account.dart`) gives the account a new transaction starts with: that of the newest logged transaction whose account is active, received pay left out, else the first active account, else null.

`Balance.from(result, accounts)` (`domain/calculators/balance.dart`) builds Home's Balance card (PRD 6.12) from those `AccountBalances` and one `PeriodResult`, whose `PeriodSummary` is the same result Budget shows:

- `total`: the accounts' total, or null with no active account, so the card never shows a made-up zero. `isBelowZero` when negative.
- `change`: the accounts' change in the current period, for the pill.
- `income`: the summary's `receivedIncome`, never `totalIncome`.
- `expenses`: the summary's `totalSpent`, every line except savings. `DashboardAggregator` adds up the same getter for "Spent", so the two cannot differ.
- `total` is not `income - expenses`: transactions with no account count in those two only.
- A period that is not active has neither, so both are zero.

### This week

`WeekSpending.from(transactions, categories, today)` (`domain/calculators/week_spending.dart`) builds the "This week" card on Insights (PRD 6.15): seven `WeekDay`s, Sunday first (date, amount, is today, is still to come), and their total.

- It counts expenses whose category has the kind `spending`, archived ones included. Income and savings are left out, and so is anything dated after today.
- It works on calendar days, not periods, so a week can cross two periods. It is the only spending total that does not come from `PeriodSummary`.

### Notifications

`BudgetAlerts.from(summary)` (`domain/calculators/budget_alerts.dart`) builds the Notifications list (PRD 6.14) from one `PeriodSummary`, the same result Budget shows. It does no math of its own:

- `overIncomeBy`: the summary's `overAllocatedBy` when the plan is over-allocated, otherwise null.
- `lines`: the summary's lines with status `nearLimit` or `over`, in order. `atLimit` and every savings status are left out.
- `count`: the lines, plus one when `overIncomeBy` is set.

The wording is shared with Budget: `CategoryTile.statusLabel` and `SummaryCard.overIncomeMessage`.

## 10. State management

- One repository provider per domain area (`transactionRepositoryProvider`, and so on).
- Screens watch `AsyncNotifier`s that combine repository streams and calculators.
- Drift exposes `Stream`s, so the UI updates automatically after any write. This is what makes "everything updates immediately" work without manual refresh.
- Selected period and dashboard range are small `Notifier`s in `features/.../providers/`.
- **Light and dark.** `AppPalette` is a `ThemeExtension` with every color of one theme. `AppTheme.light` and `AppTheme.dark` each carry one, and a widget that reads `context.colors` or `context.textStyles` is rebuilt when the theme changes. `TrakkiApp` is the only place that picks the theme: it turns `AppSettings.themeMode` from `settingsStreamProvider` into a `ThemeMode`, so a tap in Settings and a restore both apply at once. While the settings load, the phone decides, but the splash holds the first frame until they are there (below). The system bars and the mascot's shadow read the palette, never the phone's brightness. `TrakkiApp` also passes the choice to `AppNightMode` on every start and every change, for Android's own splash (see 14).
- **The splash sits above the router.** `SplashGate` wraps the router's child in `MaterialApp.router`'s `builder`, so its state lasts the whole app start and navigation never replays it. It reads no provider and stores nothing.
  - **One splash for every start:** the same animation plays before and after onboarding. With reduce motion the gate shows the last moment of the same `SplashScene`, still. `TrakkiApp` passes it only `settingsReady`, from `settingsStreamProvider`, the stream the router already loads, so there is no extra read. Changes after the splash has started do nothing.
  - The app builds and loads its data underneath from the first moment. The gate holds Flutter's first frame (`deferFirstFrame`) until the pictures are decoded and the settings are there, also with reduce motion, so Android's splash stays up and nothing pops in. The settings hold the theme choice, so the first frame already has it. The two load at the same time. A picture that fails to load is skipped, and when the settings are not there `AppSplashMotion.maxSettingsWait` (1 s) after the pictures, the splash plays without them, so neither ever blocks the app. Only in that last case can the first frame be in the phone's theme on Android 11 and older; Android 12 and later already report the chosen one.
  - It hides the app with `Visibility` (state kept). `TourPlayback` reads `Visibility.of`, so the intro tour starts only once it can be seen.
  - `TrakkiApp.showSplash` is off by default and only `main` turns it on, so widget tests start on the first screen. `test/features/splash/splash_test.dart` turns it on.
- **Routing follows the settings stream.** `routerProvider` (in `app/router.dart`) listens to `settingsStreamProvider` and refreshes go_router when `onboarding_done` changes. While settings load, it shows `/startup`. Before onboarding is done, everything goes to `/onboarding`. After that, everything goes to the shell. Screens never navigate after onboarding themselves.
- **"You're all set!" sits between setup and the shell.** `setupCelebrationProvider` is an in-memory flag that the router also listens to. While it is true and onboarding is done, everything goes to `/all-set`; when it is false, `/all-set` goes to Home. `OnboardingController.finish` raises it *before* the save, because the settings stream can reach the router before the save call returns, and Home would flash first. A failed save lowers it, and so do "Go to Home" and the system back. It is never stored, so a new app start opens Home, and it watches `dataEpochProvider`, so a restore clears it. `AllSetScreen` has one `Ticker` for the mascot and the confetti. It pauses in the background and continues from there; it does not rewind like `TourPlayback`.
- **Sheets open on the root navigator, not the shell's.** The tab screens live in the `ShellRoute`'s own navigator, inside the frame that draws the Add button and tab bar, so a sheet opened there could not cover them. `AppBottomSheet` uses `useRootNavigator: true` for every sheet. Android's Back closes the sheet first, because go_router pops a route above the shell before the shell's own screens. `test/features/shell/sheets_above_shell_test.dart` checks every sheet.
- **Multi-repository writes go through a use case and `TransactionRunner`.** `TransactionRunner` is a domain interface, and the data layer runs it as one Drift transaction. Repositories that share the database join it, so a failure anywhere rolls everything back. `FinishOnboarding` works this way: settings, template, accounts, then the income source with its paydays and account, and `onboarding_done` last. Until then the typed accounts live only in `OnboardingState`, as `Account` models with temporary ids; saving gives them real ones, and the source's `account_id` follows.
- **Today's period gets its income rows once per app start.** `currentPeriodReadyProvider` is a non-auto-disposed `FutureProvider`, started by the shell and never from `build()` logic. It calls `ensurePeriod` for the period containing today.
- **"Today" is the phone's local calendar day:** `DateOnly.today(clock)`. The clock returns UTC, which can still be yesterday in the early morning in the Philippines.
- **`todayProvider`** (`features/shell/presentation/providers/period_providers.dart`) holds that day for Home, Insights, and the viewed period. It reads the clock again when the app comes back to the foreground, so an app left open overnight moves to the new day, week, and period.
- **Viewed period state** (`features/shell/presentation/providers/period_providers.dart`), shared by Budget and Activity:
  - `selectedPeriodProvider` holds the viewed period and its offset from today's period (24 back, up to today's period and never later; the next arrow is disabled on today's period). It is not auto-disposed, so the choice survives tab switches, and both tabs always show the same period. It resets when the start day changes or a new period begins.
  - `periodSetupProvider(periodKey)` (auto-disposed family) runs the `PreparePeriod` use case once each time a period is selected. For a period later than today's it does nothing and writes nothing (it reads the start day from settings and today from the clock to decide). Otherwise, in one transaction it calls `ensurePeriod`, then, if the period has no plan, copies the nearest period's plan (`findNearestPeriodWithAllocations`, then `copyAllocations`). It returns `PreparedPeriod.copiedFrom`. `PeriodHeader` (`features/shell/presentation/widgets/`, the month switcher on both tabs) shows the "Plan copied" snackbar once for each result that has one. A period with a plan is never copied into again, so the message never repeats.
- **Budget screen state** (`features/budget/presentation/providers/`):
  - `budgetSummaryProvider` waits for `periodSetupProvider`, and only then starts the period-income and allocation streams, so the screen never shows a "zero income" or "no plan" frame. Then it combines the category, allocation, source (`watchAll`), period income, period budget, and transaction streams and runs `PeriodSummaryCalculator`. Its inputs are keyed by period, so switching periods shows loading, never the previous period's numbers. `BudgetView` also carries the period's raw allocations (for checking a proposed change) and its `PeriodBudget` (the leftover switch).
  - Saving an allocation goes through the `SaveAllocation` use case.
- **Activity screen state** (`features/transactions/presentation/providers/transaction_providers.dart`):
  - `activityViewProvider` waits for `periodSetupProvider` like Budget does, then combines the period's transactions (`watchInPeriod`), the period's transfers and the account names (from `accountsViewProvider`), all categories (`watchAll`, so archived ones still show their name), settings, and the filter, and runs `ActivityCalculator`.
  - `activityFilterProvider` (auto-disposed `Notifier`) holds All, Income, Transfers, or one category. It watches the viewed period's key, so it goes back to All when the period changes.
  - `transactionFormProvider` gives the add and edit sheet the currency, all categories in `sortOrder`, all accounts with the last one used, and the days that can be picked: today and the earliest one (the start of the oldest period that can be opened), from `logDatesProvider`, which the transfer sheet uses too. Both are auto-disposed, so "today" is worked out again each time a sheet opens.
  - `allCategoriesProvider` (every category, live) feeds Activity and the sheet. `AppShell` watches it and `accountsViewProvider`, so their database streams stay open on every tab and the sheet opens complete in its first frame, with no spinner or change of height. Until both have arrived after app start, the Add button does nothing; if loading fails, the button works and the sheet shows the error.
- **Transactions are written through the `TransactionActions` use case** (`domain/usecases/transaction_actions.dart`): `add`, `edit`, and `delete` (a soft delete). Each runs in one `TransactionRunner` transaction that loads the category and the account, checks every rule against `DateOnly.today(clock)`, and only then writes. A blank note is saved as null. Editing received pay keeps its source and payday, and refuses to make it an expense (`payIsIncome`). The Budget screen needs nothing extra: it already counts transactions through `PeriodSummaryCalculator`.
- **Accounts state** (`features/accounts/presentation/providers/account_providers.dart`): `accountsViewProvider` combines the accounts, the corrections, every transaction with an account (`TransactionRepository.watchWithAccount()`, last logged first), every transfer, and the settings into one `AccountsView`: the `AccountBalances` for the current period, the transfers, the last account used, and the `MoneyFormatter`. Home's Balance, the Accounts screen, Activity, and the transaction and transfer sheets all read it, so they always agree. Its streams watch `dataEpochProvider`, because the shell keeps them open.
  - Home's Balance card opens `/overview/accounts` with `context.push`, a child of the Home route like Profile, so Home stays highlighted and there is no Add button.
  - **Accounts are written through the `AccountActions` use case** (`domain/usecases/account_actions.dart`): `add`, `edit`, `archive`, and `restore`, each in one `TransactionRunner` transaction. The one exception is setup, where `FinishOnboarding` adds them with the same `AccountValidator` checks. `edit` with a new amount works out the account's amount inside that transaction and saves the difference as a correction dated today, or nothing when it is zero, so the account then holds exactly what was typed.
  - **Transfers are written through the `TransferActions` use case** (`domain/usecases/transfer_actions.dart`): `add`, `edit`, and `delete` (a soft delete), checked and written in one `TransactionRunner` transaction, like `TransactionActions`.
- **Payday state** (`features/income/presentation/providers/payday_providers.dart`): `paydayViewProvider` combines the sources, every `period_income` row, all received pay, the answers, the settings, `accountsViewProvider`, and `todayProvider` into one `PaydayView`: the `PaydaySchedule`, the accounts, and the source names. Home's cards, the pay sheet, the Add sheet, the income source sheet, Activity, and "Recent" all read it. `AppShell` keeps it open, so sheets open complete, and its streams watch `dataEpochProvider`.
  - **Pay is received through the `PaydayActions` use case** (`domain/usecases/payday_actions.dart`): `receive`, `notYet`, and `skip`, each in one `TransactionRunner` transaction. `receive` runs the transaction checks, then refuses a date that is not a payday of the source (`notAPayday`) and one already received (`alreadyReceived`); the unique index backs that up. It also creates the payday's missing `period_income` row, never for a later period than today's, so Budget expects the pay in a month that was never opened.
  - Editing and undoing pay are `TransactionActions.edit` and `delete`.
- **Home and Insights state** (`features/dashboard/presentation/providers/dashboard_providers.dart`), one provider for both, so they can never disagree:
  - `dashboardRangeProvider` (not auto-disposed `Notifier`) holds the `DashboardRange` for Insights, This period by default. It is separate from `selectedPeriodProvider`, so it never moves the Budget and Activity period, and it survives tab switches. It clamps a custom range back into bounds when today's period changes (a new day or a new start day).
  - `dashboardSummaryProvider` waits for settings, today's key, `periodSetupProvider(today's key)` (so today's period has its income rows and plan; past periods are only read, never set up), and the earliest income key and transaction date. Its window runs from the earlier of those two up to today's period. It watches the window's allocations, income rows, period budgets, and transactions (stream families keyed by the window, so a new window shows loading, never old numbers), plus all categories and sources, then runs `PeriodSummaryBatch` and `DashboardAggregator`. Changing the range only re-slices the loaded window. `Balance` (see 9) takes its income and expenses from the window's last period, today's, before any range applies, so the chips never change it, and its total and change from `accountsViewProvider`. `hasAccounts` lets Home show the card before any period has data. `recent` is the first 3 of the window's transactions in today's period, each with its category, in the repository's order (newest first, ending in `id`). `BudgetAlerts` is built from that same result. `currentTotals`, for Home's "Where it went", is the same `DashboardAggregator` run with `ThisPeriodRange`, so the chips never change it either. `WeekSpending` (see 9) uses the window's transactions and `todayProvider`. `DashboardView` carries the summary (the only part that follows the range), `currentTotals`, the week, the balance, the `PaydayView`, whether there are accounts, the recent transactions, the alerts, the getting-started steps, the `MoneyFormatter`, the range, and today's period.
  - The steps (`GettingStarted`, see 9) need plans from every period, so they use `AllocationRepository.watchAll()`: a plan can sit in a period outside the window. The window always holds every transaction, because it starts at the earliest one and none is later than today.
- **Greeting and profile** (`home_header.dart`, `profile_screen.dart`): `HomeHeader` reads the name from `settingsStreamProvider` and the local time from `clockProvider` in `build`, and gets the date from `DateFormatter.today` and the greeting from `Greeting.line`. The circle opens `/settings` with `context.push`, and the first row there pushes `/overview/profile`, so Back goes to Settings and then Home. `AppTab.forLocation` gives Home for both. `AppShell` shows the Add button only when the location is exactly a tab's own path, so neither has one. An `AppLifecycleListener` rebuilds it when the app comes back to the foreground. The name is written only with `SettingsRepository.setProfileName`, where null or blank clears it (in `update`, null means "leave it as it is"). `FinishOnboarding` saves it in its transaction.
- **Notifications** (`home_header.dart`, `notifications_screen.dart`): the bell and the screen both read `DashboardView.alerts` from `dashboardSummaryProvider`, so the dot, the count, and the list always agree. Nothing is stored. The bell opens `/overview/notifications` with `context.push`, a child of the Home route like Profile, so Home stays highlighted and there is no Add button. Tapping an item calls `selectedPeriodProvider`'s `backToCurrent()`, because Budget may have been left on an older period, then pushes Budget, so Back returns to the list.
- **Settings** (`features/settings/`):
  - `/settings` is not a tab: Home's profile circle pushes it. `/settings/income` and `/settings/categories` are its children inside the `ShellRoute`, so the tab bar stays. `AppTab.forLocation` gives Home for all three, wherever they were opened from, and the Add button stays hidden.
  - Home's getting-started card also opens them, and Budget, with `context.push`, so Back returns to Home. Budget's empty states open the two Settings screens the same way, so Back returns to Budget. `AppShell` gets the location of the screen on top (`state.uri.path`), never the shell's `matchedLocation`, which stays on the tab the screen was pushed from: the highlighted tab and the Add button always follow the visible screen. Tapping a tab uses `context.go`, which drops any pushed screen.
  - `activeCategoryCountProvider` and `activeIncomeSourceCountProvider` (`providers/settings_providers.dart`) give the two counts on the Settings screen. They are not auto-disposed, so coming back to Settings shows the last counts at once. The lists on the sub-screens stay auto-disposed.
  - `categoryListsProvider` splits `watchAll()` into active and archived lists, each in `sortOrder`.
  - `incomeSourceListsProvider` (`providers/income_source_providers.dart`) gives active and archived sources, oldest first, each with its first period and its income in today's period (`IncomeCalculator`, null when it has no row there). `incomeFormProvider` gives the add sheet today's period and the currency symbol.
  - **Income sources are written through the `IncomeActions` use case** (`domain/usecases/income_actions.dart`): `add`, `edit`, `archive`, and `restore` (rules in 7). Each runs in one `TransactionRunner` transaction and reads today's period from the start day and `DateOnly.today(clock)`. There is no way to change the pay model, and the amount for a month is changed on the Budget tab, because each period keeps its own. The one exception is a fixed source that changes between one and two paydays.
  - **Categories are written through the `CategoryActions` use case** (`domain/usecases/category_actions.dart`): `add`, `edit` (name, icon, and color; a different kind is refused), `archive`, `restore`, and `reorder` (the ids must be exactly the active categories, or nothing is written). Each checks `CategoryValidator` first and writes in one `TransactionRunner` transaction. The Categories screen shows a new order right away and goes back to the saved order if `reorder` fails.
  - Currency is written with `SettingsRepository.update`. Every screen builds its `MoneyFormatter` from the saved currency, so a change shows everywhere at once.
  - The Appearance choice (`appearance_section.dart`) is written the same way, with `update(themeMode:)`. The theme changes when the settings stream delivers it.
  - **The start day is written through the `ChangeStartDay` use case** (`domain/usecases/change_start_day.dart`, rules in 8), never with `SettingsRepository.update` alone. It keeps every `period_key`, moves source bounds that are after today's new period back to it, and removes untouched later income rows, all in one transaction. `selectedPeriodProvider` goes back to today's period.
  - The Data group (`data_section.dart`) uses `features/backup/` (see 16). It is the only place to restore a backup.
- **Refresh after a restore: `dataEpochProvider`** (`data/providers.dart`, a `Notifier<int>`). Drift streams update by themselves, but providers that are not auto-disposed keep their state. A successful restore calls `dataReplaced()`, which adds 1, and every such provider watches it, so it rebuilds: `selectedPeriodProvider` (back to today's period), `dashboardRangeProvider` (This period), `currentPeriodReadyProvider` (runs again for the restored data), `periodSetupProvider` (runs again for today's period only: Home stays loaded behind Settings and can still hold the period of the old start day, and setting that up would write a plan the backup does not have), `activityFilterProvider` (All), `allCategoriesProvider` (read again; the shell keeps it open), and the two Settings counts (read again). **A new provider that keeps state across screens must watch `dataEpochProvider` too.**

## 11. Validation

- Input validators live in `domain/` as pure functions (amount greater than zero, percent between 0 and 100, workdays between 0 and 31, name not empty).
- Widgets show the error. They do not decide it.
- Transactions are checked by `TransactionValidator.check` (`domain/validators/transaction_validator.dart`), in this order:
  1. the amount is more than zero;
  2. an expense has a category and income has none;
  3. the category exists and is not archived, unless it is the category the edited transaction already has;
  4. a savings deposit has no account; any other account exists and is not archived, unless it is the account the edited transaction already has;
  5. the date is not after today;
  6. the trimmed note is at most 200 characters (`maxNoteLength`).
  
  `TransactionActions.check` runs the same check in the sheet, so Save is enabled exactly when the write would succeed. The repository keeps its own basic checks (amount, and category against type) as a backstop.
- Income sources are checked by `IncomeValidator` (`domain/validators/income_validator.dart`): the trimmed name is not empty and at most 30 characters; on create the amount is more than zero and the first period is not after today's period and not more than 24 periods before it; paydays are 1 to 31, and the first of two is 27 or earlier (`Paydays.maxFirstOfTwo`); the account exists and is not archived, unless the source already has it. `IncomeActions.check` runs the same check in the sheet. Setup step 6 shows the same name limit and payday errors, and `FinishOnboarding` checks the name, the paydays, and the account again before it adds the source. Its income is null after "I'll add it later": then no source is added and nothing about income is checked. The repository keeps its own basic checks (name not empty, amount not negative, a `YYYY-MM` key) as a backstop.
- Accounts are checked by `AccountValidator` (`domain/validators/account_validator.dart`): the trimmed name is not empty and at most 30 characters, the icon key is in its registry, and a typed amount is zero or more. The account sheet, setup's account sheet, and `FinishOnboarding` run the same checks.
- Transfers are checked by `TransferValidator` (`domain/validators/transfer_validator.dart`), in this order: the amount is more than zero; both accounts are chosen; they differ; both exist and are not archived, unless the edited transfer already has that account; the date is not after today. Going below zero is not an error. `TransferActions.check` runs the same check in the sheet.
- Categories are checked by `CategoryValidator.check` (`domain/validators/category_validator.dart`): the trimmed name is not empty and at most 30 characters; the icon and color keys are in their registries. `CategoryActions` also refuses a changed kind (`kindChanged`) and a reorder list that is not exactly the active ids (`orderMismatch`). `CategoryActions.check` runs the same check in the sheet, so Save is enabled exactly when the write would succeed.
- The profile name is checked by `ProfileValidator` (`domain/validators/profile_validator.dart`): trimmed, and blank means no name. A typed name has at most 15 characters (`maxNameLength`, for the Profile screen, onboarding, and `setProfileName`). The backup parser allows 30 (`maxStoredNameLength`), the limit before, so older names still restore. On the Profile screen a longer saved name counts as valid until it is changed.
- Over-allocation is checked before saving by `PlanChecker` (`domain/calculators/plan_check.dart`), a pure function built on `BudgetCalculator`. It returns a `PlanCheck` with the new totals, `overAllocatedBy`, and `allowed`. A change is allowed when its value is valid and the plan is not over afterwards. On a plan that is already over, a change that lowers `overAllocatedBy` is also allowed. A change that leaves mode and value as they are is always allowed, so saving only a quantity is never blocked. The allocation sheet disables Save when `allowed` is false.

## 12. Sync readiness (v1.2)

What v1 does now so sync is cheap later:

- UUID primary keys, so records created offline never collide.
- `updated_at` on every row and soft deletes, so changes and deletions can be pushed and pulled.
- Repository interfaces, so a synced implementation can wrap the local one.

Plan for later:

1. Supabase Postgres tables mirror the local tables and add `user_id`. Row-level security limits every user to their own rows.
2. Add a nullable `synced_at` column through a normal migration.
3. Push rows where `updated_at > synced_at`. Pull rows changed on the server since the last pull.
4. Conflicts: last write wins, by `updated_at`.
5. Guest to account: on first sign-in, upload all local rows under the new `user_id`. If the account already has data from another device, merge by UUID.

## 13. Testing

- **Must have:** unit tests for `Money`, `BudgetPeriod`, and every calculator.
- **Should have:** widget tests for each shared widget, in-memory Drift tests for DAOs and repositories.
- **Later:** golden tests for key screens, integration test for onboarding.
- Run `flutter analyze` and `flutter test --concurrency=1` before every commit.

## 14. Android setup

- Target Android first. Use Flutter's default `minSdk` unless a package needs higher.
- Application ID and namespace: `com.rhundei.trakki` (`MainActivity` lives in `android/app/src/main/kotlin/com/rhundei/trakki/`). The launcher label is "Trakki". The version comes from `pubspec.yaml`.
- Release builds are signed with a keystore that is never committed to git.
- The app asks for no permissions. It is offline, so it does not need `INTERNET` (only the debug and profile manifests have it, for Flutter's tooling). The merged release manifest has one entry, `com.rhundei.trakki.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, which AndroidX adds so only the app itself can reach its own internal receivers. Users never see it; do not remove it.
- **App icon:** `mipmap-anydpi-v26/ic_launcher.xml` (adaptive, Android 8 and later) and `mipmap-*/ic_launcher.png` (older).
- **Native splash:** only `@color/splash_background`, with no picture, on every Android version. It is light in `values/colors.xml` and dark in `values-night/colors.xml`. A test keeps both equal to `surface0` of their theme, and another keeps pictures out.
  - `launch_background.xml` is the window background on every version. On Android 11 and older it is the whole splash.
  - Android 12 and later also draw their own splash over it, from `values-v31/styles.xml`. It has the same color, and `splash_empty.xml` (a transparent drawable) as its icon, because without one Android shows the launcher icon.
  - `MainActivity` uses the full screen from the start and removes the Android 12 splash without its fade, so Flutter's splash continues from it.
- **The splash and the Appearance choice:** Android draws its splash before the app can read the database.
  - **Android 12 and later:** `AppNightMode` (`lib/app/theme/app_night_mode.dart`) sends the choice over a method channel (`com.rhundei.trakki/night_mode`) to `MainActivity`, which calls `UiModeManager.setApplicationNightMode`: `MODE_NIGHT_NO` for Light, `MODE_NIGHT_YES` for Dark, and `MODE_NIGHT_AUTO` for System, which for a single app means "no choice, follow the phone". Android remembers it between starts and picks `values` or `values-night` by it. No package and no permission. `uiMode` in the manifest's `configChanges` keeps the activity from restarting.
  - **Android 11 and older** have no such setting. The splash follows the phone, so it can differ from the app until Flutter's first frame. Accepted.
  - No test runs the Kotlin side: check it on a phone after changing it.
- **`values-night` holds only values:** `colors.xml` (the splash color) and `bools.xml` (`light_system_bars`, which gives the system bars light icons in dark mode). Never put a style there: Android prefers a night folder over `values-v31`, so it would bring back the launcher icon on the splash in dark mode. A test checks it.
- **No forced darkening:** `TrakkiBase` in `values/styles.xml` sets `android:forceDarkAllowed` to false (Android 10 and later; older versions ignore it), so Android never changes the app's own light or dark colors by itself. `LaunchTheme` (both versions) and `NormalTheme` inherit it, and a test checks that. A phone maker's own dark mode may still ignore it.
- **What the file packages add to the release manifest** (checked on the merged release manifest, Flutter 3.50.2): no permissions at all, so still no `INTERNET` and no storage permission (`READ_/WRITE_EXTERNAL_STORAGE`, `READ_MEDIA_*`, `MANAGE_EXTERNAL_STORAGE`). `file_picker` adds `<queries>` for `GET_CONTENT`, `OPEN_DOCUMENT`, `OPEN_DOCUMENT_TREE`, and `CREATE_DOCUMENT`, which only let the app find the system picker (not permissions). `share_plus` adds a non-exported `FileProvider` (`com.rhundei.trakki.flutter.share_provider`, which hands the file to the chosen app) and a non-exported receiver (`SharePlusPendingIntent`, which reports which app was chosen). `path_provider` adds nothing. None of them needs a lint workaround or Gradle override; do not add one.
- No R8 keep rules are needed. sqlite3 is a native library (`libsqlite3.so`) loaded through Dart FFI, so R8 does not touch it. `path_provider_android` (used by drift_flutter to find the database folder) calls only Android and Java system classes through `jni`, and the `jni` packages ship their own keep rules.
- Keep iOS folders in the repo, but do not support them until v2. The iOS, macOS, and Linux folders still use the template ID `com.example.trakki`; change it when those platforms are set up.

### Release signing

`android/app/build.gradle.kts` reads the signing details from `android/key.properties`. If that file does not exist, the release build is signed with the debug key (Gradle prints a warning), so builds and CI still work without secrets. A debug-signed build cannot be published.

1. Make the keystore once, **outside the repo** (for example in `C:\Users\<you>\keys\`):
   ```
   keytool -genkey -v -keystore C:\Users\<you>\keys\trakki-upload.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias trakki
   ```
   `keytool` comes with the JDK (Android Studio has one in its `jbr\bin` folder).
2. Create `android/key.properties` (ignored by git, never commit it):
   ```
   storePassword=<keystore password>
   keyPassword=<key password>
   keyAlias=trakki
   storeFile=C:/Users/<you>/keys/trakki-upload.jks
   ```
   `storeFile` is relative to `android/app/` unless it is an absolute path. Use forward slashes.
3. **Back up the keystore file and both passwords** somewhere safe and separate (a password manager plus an offline copy). If they are lost, the app can never be updated under the same ID.

## 15. Decisions log

| Decision | Reason |
|---|---|
| Flutter | One codebase, Android now and iOS later |
| Drift over Hive or Isar | Finance data is relational and needs queries, joins, and migrations |
| Riverpod | Testable and works well with streams |
| Integer centavos | Exact money math |
| Derived totals | One source of truth, no drift between screens |
| Bundled fonts | The app must work offline |
| Supabase later | Postgres suits finance data better than a document store |
| Backup restore replaces, never merges | Merging two phones' data needs sync rules (12); replacing is easy to explain and to test |
| `file_picker` over `file_selector` | `file_selector` 1.1.0's Android release build fails on Flutter 3.50 (lint crash) |

## 16. Backup and restore

A backup is one file the user saves anywhere (Drive, Files, a chat with themselves) and can restore on this phone or another one. It is how data moves between phones until sync (12) exists. A CSV export of transactions is for spreadsheets only and cannot be restored.

### The backup file

- Plain JSON text, **not encrypted**. The UI says so next to every place that makes one.
- Top level: `"format": "trakki-backup"`, `"formatVersion"` (1), `"schemaVersion"` (the database schema it came from, now 7), `"appVersion"` (`AppInfo.version`), `"exportedAt"` (UTC ISO-8601), and `"tables"`: one list per table (`app_settings`, `income_sources`, `period_income`, `categories`, `period_budgets`, `allocations`, `accounts`, `account_corrections`, `transactions`, `transfers`, `payday_answers`).
- Rows use the database column names (snake_case) and keep their `id`, `created_at`, and `updated_at`, so a restored phone has the same records as the old one (and sync can match them later).
- **Live rows only.** Soft-deleted rows are left out and `deleted_at` is never written, so a deleted transaction does not come back.
- **Inputs only, never totals.** Money is integer centavos and percentages are basis points; there are no `double`s. Nothing calculated (category totals, unallocated, dashboard numbers) is in the file: it is all calculated again after a restore.
- Classes: `BackupDocument` and one row class per table (`domain/backup/backup_document.dart`).
- File name: `trakki-backup-YYYY-MM-DD.json` from the phone's local day (`BackupFileNames`).

### Checking a file

`BackupParser.parse` (`domain/backup/backup_parser.dart`) never throws. It returns `BackupValid(document)` or `BackupInvalid(problem, detail)`, and refuses:

- a file over 20 MB (`BackupFormat.maxBytes`, counted in UTF-8 bytes, and also checked before reading); a leading BOM is allowed;
- text that is not JSON, or JSON without the `trakki-backup` marker;
- a newer `formatVersion` or `schemaVersion` than the app knows ("update the app"), or a version below 1;
- a missing table; a missing field or one of the wrong type; an unknown enum value (`rate_quantity` in a schema 6 file included);
- in a schema 1 to 5 file, a negative rate, a quantity outside 0 to 31, or a unit label over 20 characters: `schemaSteps[5]` checks them, because those fields then leave the file;
- duplicate ids in a table, and duplicates of a live unique key (one budget per period, one allocation per period and category, one income row per period and source, one received pay and one answer per source and payday), so an insert can never fail on an index;
- a row that points at a missing category, income source, or account;
- paydays that break the rules in 11, paydays without `paydays_from`, a `period_income.paydays` other than 1 or 2, or a transaction with a payday but no income source;
- a correction of zero, a savings deposit with an account, a transfer of 0 or less, or one with the same account twice;
- a negative amount where the database forbids one, a transaction amount of 0 or less, a percent above 100%, workdays outside 0 to 31, a bad `YYYY-MM` key or `YYYY-MM-DD` date, a bad timestamp, `ends_in_period` before `starts_in_period`, an expense without a category or an income with one;
- not exactly one settings row, an unknown currency, an unknown Appearance choice, a start day outside 1 to 28;
- a category name, account name, note, or profile name that is too long. The profile name may have up to 30 characters here, more than the 15 a user can type now (see 11).

**One value is changed instead of refused:** an income source name over 30 characters. Setup once saved names of any length, so `IncomeValidator.shortenName` cuts it to 30 and the rest of the file restores as it is. The cut is between code points and drops a trailing space. An empty income name is still refused. Do not give other fields this leniency.

Unknown icon and color keys are accepted, because screens already fall back; otherwise a backup from a newer app with a new icon would fail here. `BackupMessages.forProblem` turns each problem into one plain sentence that ends "Nothing was changed."

**Older files: upgrade steps.** `BackupUpgrades.schemaSteps` and `formatSteps` (`domain/backup/backup_upgrades.dart`) map a version `n` to a function that turns the raw JSON of version `n` into `n + 1`. A step also gets today's date, from `RestoreBackup`'s clock. The parser runs them from the file's version up to the current one before checking any row. `schemaSteps[1]` gives the settings row an empty `profile_name`, so a schema 1 backup restores in full, with no name. `schemaSteps[2]` gives it the `theme_mode` `system`. `schemaSteps[3]` adds the two empty account tables and gives every transaction a null `account_id`. `schemaSteps[4]` adds the empty `transfers` table. `schemaSteps[5]` makes the same conversion as the migration to schema 6 (see 7) and removes the four rate and quantity fields. `schemaSteps[6]` adds the empty payday fields and `payday_answers`, and clears every transaction's `income_source_id`, as the migration to schema 7 does. `formatSteps` is empty: the file's own layout is still version 1. A test fails when a version between 1 and the current one has no step, so **every future schema bump (7, Migrations) also adds a backup upgrade step**.

### Restoring

- `RestoreBackup.pick()` asks `BackupFileService` for a file and parses it: `RestorePicked` (with a `BackupPreview`: counts, `exportedAt`, `appVersion`), `RestoreCancelled`, or `RestoreRefused(problem)`. Nothing is written yet.
- `RestoreBackup.restore(document)` calls `BackupWriter.replaceAll` (`data/backup/backup_restorer.dart`) in **one Drift transaction**: it deletes every row of all eleven tables (children first), then inserts the file's rows (parents first). A failure anywhere rolls back, so the old data stays exactly as it was.
- **This is the one hard delete in the app.** Everywhere else deleting means `deleted_at`. Soft-deleted rows are removed too, so they cannot clash with the restored rows.
- A restore always saves `onboarding_done = true`: a restored phone counts as set up, so the router keeps the shell open whatever the file says.
- After the transaction, outside it, `PreparePeriod` runs for today's period (from the restored start day). If that fails, the restore stays (`RestoreDone.periodPrepared` is false), and the shell sets the period up again as usual.
- Then the screen calls `dataEpochProvider.dataReplaced()` (see 10) and shows "Backup restored".
- Restore always replaces. It never merges.

### Making a backup and the CSV

- `BackupReader.readAll` (`data/backup/backup_exporter.dart`) reads all eleven tables in one transaction, live rows only, ordered by `created_at` then `id`.
- **Order after a restore.** The restore inserts rows in the file's order, so the new phone's insertion order differs from the old one. That never shows: every list orders by stored values and ends in `id` (see 7), and the file keeps every `id` and `created_at`, so each list comes back in the same order. `test/data/backup/backup_order_test.dart` checks this for 50 sets of random ids with tied timestamps and sort values.
- `CreateBackup` encodes it and shares it as `application/json`.
- `ExportTransactionsCsv` builds `TransactionsCsv.build` from the same read and shares it as `text/csv` (`trakki-transactions-YYYY-MM-DD.csv`). With no transactions and no transfers it shares nothing and returns `empty`.
- The CSV: UTF-8 with a BOM (so spreadsheet apps read ₱), CRLF line ends, header `Date,Type,Category,Amount,Note,Account,To account,Income source` (a new column goes last, so spreadsheets already in use keep working), oldest first (`occurred_on`, then `created_at`, then `id`). Amount is a plain decimal from `MoneyFormatter.plain` ("1760.00", integer math, no symbol or separators), always positive; Type says the direction. Archived categories and accounts keep their name; income has an empty Category, and Account is empty when there is none. A transfer has the Type `transfer`, no Category or Note, its From account in Account, and the other one in To account, which only transfers fill. Income source is the source's name for received pay, and empty for everything else. Corrections and expected pay are left out. Fields are quoted RFC 4180 style. **Formula guard:** a Category, Note, Account, To account, or Income source that starts with `=`, `+`, `-`, `@`, tab, or carriage return gets a leading `'`, so a spreadsheet never runs it as a formula. Date and Amount are never changed.

### Files on the phone

- `BackupFileService` (`domain/backup/backup_file_service.dart`) is the only way to share or pick a file. `PlatformBackupFileService` (`data/backup/platform_backup_file_service.dart`) is the only file that imports `share_plus`, `file_picker`, or `path_provider`; a test fails if any other file does. Tests use `test/support/fake_backup_file_service.dart`.
- **Share:** first delete leftover `trakki-backup-*` and `trakki-transactions-*` files, then write the new file to `<app cache>/exports/` and open the share sheet. The file is **not** deleted right after, because the app it was sent to may still be reading it. `exportLeftoversCleanupProvider` (started once by `TrakkiApp`) also deletes leftovers on every app start; errors there are ignored.
- **Pick:** the system document picker (`OPEN_DOCUMENT`), no storage permission. `file_picker` copies the file into the cache; `FilePicker.clearTemporaryFiles()` runs in a `finally` after every pick (picked, cancelled, too large, unreadable). A file over 20 MB is refused before it is read; text that is not UTF-8 counts as "not a Trakki backup".
- Nothing is written outside the app's cache, and the app still asks for no permissions (see 14).