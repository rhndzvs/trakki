# PRD: Trakki

Product requirements for Trakki. For AI rules, formulas and workflow see `CLAUDE.md`. For visual rules see `DESIGN.md`. For code structure and the phase plan see `ARCHITECTURE.md`. This file says **what** Trakki is and **why**. It deliberately contains no calculation formulas.

## Summary

Trakki is a mobile app (Android first) that helps people plan an allowance or income, split it into budgets, record what they actually spend and save, and see how they are doing over time. It started as an internship allowance tracker and is becoming a general allowance and savings planner for anyone.

## Problem

People who receive a regular allowance or income, such as interns, students and young workers, often have no plan for it. Money disappears into small spending, and savings and family obligations get what is left. Spreadsheets are too much effort, and most budgeting apps assume a fixed salary and a complicated setup.

## Users

- **Interns** paid a daily allowance (the original use case).
- **Students** with a monthly allowance from family.
- **Young workers** with a salary who want a simple split.
- **Anyone** building a savings habit who wants a plan without complexity.

Beginners come first: the app must make sense on first launch without instructions.

## Goals

1. Plan: turn income into a monthly budget split into categories the user controls.
2. Track: record actual spending and savings with minimal effort.
3. Understand: show clearly, at a glance, whether the user is on track.
4. Warn early: flag overspending and invalid plans before they become a problem.
5. Feel friendly: a calm, simple, modern interface (see `DESIGN.md`).

## Non-goals

- Bank connections, automatic transaction import, or investing features.
- Multiple currencies (the peso, ₱, only for now).
- Shared budgets or multiple users on one plan.
- Multiple plans per person (a single active plan for now).
- Bill reminders, notifications and gamification.

## Core concepts

- **Plan:** a person's budget setup. It has a name, an income mode, a start date, an optional end date and a list of categories. An internship is a plan with start and end dates.
- **Income mode:** either a **fixed amount per month**, or a **daily rate × workdays**.
- **Month:** one calendar month of a plan. Months continue indefinitely unless the plan has an end date. Each month can adjust its own income inputs and allocations.
- **Category:** a user-defined bucket with a name, color and icon. Every plan has exactly one **Savings** category, which receives any unallocated remainder. A category is either **fixed** (a set amount taken off the top, optionally a rate × days with a monthly cap, like a commute) or a **percentage** of what remains.
- **Entry:** a recorded amount (date, note, amount) in a category. A category's actual is the sum of its entries.
- **Presets:** Intern, Student, Employee and Custom give a starting category list (see "Presets" below). The Intern preset reproduces the original four categories: Commute, Savings, Wants and Family Support.

## Scope

### Stage 1: general Trakki (local only)

- Onboarding intro and step-by-step plan setup, with a preset picker.
- Plans with both income modes, and ongoing months with an optional end date.
- Custom categories with color and icon from a small accessible set.
- Monthly budget editing, with validation and clear warnings.
- Itemized entries per category, with add and delete (undo).
- Dashboard: total cards, budget-split donut, alert banner, and charts that work with any number of categories.
- Quick-add entry from anywhere.
- Settings, JSON backup and import, reset.
- All data stays on the device. No account.
- Fresh start: the internship-only version was never released and its data was development test data, so Stage 1 starts with a new database and does not migrate it. Backup files from that version cannot be imported; the app says so in plain language.
- The Intern preset reproduces the internship-only version's numbers exactly.
- Sync-ready data: stable ids, `updatedAt` timestamps and soft deletes on every record.

### Stage 2: accounts and sync

- Optional account: the app works fully without one.
- Sign-in with email and Google. Sign-out.
- Profile in Settings (name, email).
- In-app account deletion, which removes the user's cloud data.
- Local-first sync across devices, with clear handling when a device with local data signs in to an account that already has cloud data (keep this device's data, keep the cloud's, or merge).
- Privacy policy and consent, and strict access rules so each user can only reach their own data.
- Backend service to be chosen in the Stage 2 proposal.

## User stories

- As a new user, I pick a preset, enter my income, and see a working budget in under two minutes.
- As a user, I can rename, add and remove categories to fit my life.
- As a user, I log a purchase from any screen in a few taps.
- As a user, I am warned when a category is near or over its budget, and told what to do.
- As a user, I can see my savings grow over the months.
- As a user, I can back up my data and restore it on a new phone.
- (Stage 2) As a user, I can sign in on a second device and see the same data.
- (Stage 2) As a user, I can delete my account and my data.

## Principles

- Local-first: the app works offline, and the device is the source of truth until Stage 2 sync.
- Privacy by default: collect the minimum, and never require an account to use the app.
- One source of truth for rules: formulas live in `CLAUDE.md`, visuals in `DESIGN.md`.

## Success criteria

- A first-time user completes setup without help.
- Every number on every screen agrees with every other screen.
- The Intern preset gives exactly the same numbers as the internship-only version for the same inputs.
- Passes analyzer and tests, and runs smoothly on a mid-range Android phone.

## Presets

Every preset leaves the user's own amounts empty (income, fixed amounts, per-day rates and caps), so nothing about a specific person is assumed. The Intern preset's commute values are the exception, since they reproduce the original app. The user can rename, recolor, add and remove categories afterwards. Percentages left unassigned go to Savings.

| Preset | Income | Dates | Categories |
|---|---|---|---|
| Intern | Daily rate × workdays | Starts today, ends 6 months later (editable) | Commute (per day: ₱220 a day, ₱1,760 monthly cap), Savings 30%, Wants 20%, Family Support 30% |
| Student | Fixed amount per month | Starts today, no end date | Transport (per day: rate and cap to fill in), Food 40%, School 15%, Wants 15%, Savings 30% |
| Employee | Fixed amount per month | Starts today, no end date | Rent & Bills (fixed amount to fill in), Commute (per day: rate and cap to fill in), Food 30%, Family 15%, Wants 15%, Savings 20% |
| Custom | Fixed amount per month | Starts today, no end date | Savings 20%, Spending 80% |

## Open questions

- Which backend service (Stage 2 proposal)?
- Should there be a "savings goal" (a target amount) on the Savings category? Not in Stage 1; revisit later.