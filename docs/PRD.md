# Trakki: Product Requirements (PRD)

Status: Draft v1
Platform: Android first, iOS later
Related docs: ARCHITECTURE.md, DESIGN.md, AGENTS.md

---

## 1. Overview

Trakki is a personal finance tracker for people with a small, regular income such as an allowance, an internship stipend, a salary, or freelance money. The user sets a budget for each month, logs what they actually spend and save, and sees how they are doing against the plan.

It started as an Internship Finance Tracker for a six-month internship. Trakki generalizes that idea: nothing is hardcoded to an internship, a date range, a peso amount, or a fixed set of categories. The original internship setup is not a starter template, but everything it needs (daily pay, a commute budget) can be set up by hand.

## 2. Goals

1. Let anyone plan a monthly budget from their income in under two minutes.
2. Make logging a transaction fast (a few taps).
3. Show clearly, at any time, how actual spending compares with the plan.
4. Work fully offline, with no account required.
5. Stay simple enough that a first-time budgeter is not overwhelmed.

## 3. Non-goals (for v1)

- Bank or e-wallet syncing.
- Multi-user or shared budgets.
- Investment tracking, debt tracking, or bill reminders.
- Multiple currencies inside one budget.
- Cloud sync and sign-in (planned, see Section 10).

## 4. Target users

- Students and interns living on an allowance or stipend.
- Early-career workers on a salary.
- Anyone who wants a plain, no-nonsense way to split income into categories.

Primary persona: an intern who gets paid per day worked, supports family, commutes on workdays, and wants to know if she is on track to save.

## 5. Core concepts

| Term | Meaning |
|---|---|
| Income source | Where money comes from. Has a pay model (fixed or per day), paydays, and an account it goes to. |
| Expected pay | What an income source should pay in a period. The budget is planned with it. |
| Received pay | Pay the user confirmed has arrived (6.18). The only pay that moves an account. |
| Budget period | One budget cycle, a calendar month by default. The user can choose which day of the month a period starts on. |
| Category | A bucket for the money. Has a kind (see 6.3). |
| Allocation | How much of a period's income is assigned to a category. Either a percentage or a fixed amount. |
| Transaction | A single logged income or expense with date, amount, category, account, and optional note. |
| Account | A place the user keeps money, such as Cash, GCash, or a bank (6.16). Never connected to a bank, and nothing to do with signing in (section 10). |
| Transfer | Money moved between two accounts (6.17). Not a transaction, and never income, an expense, or savings. |
| Balance | The total of all accounts (6.12). |
| Unallocated | Income not yet assigned to any category. |
| Template | A starter set of categories and allocations chosen at onboarding. |

## 6. Features

### 6.1 Onboarding and guest mode

- Every cold start (the app was fully closed) shows a splash while the app loads underneath. It is the same before and after onboarding: the logo, a pig peeking over the word "Trakki", pops in, and after 1 second in all the app shows. Coming back from the background never replays it. Before it, while the app starts, the screen is plain light grey, or near-black in the dark theme (6.9). On Android 11 and older that plain screen follows the phone, not the Appearance setting. A tap skips the splash. With reduce motion it is the finished logo, still, for 0.6 seconds. Details are in DESIGN.md section 10.
- No sign-in at launch. The user goes straight into the app.
- First run opens with a short intro tour of three pages: Welcome, "Plan every peso", and "Track as you go", each with a small animated illustration. The mascot greets the user on the first page. On the other two, sample cards show how the app works, with the mascot beside them. Each page plays once, then everything on it stays still; it plays again when the user comes back to the page or the app. The user can swipe, tap Next, or Skip to setup. "Get started" on the last page fades into the first setup step. The tour is not saved: closing the app before setup is finished starts it again from page 1.
- Then setup has six steps, one question per screen, each showing "Step 1 of 6" and so on:
  1. Name (optional, see 6.13).
  2. Currency (default PHP; the list is in section 7).
  3. Budget period start day (default 1): the user taps a day from 1 to 28 on a calendar grid, with the hint "Your budget resets on this day, like payday." Below it, "Your budget month" shows the first and last day of the current period for that day, and "Starts again every 15th".
  4. Starter template, with the hint "How your money gets split. You can change it later." 50/30/20 is pre-selected. Each one says its percentages in words and shows them as a small bar in the category colors (Blank has no bar).
  5. Accounts (6.16): "Where is your money?", with the hint "Type how much is in each one." It starts with one account, Cash, at zero. The user can add more, rename them, pick an icon, type an amount, and remove any of them, Cash included. The names and amounts follow the rules in 6.16, and zero is fine. The total shows while there is an account.
  6. One income source: name, pay model, payday, amount or daily rate, and the account it goes to. The pay model starts on Fixed; the template never changes it. Payday starts on "No set date" and "Goes to" on "None", with the same choices as in Settings (6.2); "Goes to" is hidden without accounts. "Start tracking" needs an amount or daily rate of more than zero and valid paydays: otherwise it shows an error and saves nothing. The name is at most 30 characters, as in Settings, and a longer one saves nothing either. A name left blank is saved as "Salary". "I'll add it later" finishes setup without an income source and ignores anything typed on this step, but keeps the accounts.
- The amounts typed in setup already include any pay received up to that day, so Home never asks about a payday on or before the day setup is finished (6.18).
- There is no Skip button in setup. The name can be left blank, the accounts can stay as they are, and the income can be added later.
- Back goes to the previous step and keeps every answer. From step 1 it returns to the tour.
- There is no restore during onboarding. A user with a backup finishes setup first, then restores it in Settings (see 6.10).
- Nothing is saved before the last step. Finishing is all or nothing: if saving fails, nothing is saved and the user can try again.
- After a successful save, "You're all set!" shows once: the mascot jumps, confetti plays once, and "Go to Home" (or the system back button) opens Home. There is no way back into setup. It never shows on a later app start or after a restore; closing the app on it opens Home next time. With reduce motion the mascot stands still and there is no confetti.
- Templates in v1, in this order:
  - **50/30/20:** Needs 50%, Wants 30%, Savings 20%.
  - **With family:** Needs 50%, Family Support 20%, Wants 15%, Savings 15% (see 6.5).
  - **Blank:** no categories.
- All data lives on the device.

### 6.2 Income sources

The user can add more than one income source. Each has a pay model:

| Pay model | Monthly income formula | Inputs |
|---|---|---|
| Fixed | The fixed amount × number of paydays (1 or 2) | Amount per payday |
| Per day | Daily rate × number of workdays | Daily rate, and workdays entered for each period |

Rules:

- The daily rate is a default on the source. The number of workdays is an editable field for every period, because it changes month to month.
- Monthly income is calculated automatically and shown as a read-only field.
- One-off income (a gift, a freelance gig) is logged as an income transaction and counts toward that period's total income.
- A period's total income is the sum of all source income plus one-off income transactions in that period. This is the **expected** income: it counts from the start of the period, and received pay is never added to it (6.18).
- **Payday:** no set date, one day of the month, or two, such as the 15th and 30th. Days are 1 to 31, and a day past the end of a month means its last day. With two, the first must be the 27th or earlier, or both could fall on the last day of February. A source with no set date pays once a month. Sources from before paydays have no set date.
- **Goes to:** the account the pay goes to, or none.
- Changing a fixed source between one and two paydays asks for the new amount, starting from the same monthly total. It counts from the current month; past months keep theirs.
- **A period with no income** (no source entry and no one-off income) says so on Budget. The current period has a button that opens Income sources. A past period has no button, because a new source starts in the current period by default and would not fill the past one. It says to add income dated in that period instead.
- **First and last period.** Each source counts only from the month it started in until the month it was archived. Adding a source today never adds income to earlier months. When adding a source, the user picks the month it started in: today's period or up to 24 periods back, never later. Picking an earlier month gives each month from then on its own entry: a fixed source counts its amount in each, and a per-day source adds nothing until workdays are entered for that month.
- **Archiving** keeps the income of the current and past months, and the source is not added to new months.
- **Restoring** makes the source count again from the current month on. The months between archiving and restoring stay empty, because the app cannot know what was earned then. Income from that time can be logged as a one-off income transaction.
- Sources are managed in Settings: add, edit (name, paydays, and account), archive, and restore. The name is at most 30 characters, and the amount must be more than zero. The pay model cannot change after a source is created. A month's amount (fixed amount or daily rate) is changed on the Budget tab for that month only. There is no permanent delete in v1.

Not in v1: hourly pay, tiered pay, per-day rate overrides, and a daily work log. These come later (Section 9).

### 6.3 Categories

Each category has a name, an icon, a color, and a **kind**:

| Kind | Behavior | Example |
|---|---|---|
| Spending | Money going out. Actual comes from transactions. Warn when actual goes over the allocation. | Wants, Commute, Family Support |
| Savings | Money set aside. Actual comes from transactions. Warn only when the user is behind, never for saving "too much". | Savings |

Rules:

- Users can add, rename, recolor, change the icon of, reorder, archive, and restore categories in Settings. A name is at most 30 characters.
- A category's kind is chosen when it is created and cannot change, because it decides how its history is counted.
- Archived categories keep their history. A period still shows an archived category on Budget (labelled "Archived") when it has an allocation or transactions in that period, so the lines always add up to the totals. Activity keeps a filter for it while it has transactions in the period. It is not offered for new transactions, not copied into new plans, and otherwise shown only on Home and Insights, by the rules in 6.8. Restoring puts it at the end of the list. There is no permanent delete in v1.
- Categories are shared across periods, but each period has its own allocations.
- **Per-unit costs from before.** The app once had a third kind, rate × quantity (Commute: ₱220 × onsite days), whose cost was never logged. The update, or restoring an older backup, changes it once:
  - The category becomes Spending. Its name, icon, color, order, archived state, and budgets stay exactly as they were.
  - Each month with a cost above zero gets one expense in that category, with a note such as "8 onsite days × 220.00" and no account, so no account or Balance moves. A past month's is dated the 28th of the month its period starts in, the current month's on the period's first day.
  - A period that has not started gets no expense, because no expense can have a future date. Neither does a deleted category or budget.
  - Every period's Spent and each category's actual stay the same on Budget. A month that had only such a cost, with no income and no transactions, was left out of Insights before and now counts there (6.8).
- At least one Savings-kind category is recommended but not required.

### 6.4 Budget allocation

Each period has its own allocation for each category. "Income" here is the expected income (6.2), so the plan does not wait for a payday, and receiving a different amount does not change it.

- Each allocation is either a **percentage of the period's total income** or a **fixed amount**.
- The app shows the resulting peso amount next to every percentage, and updates it live.
- **Unallocated** = total income minus the sum of all allocations. The budget screen shows it, with total income and total allocated, whenever the period has at least one of: an income source entry (even at ₱0.00), a total income above zero, or a total allocated above zero. Otherwise all three are ₱0.00 and are hidden.
- A per-period toggle, **Add unallocated to savings**, adds whatever is left to the savings target. Default: on.
- **Validation:** if a change would make allocations add up to more than total income, show a clear error with the exact amount over, and block saving that change.
- If income later drops (for example, fewer workdays) and an existing plan becomes over-allocated, show a warning on the budget screen (a banner) and in Home's notifications (6.14). While a plan is already over, a change that makes the amount over smaller is allowed, so the user can fix it one step at a time. A change that keeps it the same or makes it bigger is blocked.
- New periods copy a plan by default, so the user does not rebuild it every month. The user can edit freely.
  - The copy happens the first time a period with no plan is opened.
  - Only the current period and past ones can be opened. Future months cannot be browsed and are never set up ahead of time (no plan copy, no income entries). Otherwise they would keep today's plan and rates even after the user changes them. A new month gets its plan and income when it becomes the current period.
  - It copies from the nearest period that has a plan, before or after. On a tie, the earlier period wins.
  - Archived categories are skipped.
  - A short message says which period the plan came from.
  - If no period has a plan yet, categories show "Not set".

### 6.5 The With family template, and the reference calculation

With family is for people who also support their family:

| Category | Kind | Default allocation |
|---|---|---|
| Needs | Spending | 50% |
| Family Support | Spending | 20% |
| Wants | Spending | 15% |
| Savings | Savings | 15% |

It splits the whole income, so nothing is unallocated. No template creates an income source: onboarding's last step does, from what the user enters.

**Reference calculation.** This plan is not a template. It is the example the calculation tests use, because it covers daily pay, a fixed amount, and leftover money. A user can build it by hand.

| Category | Kind | Allocation |
|---|---|---|
| Commute | Spending | Fixed ₱1,760 |
| Savings | Savings | 30% plus unallocated |
| Wants | Spending | 20% |
| Family Support | Spending | 30% |

With a daily rate of ₱700, 20 workdays, and ₱1,760 of commute logged:

- Income: 700 × 20 = ₱14,000
- Commute allocation: ₱1,760. Actual commute: ₱1,760.
- Savings 30% = ₱4,200. Wants 20% = ₱2,800. Family Support 30% = ₱4,200.
- Allocated total: ₱12,960. Unallocated: ₱1,040, added to the savings target, so the effective savings target is ₱5,240.

### 6.6 Transactions

- Fields: type (income or expense), amount, category (for expenses), account, date, optional note.
- Rules: the amount is more than zero. The date is today or earlier, never in the future. The note is at most 200 characters. An expense needs a category, and income has none.
- An expense can use any active category. Archived categories are not offered for new transactions; a transaction that already has one keeps it when edited.
- **Account:** "Paid from" for an expense, "Goes to" for income. The choices are the active accounts, then "None".
  - A new transaction starts on the last account used: the one on the newest logged transaction whose account is still active, otherwise the oldest active account. Received pay does not count, or every payday would switch it.
  - "None" moves no account. It is for money the typed amounts already include, such as an old expense: any transaction with an account moves it, whatever its date.
  - Editing keeps the transaction's own account, also one archived since, or None.
  - A savings deposit has no account, and the field is hidden for it: the money stays in the balance (6.12).
  - With no active account the field is not shown, unless the edited transaction already has one.
- **Where income is from:** with an income source, new income asks "Where is it from?" Nothing is chosen at first, and it cannot be saved until something is. A source makes it received pay (6.18). "Something else" makes it one-off income.
- Add from the Add button on Home, Budget, and Activity (Insights and Settings have none).
- List grouped by day for the viewed period (the same period as the Budget tab), filterable by All, Income, Transfers (only when the period has one, 6.17), or one category at a time. The filter resets when the period changes. With nothing logged, it says how to add something. A past period says to pick a date in that period.
- Edit and delete. Editing can change any field, including type (received pay keeps its type, source, and payday). Deleting asks for confirmation first, and is a soft delete (see ARCHITECTURE.md).
- Category totals are always calculated from transactions. Users never type a category total directly.
- A deposit into savings is logged as an expense-type transaction in the Savings category.
- A row shows its amount with a sign: income "+₱1,000.00" in the success color, a savings deposit "+₱500.00" in the normal text color, and every other expense "-₱250.00". A deposit is a plus because saving does not lower the balance (6.12). Archived savings categories count too. This is only how the row looks: the deposit is still an expense-type transaction everywhere else, the CSV included.

### 6.7 Category tracking

For each category in each period, the app shows: allocated, actual, remaining, and a progress bar.

| Kind | Remaining | Warning rule |
|---|---|---|
| Spending | Allocated minus actual | Near limit from 90% up to, but not including, 100%. At limit at exactly 100%, shown neutrally (not a warning). Over budget when actual exceeds allocated. |
| Savings | Target minus actual | Neutral progress during the period. "Behind target" is shown only after the period has ended. |

Warnings always use an icon and text, not only color.

### 6.8 Home and Insights

The four tabs are Home, Budget, Activity, and Insights. **Home** shows how the current period is going. **Insights** shows spending over time.

**Home** is always about the current period, except Balance, which is all the money in the user's accounts and carries over. From top to bottom: the greeting instead of a title (6.13), getting started (6.11), paydays to confirm (6.18), Balance (6.12), "Where it went": one card with a row per category (for the With family template this gives Needs, Family Support, Wants, Savings), each with its icon, name, total, and a bar in its color, and "Recent": the 3 latest transactions.

**Insights** starts with this week's spending (6.15). Below it, totals and charts work for any date range. Presets: This period, Last 3 periods, Last 6 periods, All time, Custom.

Figures for the selected range:

- Planned income
- Spent
- Saved

Charts:

1. Planned income per period (bar)
2. Spending by category per period (stacked bar)
3. Savings progress, cumulative (line)
4. Budget versus actual per category (grouped bar)

Everything updates immediately when any transaction, income, or allocation changes.

Rules:

- Spent and Saved are always shown, side by side, with Saved in the success color. Planned income is on its own row above them, with its amount the same size. The one big number on Home is Balance (6.12).
- Accounts change nothing on Insights or Budget: a transaction counts the same with any account or none.
- Planned income is the expected income (6.2), the same figure as on Budget, so it can be compared with the budgets and savings targets here. It shows for every range. Home's Income is a different number: money received (6.12).
- Spent counts Spending categories only. Saved counts Savings categories. Savings is never counted as spending, in the figures or in the spending chart.
- A bar in "Where it went" is the category's share of all the category totals in the current period, savings included. With nothing spent or saved, every bar is empty. With no categories, the card is not shown.
- "Recent" lists the 3 latest transactions dated in the current period, in Activity's order: newest day first, then the last one added. Each shows its category icon, its note (or the category name), category, date, and signed amount (6.6). Tapping one opens it for editing (6.6). "See all" opens Activity on the current period, and Back returns to Home. Transfers (6.17) are left out, because they are neither spent nor earned. With no transactions in the period, the card is not shown.
- **Active periods.** A period counts only if it has income above zero or at least one transaction. Empty months (for example ones created just by browsing to them) never count toward totals, and their plan is not counted as budget.
- **Range limits.** A range never ends after today's period and never starts before the first active period, so "Last 6 periods" with data in only two periods shows two periods. Inactive periods inside a range stay on the charts as zeros, so time is not skipped. A custom range picks a From and a To month, from 24 periods back up to today's period, with From not after To.
- An archived category appears only if it has an allocation or transactions in the current period (Home) or in a period of the range (Insights), after the active categories. Home marks it "Archived".
- The chosen range is Insights' own: it does not change Home, or the period shown on Budget and Activity, and it stays when switching tabs.
- If no period has any data yet, Home shows the getting-started card (6.11) instead of zeros, plus Balance once there is an account, and Insights says "Nothing to show yet".
- When the app comes back to the foreground on a new day, today, the week, and the current period follow.

### 6.9 Settings

Opened by the profile circle on Home (6.13). It is not a tab. Back returns to Home.

- Profile, the first row: the name, or "Add your name" without one. It opens the Profile screen (6.13)
- Currency (default PHP; the list is in section 7)
- Budget period start day
- Manage categories and income sources
- Appearance: System (default, follows the phone), Light, or Dark. It applies immediately to the whole app, system bar icons included, and stays after a restart
- Data: back up, restore from a backup, and export transactions as CSV (see 6.10)
- About, the last group: only the app version and build number, for example "1.0.0 (1)"

### 6.10 Backup, restore, and CSV export

- **Back up data** makes one file with everything in the app and opens the phone's share sheet, so the user can save it to their own cloud storage, Files, or send it to themselves. The file name has the date, for example `trakki-backup-2026-11-20.json`.
- The file is **not encrypted**. The app says so next to the backup and restore buttons: "This file is not encrypted. Keep it somewhere private, like your own cloud storage."
- **Restore from backup** lets the user pick a backup file. Before anything changes, a preview shows when the backup was made and how many transactions, categories, income sources, and accounts it has, with the warning "Restoring replaces everything on this phone. This cannot be undone. Back up first if you want to keep what is here." The user can back up the current data first from the same sheet, then choose "Replace all data".
- A restore **replaces all data**; it never merges. It is all or nothing: if anything fails, the phone keeps exactly what it had. Deleted transactions are not in a backup, so they do not come back.
- Restoring is only in Settings. On a new phone, the user finishes setup first (6.1), then restores. The backup replaces everything entered in setup: name, currency, start day, categories, accounts, and income.
- The profile name (6.13) is part of the backup. A backup made before the app had names restores in full and leaves no name. A name of up to 30 characters, from before the 15-character limit, still restores.
- The Appearance choice (6.9) is part of the backup, and restoring brings it back at once. A backup made before the app had it restores as System.
- Accounts, their corrections (6.16), and transfers (6.17) are part of the backup. A backup made before the app had accounts restores with none, and its transactions have no account. One made before transfers restores with none of those.
- Paydays, received pay, and the "Not yet" and "Skip" answers (6.18) are part of the backup. One made before paydays restores with no set dates, and all its income stays one-off.
- A backup that still has rate × quantity categories restores with them as Spending categories and their costs as expenses, exactly as the update does (6.3).
- An income source name over 30 characters, which setup once allowed, is shortened to 30 when it is restored. No other value is ever changed to fit: a category name or note that is too long still counts as damaged.
- A file that is not a Trakki backup, is damaged, is over 20 MB, or comes from a newer app version is refused with a plain message, and nothing changes.
- After a restore, every tab shows the restored data, and Budget, Activity, and Home go back to today's period.
- **Export transactions (CSV)** makes a spreadsheet file of every transaction and transfer (Date, Type, Category, Amount, Note, Account, To account, Income source), oldest first, and opens the share sheet. Account is blank when there is none, and an archived account keeps its name. A transfer has the type "transfer", no category or note, the From account in Account, and the other one in To account, which is blank for everything else. Every amount is positive, so a sum must first be filtered by Type. Income source is filled only for received pay. Expected pay and corrections are not in it, so its income rows add up to what really arrived. With no transactions and no transfers it says "No transactions to export yet." A CSV cannot be restored.
- All of this works offline and needs no permissions.
- Not included: encryption, automatic or scheduled backups, a "last backed up" date, cloud upload, importing a CSV, merging two backups, and other file formats.

### 6.11 Getting started

Home shows a card with three first steps until all three are done. Each step says "Done" or "To do", with an icon.

| Step | Done when | Opens |
|---|---|---|
| Add your income | There is an income source (archived ones count) or an income transaction | Income sources |
| Plan your budget | A category has a percent or amount above zero in any period (archived categories count) | Categories when there is no active category, otherwise Budget |
| Log your first expense | There is an expense transaction in any category, savings deposits included | The add transaction sheet |

- The steps are worked out from the saved data every time. Nothing about them is stored, so after a restore they follow the restored data.
- Every period counts, so a new month never brings the card back. Archiving never does either. Deleting can: without its only expense, the last step is to do again.
- A percent counts even while there is no income yet.
- With no data at all, the card is all Home shows under the greeting, plus Balance once there is an account. Adding accounts is not one of these steps, because setup asks for them (6.1). With some data, it sits above Balance. With all three done, it is gone.
- Going back from a screen a step opened returns to Home.
- Already done after onboarding: "Add your income" unless the user chose "I'll add it later", and "Plan your budget" with 50/30/20 and With family.

### 6.12 Balance

Home shows a card with the balance of all accounts (6.16), over the current period's income and expenses. It sits below the getting-started card, when that shows, and above "Where it went".

- **Balance** is the total of all active accounts. It carries over from month to month and never starts over.
- **Income** and **Expenses** are always about the current period. The range on Insights never changes them.
  - Income is the money **received** in the period: every income transaction dated in it, which is received pay (6.18) plus one-off income. It is not the expected income Budget plans with.
  - Expenses means the same as Spent (6.8): Spending categories.
- Balance is **not** Income minus Expenses. Transactions with no account count in those two but move no account (6.16).
- Savings deposits are not expenses and have no account, so money saved stays in the balance.
- A negative balance has a minus sign and a warning icon ("⚠ -₱320.00"), never color alone. A balance of zero has no warning.
- **The change** is in a small pill under the amount: "▲ ₱1,200.00 this period", or "▼" when the balance went down. It adds up what moved the active accounts with a date in the current period: transactions and corrections. A transfer (6.17), or adding, archiving, or restoring an account, is not a change, because that money was not earned or spent. At zero the pill is hidden.
- Tapping the card opens the Accounts screen (6.16). There is no edit button on it, and no other explanatory text.

| Situation | Shows |
|---|---|
| No period has any data, and no account | No card, only getting started (6.11) |
| No active account | "Add your accounts" in place of the amount, with no pill and no warning. Income and Expenses still show |
| An account, but no income or transactions (such as right after setup) | The balance, also at ₱0.00, and ₱0.00 for Income and Expenses |

### 6.13 Greeting and profile

Home greets the user in place of a screen title. The tab is still called Home.

| Phone's local time | Greeting |
|---|---|
| 5:00 to 11:59 | Good morning |
| 12:00 to 17:59 | Good afternoon |
| 18:00 to 4:59 | Good evening |

- Today's date ("Saturday, December 26"), small and grey, then the greeting with the name ("Good evening, Ana!") large and bold below it. When the greeting does not fit on one row it gets a little smaller, and only then wraps; it is never cut off. The phone's text size setting always applies. Without a name it is "Good evening!". Never a stand-in such as "User".
- The date and the greeting are right again when the app comes back from the background. They do not change while the app stays open on the screen.
- A profile circle to the right of them shows the first letter of the name, or a person icon without one. The notification bell (6.14) is beside it, at the far right.
- Tapping the circle opens Settings (6.9). Its first row opens the Profile screen, where the name can be added, changed, or removed. Saving, removing, and Back all return to Settings, and Back saves nothing. The Home tab stays highlighted on Settings and every screen opened from it, and none of them has an Add button.
- The name is optional, trimmed, and at most 15 characters when typed. Onboarding asks for it too (6.1). An older name of up to 30 characters keeps working until the user changes it.
- It is only a name on this phone: no photo and no sign-in.

### 6.14 Notifications

A bell at the top right of Home opens the Notifications screen: what needs attention in the current period.

- The list, in this order:
  1. The plan is over income: the same sentence as the banner on Budget, with the exact amount.
  2. Each category near its limit or over budget, in Budget's order, with the same status and wording as Budget (6.7).
- A category that is exactly used up is not listed. Savings is never listed.
- An archived category follows the same rule as Budget (6.3), labelled "Archived".
- It is always about the current period. The range on Insights never changes it.
- It is worked out from the saved data every time. Nothing is stored and nothing is marked as read: an item goes away when its cause does.
- The bell shows a dot while the list has items. Screen readers hear the count ("Notifications, 2 warnings"). While Home loads, or if it cannot load, there is no dot.
- Tapping an item opens Budget on the current period. Back returns to Notifications, and Back again to Home.
- With nothing to list, it says "Nothing needs your attention."
- A fixed plan with no income yet counts as over income, as on Budget. The starter templates use only percentages, so none of them starts out over income.
- These are not phone notifications, and the app asks for no permission.

### 6.15 This week

The first card on Insights: what was spent on each day of the calendar week around today, Sunday to Saturday.

- It shows the week's total, its dates ("Dec 20 - 26", or "Dec 27 - Jan 2" across two months), and one bar per day with the day name and date number under it.
- Today's bar is brighter and its labels are bold. There is no "Today" label. Days still to come are empty.
- Tapping a day shows its amount, and tapping it again hides it. A day with nothing spent has nothing to show.
- It counts expenses in Spending categories, archived ones included. Savings and income never count.
- It is always the current week. The range presets never change it, and it can cross two budget periods.

### 6.16 Accounts

Where the user keeps money, such as Cash, GCash, or a bank. The user types the amounts; nothing is connected to a bank. Opened by the Balance card on Home. It is not a tab: Home stays highlighted, and there is no Add button.

- The screen shows the total, then each active account with its icon, name, and amount, oldest first. The total is the same number as Balance (6.12).
- **What an account holds** = the amount typed when it was added, plus corrections, plus income that goes to it, minus expenses paid from it, plus transfers in, minus transfers out (6.17). It is worked out every time and never stored. Nothing else moves an account:
  - **Expected pay** does not. Pay moves an account only once the user confirms it arrived (6.18).
  - **Transactions with no account** do not. That includes every transaction from before the app had accounts, and the expenses made from old per-unit costs (6.3).
- **Add:** a name (1 to 30 characters), an amount of zero or more, and an icon.
- **Edit:** rename it, change its icon, or correct its amount. A correction saves the difference, dated today. It is not income or an expense: it changes the Balance and its pill, and nothing on Budget, Activity, or Insights. An amount left alone saves no correction.
- An account can go below zero when more is paid or transferred from it than it holds. It then shows a minus sign and a warning icon. A typed amount is never below zero, so credit cards are not covered.
- **Archive:** asks first, and says how much leaves the Balance. The account leaves the list, the total, and the choices for new transactions. Its transactions and transfers keep it. **Restore** brings it back with its amount. There is no permanent delete.
- With no accounts: "No accounts yet" / "Add one to see your Balance."
- New users type their first accounts in setup (6.1). Removing one there deletes it, because nothing is saved yet.

### 6.17 Transfers

Money moved from one account to another, such as GCash to BPI. Added with the Transfer button on the Accounts screen, which shows only with two or more active accounts.

- Fields: From, To, amount, and date. No note. From and To must be different, the amount is more than zero, and the date is today or earlier.
- **It changes only its two accounts.** With both active, the Balance stays the same. It is never income, an expense, or savings, and changes nothing on Budget, Insights, "Where it went", "This week", "Recent", or the pill on the Balance card. It does not make a month active, does not do a getting-started step, and does not count as the last account used.
- **Start values:** From is the last account used (6.6). To is empty, or the other account when there are only two. To never offers the From account. Choosing the To account as From swaps the two.
- **More than the account holds** is allowed. The sheet says where it goes: "GCash will go to -₱200.00." Lowering or turning around a saved transfer can do the same to its To account.
- **Fees** have no field. A fee is logged as an expense paid from that account.
- **On Activity** it is in the list of its day as "GCash to BPI", with no plus or minus, and never in Spent, Saved, or Income. It shows under All and under Transfers, a filter that is there only when the period has one. Tapping it edits or deletes it; deleting asks first and is a soft delete.
- **Archived accounts** are not offered for a new transfer. A saved one keeps its archived account and can still be edited or deleted. When only one side is archived, that changes the Balance, because the archived side is not in it, so the sheet says "BPI is archived, so changing this changes your Balance."
- **Renaming** an account shows its new name on every transfer, old ones too.

### 6.18 Paydays

On and after a payday (6.2), Home asks whether the pay arrived. Money reaches an account only when the user says so.

**One salary never counts twice.** Expected and received pay are two separate figures, and no total adds them together:

| | Expected pay | Received pay |
|---|---|---|
| Counts in | Budget, Insights | Home's Income, accounts and Balance, Activity, CSV |
| Never counts in | Home's Income, accounts, Activity, CSV | Budget, Insights |

One-off income, such as a gift, is in both columns, once in each. Example: ₱7,000 on the 15th and 30th into GCash, which holds ₱500.

| Day | What happens | Budget and Insights income | Home's Income | GCash |
|---|---|---|---|---|
| Dec 1 | The month starts | 14,000 | 0 | 500 |
| Dec 5 | A gift of 1,000 into GCash | 15,000 | 1,000 | 1,500 |
| Dec 15 | 6,800 arrived and is confirmed | 15,000 | 7,800 | 8,300 |
| Dec 20 | The pay is deleted: the card returns | 15,000 | 1,000 | 1,500 |
| Dec 20 | Confirmed again, 6,800 | 15,000 | 7,800 | 8,300 |
| Dec 30 | 7,000 confirmed | 15,000 | 14,800 | 15,300 |

**The card on Home**

- One per payday to confirm, above the Balance: the source's name, the payday, the expected amount, and the account. The two oldest show, then "Show 3 more". There is no "confirm all".
- "Received" saves it at once, dated the payday. Tapping the card opens a sheet to change the amount, account, date, or note first.
- "Received" opens that sheet when something has to be decided: there is no amount yet, the source has no account or an archived one, or the account may already include the pay.
- "Not yet" hides it until the next day, also after a restart.
- Every missed payday keeps its own card, also one in a past month. "Skip this payday" in the sheet stops asking about it. The budget does not change.
- It never asks about a payday from before the source was added, its paydays were set or changed, or it was restored. So nothing is asked about paydays from before the update. For the source made in setup, it asks from the day after: a payday on the day itself is already in the typed amounts. If that pay comes later that day, the user logs it with the Add button.
- It never asks for more pay than a month has paydays. Received on the 15th and then moved to the 20th, a source is not asked about again that month.
- An expected amount of zero has no card.

**Does the account already include it?** If the account was added or corrected on or after the day the pay arrived, the user may have typed the amount with the pay in it. The sheet then asks "Does GCash's amount already include this pay?" "Yes" saves the pay with no account, so the Balance stays the same. Nothing is chosen at first.

**Early pay, and sources with no set date.** The Add button, Income, then the source (6.6). With paydays set it asks which one: any still to be confirmed, any other one not received in this or the last month, or the next one. That payday never asks again. Early pay counts on Home in the period it arrived in, and on Budget in the period of its payday. A source with no set date can be received any number of times.

**Another amount than expected.** Budget keeps the expected amount, and the sheet says so. To plan with the real one, the user changes that month's amount on Budget. A bonus is best logged as one-off income.

**Per-day sources.** The amount is the daily rate × the month's workdays. Two paydays split the workdays, and the first gets the extra one: 21 days at ₱700 is ₱7,700, then ₱7,000. With no workdays entered, the card says so instead of an amount.

**Undo and edit.** Received pay is on Activity and in "Recent" under its source's name. Its sheet changes the amount, account, date, and note, never the type, source, or payday. Deleting asks first, says how much leaves the account, and the card comes back at once.

**Archiving a source** stops its cards and keeps its received pay. The question says when a payday is still unconfirmed. The Add button offers the source until the end of the next month, for a late last pay. Restoring asks again from that day on.

## 7. Formatting rules

- All money is shown with the currency symbol and two decimals, for example `₱1,760.00`. Thousands separators on. A symbol that ends in a letter is followed by a space: `AED 1,760.00`, `RM 1,760.00`. An amount that does not fit gets smaller; it is never cut off.
- The currencies, in this order: PHP ₱, USD $, EUR €, GBP £, SGD S$, AUD A$, CAD C$, HKD HK$, NZD NZ$, AED, SAR, QAR, CHF (the code is the symbol for these four), MYR RM, CNY ¥. All use two decimals. No two share a symbol.
- An amount field always shows the currency symbol, also while empty. Thousands commas appear while typing, and two decimals when the user leaves the field: `12345` becomes `12,345.00`.
- Percentages are shown as whole or one-decimal numbers, for example `30%`.
- Dates use one consistent format across the app, for example `Nov 3, 2026`. Shorter forms are only for a period (`Nov 3 - Dec 2, 2026`), chart months (`Nov`), and this week (`Dec 20 - 26`, `Sun`). Full names are only for today's date on Home (`Saturday, December 26`).
- Editable fields and calculated fields must look different (see DESIGN.md).

## 8. Non-functional requirements

- Works fully offline.
- Light and dark themes. The app follows the phone's setting, and changes at once when it does, unless the user picks Light or Dark in Settings (6.9). The right theme shows from the app's first frame.
- Cold start under 2 seconds on a mid-range Android phone. This is loading time: the splash (6.1) plays over it and can be skipped with a tap.
- No crash on empty states: every screen needs a designed empty state.
- Money math is exact (integer centavos, see ARCHITECTURE.md).
- Accessible: 4.5:1 text contrast, 48dp touch targets, not color-only status.
- Calculation code has unit tests.

## 9. MVP scope and roadmap

| Milestone | Contents |
|---|---|
| **MVP (v1.0)** | Guest mode, onboarding with templates, income sources (fixed and per day), spending and savings categories, monthly allocation with validation, transactions, accounts, transfers, and paydays (6.16 to 6.18), category tracking with warnings, dashboard with 4 charts and date range, settings, backup and restore with a file, CSV export of transactions, light and dark themes with a System, Light, or Dark choice in Settings |
| **v1.1** | Recurring transactions, per-period notes |
| **v1.2** | Optional sign-in, cloud backup and sync, guest-to-account migration |
| **v2** | iOS, hourly and tiered pay, daily work log with per-day rate override, reminders, spending insights |

## 10. Optional sign-in (planned, not in v1.0)

- This is about a user account for signing in, not the money accounts in 6.16.
- Guest remains the default forever. Signing in is optional.
- Signing in adds cloud backup and sync across devices.
- When a guest signs in, their local data is uploaded to their account. Nothing is lost.
- The v1.0 data model is built for this (UUIDs, timestamps, soft deletes).
- Until then, a backup file (6.10) is the way to keep data safe and to move it to a new phone. It keeps every record's id, so sync can match them later.

## 11. Acceptance criteria (MVP)

1. A new user can finish onboarding with the 50/30/20 or With family template and see a populated budget screen without typing any category names.
2. Changing the number of workdays updates that period's income, the percentage-based amounts, unallocated, and the dashboard right away.
3. Logging a commute with "Paid from" adds to that category's actual, lowers that account, and shows a warning once the allocation is exceeded.
4. Setting allocations above total income shows an error with the exact excess and prevents saving.
5. Savings never shows an "over budget" warning for saving more than the target.
6. Logging, editing, or deleting a transaction updates the category totals and every dashboard card and chart.
7. Each period keeps its own allocations. Editing one period does not change another.
8. Killing and reopening the app keeps all data.
9. All money values display in the selected currency format with two decimals.
10. Every screen has an empty state, and all calculation logic has passing unit tests.
11. Balance on Home equals the total on the Accounts screen, carries over into a new month, and is moved only by typed amounts, corrections, and transactions with an account. A transfer between two active accounts never changes it.
12. Confirming, editing, or undoing pay never changes the income on Budget or Insights, and Home's Income always equals the income transactions of the period. One payday can be received only once.

## 12. Open questions

1. **Period start day.** The internship runs Nov 3 to May 3, which fits six periods that start on the 3rd. Confirm that is how she wants her months counted.
2. **Per-day pay.** Confirm the daily rate is the same every day. If it varies by day or by hours, the per-day rate override moves up from v2.
3. **Commute logging.** Decided: each commute is logged as an expense, like any other (6.3). The monthly onsite-days field is gone.
4. **App icon.** Decided: the peeking pig (DESIGN.md section 7). The application ID is decided too: `com.rhundei.trakki`.