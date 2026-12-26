# Trakki: Agent Guide

This file tells AI coding tools how to work on Trakki. `CLAUDE.md` imports this file, so keep the rules here and edit them in one place.

## What Trakki is

A personal finance tracker for Android (iOS later), built with Flutter. Users enter income, split each month into budget categories, log transactions, and see how they are doing against the plan. It works offline with no account (guest mode). Sign-in and cloud sync come later.

## Read these first

Before you write code for any task, read the docs that apply:

| File | Read it when |
|---|---|
| `docs/PRD.md` | You need to know what a feature should do |
| `docs/ARCHITECTURE.md` | You touch data, calculations, folder structure, or state |
| `docs/DESIGN.md` | You touch any UI |

If these docs and the code disagree, stop and ask. Do not guess. If you change behavior, update the matching doc in the same change.

## Commands

```
flutter pub get
dart run build_runner build   # after changing Drift tables or freezed models
flutter analyze
flutter test --concurrency=1
flutter run
```

Run `flutter analyze` and `flutter test` before saying a task is done.

## Hard rules

These come from the architecture. Do not break them.

1. **Money is an integer.** Use the `Money` type (centavos). Never use `double` or `num` for money. Percentages are basis points (30% = 3000). The one exception: `ChartScale` in `lib/shared/widgets/charts/chart_style.dart` turns centavos into `double` for chart plot positions only, because fl_chart needs it. Chart labels and tooltips still come from `Money`.
2. **Never store totals.** Category totals, remaining balances, unallocated amounts, and dashboard numbers are calculated from transactions and allocations.
3. **Every table has** `id` (UUID), `created_at`, `updated_at`, and `deleted_at`. Deleting means setting `deleted_at`. Queries ignore deleted rows. The one exception is a backup restore (`BackupRestorer`), which hard deletes every row and replaces it in one transaction. Nothing else may hard delete.
4. **Calculations go in `domain/calculators/`** as pure Dart with unit tests. Do not put math in widgets.
5. **Layers:** presentation uses domain, data implements domain. Only `data/` imports Drift. `domain/` imports no Flutter.
6. **Show money only through `MoneyText` or `MoneyFormatter`.** Never build a money string by hand.
7. **Savings is not an expense.** Saving less than the target is a problem. Saving more is not. Never show an "over budget" warning for savings.
8. **Nothing is hardcoded to an internship.** Names, rates, dates, and categories come from user data or templates.
9. **Never edit a shipped schema version.** Schema version 1 has shipped. Every schema change bumps `schemaVersion`, adds a migration step, saves a new dump in `drift_schemas/`, and adds a test that migrates from the previous version with data in it (see `docs/ARCHITECTURE.md` section 7, Migrations).
10. **Every list has a total order ending in `id`.** Sort by the meaningful column first (`sortOrder`, `occurred_on`, `created_at`, and so on), then by `id`, in every query that returns a list and every in-memory sort. Never rely on insertion order: a restored backup inserts rows in a different order. Categories use `compareCategories` (see `docs/ARCHITECTURE.md` section 7).

## Reusable components

This is the most important UI rule.

- All reusable UI lives in `lib/shared/widgets/`. The full list is in `docs/DESIGN.md` section 8.
- **Before building any UI, look in `shared/widgets/` first.** If a component exists, use it.
- Do not use raw `Card`, `ElevatedButton`, `TextField`, or `Text` for money in feature code. Use `AppCard`, `AppButton`, `AppTextField`, `MoneyText`, and the other `App*` components.
- If you build something that is used (or clearly will be used) in two or more places, put it in `shared/widgets/`, not in a feature folder.
- Shared widgets take data and callbacks as parameters. They do not read providers or touch the database.
- When you add a shared widget, also add it to the component table in `docs/DESIGN.md`.
- Widgets used by only one feature stay in that feature's `presentation/widgets/`.

## UI rules

- Use theme tokens for every color, spacing, radius, and text style. No hex codes, magic numbers, or inline `TextStyle` in widgets.
- The app has a light and a dark theme. Settings, Appearance picks System (follows the phone), Light, or Dark, and only `TrakkiApp` turns that into a theme: never read the phone's brightness anywhere else. In widgets, read colors with `context.colors` and text styles with `context.textStyles`, never `AppColors`, `AppDarkColors`, or `AppTextStyles.body`: those never change with the theme (a test checks it; confetti is the one exception). Every new color needs a light and a dark value in `AppPalette` and a contrast test. Pink text and icons on a surface use `accent`; `primary` is only for fills with `onPrimary` on them.
- Surfaces are neutral whites and greys, or charcoals in dark; pink is only the accent. Cards have a 1 dp `outline` border, which `AppCard` adds, and **no shadows** (see `docs/DESIGN.md` section 5). The app's only gradient is `AppGradients` on Home's Balance card; its light part must end before any text or icon (`BalanceShinePainter` measures them, so give it the key of anything you add to the card), and do not add others. Nothing has a shadow: the bottom tab bar has a 1 dp `outline` line on its top edge instead.
- Editable fields and calculated fields must look different. Use `AmountField` and `CalculatedField` as described in `docs/DESIGN.md` section 6.
- Icons are Phosphor glyphs from `AppIcons`, wrapped in `AppIcon`. Never import `package:phosphor_flutter` in Dart code: version 2.1.0 does not compile on Flutter 3.50 (see `docs/DESIGN.md` section 7). Category icons are saved as string keys.
- Font is Plus Jakarta Sans, bundled as an asset.
- Every screen needs an empty state, a loading state, and an error state.
- Warnings use an icon plus text, not just color. A selected `AppChoiceChip` is the one choice shown by color alone (solid pink, no check mark); it is still announced as selected. Do not copy this elsewhere.

## Screen rules

- Sort categories by `sortOrder`. Never rely on the order a repository returns.
- Error messages about over-allocation use `overAllocatedBy`, not the unallocated value.
- Screens that show a period must call `ensurePeriod` for it first.
- Screens that show one period use the shared `selectedPeriodProvider` and `PeriodHeader` from `features/shell/`, so every tab shows the same period. Do not add a second period state.
- Income has two totals that are never added together: expected (`totalIncome`, for Budget and Insights) and received (`receivedIncome`, for Home). An income transaction with an `incomeSourceId` is received pay, and `IncomeCalculator.oneOffIncome` leaves it out of the expected total. Set an `incomeSourceId` only through `PaydayActions`, or a salary counts twice.
- Which paydays are open, and what each should pay, comes only from `PaydaySchedule`, read through `paydayViewProvider`. Never store it. Receive pay, "Not yet", and "Skip" go only through `PaydayActions`; editing and deleting received pay go through `TransactionActions`.
- Write transactions only through `TransactionActions` (received pay: `PaydayActions.receive`, with the same checks), so every rule (no future date, no archived category, no archived account) is checked before the write.
- Get today with `DateOnly.today(clock)` (the phone's local day), never `DateTime.now()`. A provider that stays alive watches `todayProvider`, which follows a new day when the app comes back.
- Editable fields that show saved data pass it as `value` (`AppTextField`, `AmountField`, `CountField`). They sync only while unfocused, so a stream update never overwrites what the user is typing (a `readOnly` field, such as `DateField`, always syncs). Save on every valid change; never write invalid input.
- `AppTextField` drops focus when the keyboard closes or on a tap outside, and `AmountField` formats itself (commas while typing, two decimals on focus loss). Do not add this per screen.
- Save is enabled only when every field is valid. A field that shows an error never leaves Save enabled with an older value. Fields that report only valid input (such as `CountField`) also report their validity (`onValidityChanged`) for this. The one exception is "Start tracking" on setup step 6: it can always be tapped, and with a field that is not valid it saves nothing and scrolls to the first error (see `docs/DESIGN.md` section 10).
- Build a screen's numbers from one calculator result (such as `PeriodSummary`), not from separate streams added up in widgets.
- The tabs are Home, Budget, Activity, and Insights. Settings is not a tab: Home's profile circle pushes it, and Home stays highlighted there. The Add button shows only on Home, Budget, and Activity themselves.
- Home (the first tab, `overview` in the code) and Insights numbers come from `PeriodSummaryBatch` and `DashboardAggregator` (the same `PeriodSummaryCalculator` path as Budget), never added up in widgets. The range belongs to Insights and lives in `dashboardRangeProvider`, never in `selectedPeriodProvider`. It never changes Home, which is always the current period except for the Balance total: `Balance` takes received income and expenses from today's `PeriodResult` in the same batch, and its total and change from `AccountBalances`. "Recent" uses `DashboardView.recent`, and "Where it went" uses `DashboardView.currentTotals`. The "This week" card is the one exception: `WeekSpending` adds up expenses in Spending categories by calendar day, without savings. "Spent" has one definition, `PeriodSummary.totalSpent`, and the shares in "Where it went" come from `CategoryTotal.shareBasisPoints`.
- Home's bell and the Notifications list come only from `BudgetAlerts`, built from that same `PeriodSummary`. Never store them or any read state.
- A period's category list comes from `PeriodCategories.forPeriod` (Activity chips: `forActivityFilter`), not `watchActive`, so archived categories with history in the period still show.
- Create, edit, archive, and restore income sources only through `IncomeActions`. A source counts in a period only through its `period_income` row, and rows exist only from its first to its last period, so never show or count a source in a period where it has no row.
- Save the month start day only through `ChangeStartDay`, never `SettingsRepository.update` alone, so income sources keep counting in today's period when its key changes.
- An account's amount comes only from `AccountBalances` (typed amount + corrections + transactions with that account + transfers in - transfers out), read through `accountsViewProvider`. Never store it. An income source moves an account only through pay the user confirmed (`PaydayActions.receive`). Write accounts only through `AccountActions`: a new amount is saved as a correction (the difference), never as a transaction and never over the typed amount. The one exception is setup: `FinishOnboarding` adds the accounts and the income source typed there, with the same validators, in its one transaction. Its source asks about paydays only from the day after (`paydays_from`), because the typed amounts already include pay up to that day.
- A transfer is never a transaction. It moves only its two accounts' amounts, never their change (the Balance card's pill), and never enters a total, `PeriodSummary`, or "Recent". Write transfers only through `TransferActions`.
- A savings deposit never has an account, so the money stays in the Balance (`TransactionValidator` refuses one).
- Write categories only through `CategoryActions`, so every rule (name length, fixed kind, exact reorder list) is checked before the write.
- A category is Spending or Savings, and its actual always comes from transactions. The old rate × quantity kind is gone: its four columns stay in the database but are never read or written, and only `UnitCostConversion` (used by the schema 6 migration and the backup step) knows about it.
- Button and pill labels use the shared label style (`AppTextStyles.labelHeightBehavior`) and never get custom vertical padding or offsets.
- Set system bar styles only through `AppSystemBars`. Do not add a per-screen `SystemUiOverlayStyle`.
- Open sheets only through `AppBottomSheet` (above the whole shell, so the scrim covers the Add button and tab bar), and close them with `AppBottomSheet.close`, never `Navigator.pop`. Add every new sheet to `test/features/shell/sheets_above_shell_test.dart`. The one exception is setup's account sheet, which opens before the shell exists: `test/features/onboarding/setup_accounts_test.dart` checks it.
- Share and pick files only through `BackupFileService`, used by the backup use cases (`CreateBackup`, `RestoreBackup`, `ExportTransactionsCsv`). Only `lib/data/backup/platform_backup_file_service.dart` may import `share_plus`, `file_picker`, or `path_provider`; a test enforces it. Files go only to the app cache, and the app asks for no permissions.
- A provider that keeps state across screens (not auto-disposed) watches `dataEpochProvider`, so it resets after a backup restore.
- Illustration animations (the onboarding intro tour, and "You're all set!" below) run only while visible: they stop when their page is not current, when the app goes to the background, and on dispose. With reduce motion they show the finished frame and run nothing. Each tour page plays once, mascot included, then holds its finished frame with no clock running; it plays again only when the page or the app comes back. Only "Get started" fades into setup (`TourSetupFade`); never add transitions between the setup steps. The mascot's pictures (`assets/brand/guide_*`) are finished files: never edit them. Progress becomes a whole step first (`TourSteps`); never put a `double` through `Money`.
- "You're all set!" (`AllSetScreen`, `/all-set`) shows once, right after setup is saved. Only `OnboardingController.finish` raises `setupCelebrationProvider`, before the save starts, and it is never stored. Its clock pauses in the background and continues, so the confetti never replays. The pig never stops jumping: tests that open this screen must not use `pumpAndSettle`.
- The splash (`SplashGate`, `lib/features/splash/`) is the only other illustration animation. It plays once per cold start, above the router, the same before and after onboarding: the peeking pig and the letters pop in, 1 second in all. With reduce motion it is the finished logo, still. Only `main` turns it on (`TrakkiApp(showSplash: true)`), so widget tests use plain `TrakkiApp()`. Its times live in `AppSplashMotion`. It holds the first frame until the saved settings are read, reduce motion included, so the wrong theme never shows. `AppNightMode` tells Android 12 and later the chosen theme for the native splash; older versions follow the phone. Android's native splash is only the background color, the same as `surface0`: change `values/colors.xml` with `AppColors.surface0`, and `values-night/colors.xml` with `AppDarkColors.surface0`, and never put a picture on it. Keep `splash_empty.xml`, or Android 12 and later show the launcher icon. Never put a style in `values-night`, only colors and bools, and do not remove `forceDarkAllowed` (see `docs/ARCHITECTURE.md` section 14).
- Every schema change also adds a backup upgrade step in `BackupUpgrades.schemaSteps` (see `docs/ARCHITECTURE.md` section 16); a test fails without it.

## Code style

- Follow the lints in `analysis_options.yaml`. Fix warnings instead of silencing them.
- Prefer `const` constructors.
- Name files in `snake_case`, classes in `PascalCase`, and providers with a `Provider` suffix.
- Keep widgets small. If `build()` goes past about 80 lines, split it.
- Prefer immutable models.
- Comments explain why, not what. Do not leave commented-out code.
- Do not add a package without telling me why it is needed. Check whether an existing package already covers it.

## Testing

- **Always run the full test suite in one process with `flutter test --concurrency=1`.** Never split it or run it in parallel. This overrides any other instruction about splitting slow runs. Running only the changed files first is fine, but it does not replace the full run.
- Every calculator and the `Money` type need unit tests, including the edge cases listed in `docs/ARCHITECTURE.md` section 9.
- Every new shared widget gets a basic widget test.
- Fix a bug by writing a failing test first when practical.
- In widget tests, do at most one database write per `tester.runAsync` and pump between writes, and close the database only after the widget tree is disposed and pumped.
- In widget tests, register cleanup with `addTearDown` as soon as each part exists, using `test/support/app_test_cleanup.dart`: `closeDatabaseOnTearDown` right after the database is opened, and `unmountOnTearDown` right after every `pumpWidget`. Tear-downs run in reverse order, so the tree is disposed and pumped before the database closes. A failing test skips the rest of its body, so cleanup only at the end of the test leaves the next test hanging.

## How to talk to me

I want to understand what you did, not just see the code.

- **Explain every change in simple terms.** Plain language, short sentences, no unexplained jargon. If you must use a technical word, say what it means in a few words.
- Say **what** changed, **why**, and **what it means for the app**. Two to five sentences or a short list is enough.
- Mention the files you touched, briefly.
- If I need to do something (run a command, add a font file, change a setting), say so clearly at the end.
- **Never tell me to use `flutter run` on my phone.** Phone checklists must use `flutter build apk --release`, then `adb install -r build/app/outputs/flutter-apk/app-release.apk`, so my data is kept.
- If something is uncertain or you made an assumption, say so. Do not hide it.
- Do not pad answers with praise or long summaries.

## Commit messages

- Give **exactly one** commit message for every change or update.
- Format: `<type>: <description>`
- Types: `feat`, `fix`, `refactor`, `style`, `docs`, `test`, `chore`, `perf`
- Description: lowercase, present tense, no period at the end, under 72 characters.
- One line only. No body, no scope, no emoji.
- Put it at the very end of your response, in a code block.
- Do not run `git commit` or `git push` unless I ask you to.

Examples:

```
feat: add monthly budget allocation screen
fix: stop savings from showing an over budget warning
refactor: move money formatting into shared MoneyText widget
docs: add reusable component list to design doc
```

If one task touches unrelated things, tell me it should be split into separate changes, then give one message for each separate change.

## Do not

- Do not use `double` for money.
- Do not add shadows to cards, or borders by hand: `AppCard` draws its own.
- Do not hardcode colors, sizes, or text styles.
- Do not duplicate a widget that already exists in `shared/widgets/`.
- Do not store calculated totals in the database.
- Do not edit a database migration that has already shipped. Add a new one.
- Do not add sign-in, sync, or backend code until the PRD says so.
- Do not commit secrets, keystores, or API keys.

## Definition of done

A task is done when:

1. It matches `docs/PRD.md` and follows `docs/DESIGN.md`.
2. It uses existing shared widgets where they exist.
3. `flutter analyze` is clean and `flutter test` passes.
4. New logic has tests.
5. Docs are updated if behavior or structure changed.
6. You have explained the change in simple terms and given one commit message.