# ARCHITECTURE.md

How Trakki's code is structured, and why. Rules and formulas live in `CLAUDE.md`, visuals in `DESIGN.md`, product scope in `PRD.md`.

This file describes the **Stage 1 design** (general plans and custom categories). Since Phase 3b, every screen runs on it; see the phase table at the end for what is still to come.

## Layers

```
features/  screens, widgets, feature providers   (Flutter)
   │ read providers, send user input
   ▼
data/      Drift tables, repositories, backup,    (Flutter + Drift)
           shared providers, id generator
   │ map rows to domain models
   ▼
domain/    models, calculation engine, presets,   (pure Dart, no Flutter)
           validation, IdGenerator and Clock interfaces
core/      theme, formatters, messages, router, shared widgets
```

- **Dependencies point down.** `features` uses `data` and `domain`; `data` uses `domain`; `domain` uses nothing but Dart. `core` is shared UI and may use `domain`.
- **`domain`** holds every number Trakki shows. The engine lives in `lib/domain/plan/` (barrel `plan_domain.dart`). `calculatePlanMonth` turns a month's inputs, the plan's categories and the month's entries into a `MonthResult` (budgets, actuals, statuses, issues, `leftToSpend`). Summaries, alerts, the donut split and month health are built from `MonthResult`s. Everything here is unit tested without Flutter.
- **`data`** is the only layer that knows about Drift. Repositories expose streams of domain models and methods that validate, stamp timestamps and write. Shared providers combine those streams into `PlanMonthView`s (month + span + entries + result), so every screen updates live. The storage lives in `lib/data/plan/` (tables, repositories, backup format 2) and `lib/data/ids/` (UUID generator, system clock); `app_state` stays in `lib/data/tables/`.
- **`features`** display domain results and send input back through repositories. They never calculate.

### Main features

| Feature | Screens |
|---|---|
| `onboarding` | Intro slides |
| `setup` | Preset, dates, income, categories, split, review, welcome |
| `dashboard` | Hero, KPIs, donut, By category list, charts, alert banner |
| `months` | Month list grouped by year |
| `month_detail` | Income, fixed and per-day costs, split, itemized categories |
| `categories` | Category list and category editor (opened from Settings) |
| `settings` | Plan, Categories, Data (backup, import, reset), App |

## Data model

All ids are UUID v4 strings. All timestamps are UTC epoch milliseconds. Money is integer centavos. Percentages are integer hundredths of a percent. Dates are `YYYY-MM-DD` text.

**Sync fields on every table except `app_state`:** `id` (primary key), `created_at`, `updated_at`, `deleted_at` (null while live).

Table names are permanent: `plan_months` and `plan_entries` were named to sit beside the old `months` and `entries` in schema 3, and keep those names.

| Table | Columns (besides sync fields) | Notes |
|---|---|---|
| `plans` | `name`, `start_date`, `end_date?`, `income_mode`, `default_monthly_income?`, `default_daily_rate?` | One live row in Stage 1 |
| `categories` | `plan_id`, `name`, `kind`, `color`, `icon`, `position`, `default_pct?`, `default_amount?`, `rate_per_day?`, `monthly_cap?`, `archived_from?` | `color` and `icon` are tokens; `archived_from` is a month key such as `2027-02` |
| `plan_months` | `plan_id`, `year`, `month`, `income_mode`, `monthly_income?`, `daily_rate?`, `workdays` | Unique (`plan_id`, `year`, `month`) |
| `month_categories` | `month_id`, `category_id`, `pct?`, `amount?`, `days?` | One row per category in that month; unique (`month_id`, `category_id`) |
| `plan_entries` | `month_id`, `category_id`, `date`, `note`, `amount` | Never for `perDay` categories |
| `app_state` | `key`, `value` | Device-only: intro seen, dismissed alerts, last used category. Not backed up, not synced |

- **A category is part of a month when that month has a live `month_categories` row for it.** That one rule covers adding a category from the current month on (only current and later months get rows), archiving (rows from `archived_from` on are soft-deleted) and history (past rows stay).
- **Archive month** (rule in `CLAUDE.md`): removing a category that has entries archives it from the current month. If the current month already has entries in it, it is archived from next month instead; more generally, from the month after the last current-or-later month with entries, so no entry disappears from its month. A category with no entries is soft-deleted.
- New months get a row for every live, non-archived category, with the category defaults.
- Foreign keys have no cascades: rows are soft-deleted on their own. "Reset all data" is the one hard delete and clears tables child-first.

## Sync-ready rules (Stage 1)

These keep Stage 2 sync possible without another data migration:

- Ids are created on the device (`IdGenerator`), so a record keeps its id from creation onward, including in backups.
- Every write sets `updated_at` from the injected `Clock`. This is enough for Stage 2 to find changes since the last sync.
- Deletes set `deleted_at` instead of removing the row, so a delete can be synced. Undo clears `deleted_at`, so the entry keeps its id.
- Repositories filter `deleted_at IS NULL` on every read, through shared query helpers. Each repository has a test that deleted rows never come back.
- Unique keys include soft-deleted rows, so a deleted row is revived instead of inserting a second one.
- Per-category month values are separate rows (`month_categories`), so two devices editing different categories of the same month don't conflict.
- Not in Stage 1: a sync queue, device ids, server time, purging deleted rows, and what "Reset all data" means for an account. Stage 2 decides these.

## Storage and backups

- **Fresh start.** The internship-only version was never released, so its data isn't migrated. Phase 3a adds the new tables next to the old ones (schema 3). Phase 3b removes the old ones: schema 4 drops every table, including `app_state`, and creates the new schema. A dev device sees the intro and setup again.
- **Schema snapshots.** From schema 4, each schema version is saved in `drift_schemas/` with `dart run drift_dev schema dump lib/data/app_database.dart drift_schemas/`, and `dart run drift_dev schema generate drift_schemas/ test/generated_migrations/` makes the helpers `test/data/schema_upgrade_test.dart` uses. Run both after every schema change, so every future migration gets a real migration test.
- **Backup format 2.** JSON with the plan, categories, months with their `month_categories`, and entries, all with ids and timestamps. Soft-deleted rows are left out. Import checks every value and replaces all data in one transaction. Version 1 files (internship-only) are refused with a plain message: "This backup is from an earlier test version of Trakki and can't be imported." Files from a newer version are refused as today.

## Key decisions

| Decision | Reason |
|---|---|
| Categories are data, not an enum | Users add, rename and remove them |
| Four kinds: `savings`, `percent`, `fixedAmount`, `perDay` | Covers presets and today's commute with one formula |
| A `perDay` budget is its cap, clamped to what is left | Exact parity with the original commute rule (rate 50 × 10 days gives a ₱500 commute budget) |
| Fixed amounts above income are an error, caps only clamp | A fixed amount is a commitment; a cap is only a ceiling |
| Fixed-costs error waits until income is set | A new plan with rent filled in shouldn't start in an error state |
| `fixedAmount` gets no near-limit warning | Paying rent exactly is normal, not a warning |
| Full fixed income in partial months, editable | Allowances and salaries are usually paid per month |
| Income mode stored per month, changes apply from the current month on | Past months keep their history |
| New categories apply from the current month on; removing archives them | History never changes silently, and entries are never lost |
| Percentages stored as integer hundredths | Exact math, and the same result on every device |
| Colors and icons stored as tokens | The palette can be tuned or given a dark theme without a data migration |
| Own UUID v4 generator with `Random.secure()` | No new dependency for about 15 lines of code; tested for format and uniqueness |
| `IdGenerator` and `Clock` are injected | Deterministic tests, and one place to change for Stage 2 |
| Dashboard range: whole plan with an end date, otherwise last 6 months | Totals over years of an open-ended plan stop meaning much |
| By category list replaces the budget-vs-actual chart | Same numbers, easier to read with up to 8 categories; each row keeps a progress bar |
| Fresh start instead of migration | Only development test data exists; migration code would never run for a real user |
| Frozen copy of the internship-only calculator in tests | Proves the Intern preset gives exactly the original numbers |
| Brand pink `#BE185D`, never a category or status color | Piggy-bank brand, 6.04:1 with white text, and no confusion with categories or errors |

## Phase plan (Stage 1)

Each phase ends with `flutter analyze` and `flutter test` passing, a summary and one commit. Stop after each phase for review.

| Phase | Scope | Commit message | Status |
|---|---|---|---|
| 1 | Docs: CLAUDE.md rules and worked examples, DESIGN.md brand, palette, icons and Dashboard, PRD.md fresh start and presets, this file | `docs: define stage 1 plans, categories and pink brand` | Done |
| 1b | Apply pink brand theme: theme constants (primary `#BE185D`, primary tint `#FDF2F8`), Family Support moves from pink to violet, remove indigo, contrast tests for brand and palette | `style: apply pink brand theme` | Done |
| 1c | Borderless cards: no outline in the card theme, no boxes or outlines nested inside cards (spacing and inset dividers instead); outlines stay on input fields and focus rings. Its soft card shadow was removed again in 1d. Theme tests that no card or widget draws its own border | `style: make cards borderless with a soft neutral shadow` | Done |
| 1d | Flat cards: page background `#F1F5F9`, cards flat white with no shadow, border or tint. Text on the page uses "Muted text on tint" or darker; calculated tint `#E2E8F0`; error red `#C81E1E`. Contrast tests for the page background and a whole-app test that text on the page is at least 4.5:1 | `style: make cards flat on a tonal page background` | Done |
| 1e | Type and number fit: labels and captions 500 with tabular figures, captions 13 (the "auto" chip stays 12), buttons and chips 500, KPI value 24, daily-rate field 28, chart tooltips 13. Long amounts switch to compact form when they don't fit (KPI cards, donut centre, heroes), with the full amount in the semantic label. Donut centre box 160, legend with fixed right-aligned money and share columns, Commute budget and cost stack when they don't fit. Large-text layouts from 1.3. Fit tests at text scale 1.0 and 1.3 with the real font | `style: fit type and long amounts at every text size` | Done |
| 2 | Domain engine next to the old one: plan, categories, kinds, calculator, issues, split, summary, alerts, health, presets, open-ended months, `IdGenerator`/`Clock` interfaces. Frozen legacy calculator and equivalence tests | `feat: add plan and custom category domain engine` | Done |
| 3a | New Drift tables with sync fields (schema 3), repositories with soft deletes and timestamps, UUID generator with format and uniqueness tests, backup format 2 codec. Tested, not yet used by the app | `feat: add plan storage with stable ids and soft deletes` | Done |
| 3b | Switch the app to the new model at Intern parity, schema 4 fresh start (drop old tables), backup 2 in Settings, refuse version 1 files, remove the old enum, settings and tables | `feat: switch app to plan storage and custom categories` | Done |
| 4 | Fixed monthly income mode, per-month mode, ongoing months and backfill | `feat: support fixed monthly income and ongoing months` | To do |
| 5 | Categories screen and editor: add, rename, color and icon pickers, reorder, archive | `feat: let users add, edit and archive categories` | To do |
| 6 | Presets in setup ("Set a monthly cap" and "Enter an amount" prompts), onboarding copy | `feat: add plan presets to setup` | To do |
| 7 | Dashboard for any number of categories: range label, new KPIs, By category list with progress bars, remove budget-vs-actual chart | `feat: adapt dashboard to any number of categories` | To do |
| 8 | Accessibility, empty states, widget tests with 2 and 8 categories, final docs sync | `test: cover custom categories across key flows` | To do |

## Stage 2 outlook

Optional accounts, email and Google sign-in, a profile in Settings, account deletion and local-first sync through a backend chosen in the Stage 2 proposal (see `PRD.md`). Stage 1's ids, timestamps, soft deletes and repository boundary are what that work builds on.
