# DESIGN.md

Visual and interaction guidelines for Trakki. The goal: **clean, modern, minimalist, and beginner-friendly.** A first-time user should understand every screen without instructions.

## Principles

1. **Calm, not clinical.** Plenty of whitespace, soft surfaces, one accent color. Money apps feel stressful, so Trakki should feel friendly.
2. **Inputs vs. results must be obvious.** What you can type into and what the app calculates must never be confused.
3. **Color never works alone.** Every status (ok, warning, error) pairs its color with an icon and a text label.
4. **Numbers are the hero.** Important figures are large, bold and clearly labeled.

## Color

Material 3, light theme first. Define these as constants in `lib/core/theme`.

| Role | Hex |
|---|---|
| Primary (indigo) | `#4F46E5` |
| Background | `#F8FAFC` |
| Surface / cards | `#FFFFFF` |
| Text | `#0F172A` |
| Muted text | `#64748B` |
| Muted text on tint | `#475569` |
| Divider / outline | `#CBD5E1` |
| Calculated-field tint | `#F1F5F9` |

Use "Muted text on tint" instead of plain Muted text whenever text sits on the calculated-field tint. Plain Muted is just under WCAG AA there.

**Category colors** (fixed everywhere: charts, badges, progress bars):

| Category | Hex |
|---|---|
| Commute | `#0284C7` (sky) |
| Savings | `#059669` (emerald) |
| Wants | `#D97706` (amber) |
| Family Support | `#DB2777` (pink) |

**Status colors:** Success `#059669`, Warning `#EA580C` (orange), Error `#DC2626` (red). Each is paired with an icon (check, warning triangle, error circle) and text.

Keep text contrast at WCAG AA or better (4.5:1 for body text).

## Typography

- Font: Plus Jakarta Sans, bundled as an asset (not downloaded at runtime). Weights: 400, 500, 600, 700.
- Before adopting a font, verify that it contains the peso sign (U+20B1) and tabular figures. If either is missing, tell me and propose an alternative (DM Sans or Manrope) instead of using fallbacks.
- Money and numeric figures use tabular figures (`FontFeature.tabularFigures()`).
- Scale: hero value 40 / bold (one per screen); screen title 24 / semi-bold; section title 18 / semi-bold; KPI value 28 / bold; body 16; label and caption 12 to 14 / muted.
- Never use more than one font family.

## Layout and shape

- 8-pt spacing grid (4, 8, 12, 16, 24, 32). Screen padding 16.
- Cards: radius 20, white, very soft shadow or 1px outline, padding 16 (hero cards 24).
- Inputs and buttons: radius 12. Minimum tap target 48 × 48.
- One-column layout, scrollable. Group content into titled sections.

## Icons

- Use Flutter's built-in Material Icons (`Icons.*`), rounded variants only (`_rounded`). No icon packages and no emoji.
- Size 20 or 24, color inherited from the text or status color. Icon-only buttons need a semantic label and a 48 × 48 tap target.
- Each category has one icon, used everywhere: Commute (`directions_bus_rounded`), Savings (`savings_rounded`), Wants (`shopping_bag_rounded`), Family Support (`favorite_rounded`).
- Status icons: success `check_circle_rounded`, warning `warning_amber_rounded`, error `error_rounded`.
- Exception: empty-state icons may be 48, since they act as illustrations.

## Spacing scale

Use only 4, 8, 12, 16, 24, 32, 48. Don't invent off-scale values. Put them in named constants in `lib/core/theme`.

## Wide screens

- Design for phones first (360 to 412 dp wide).
- On wider screens (Chrome, tablets), center content in a column with a maximum width of 600 and keep the same single-column layout. Don't stretch cards across the whole window.

## Dark mode

Not in scope yet. Don't hardcode colors in widgets, so a dark theme can be added later through the theme only.

## Motion

- Subtle only: 150 to 200 ms for state changes (progress bars, badges, expanding sections), ease-out.
- Charts may animate once on first load.
- No looping, bouncing or decorative animation. Respect the system "reduce motion" setting.
- Step transitions in the setup flow may use a 250 ms horizontal slide, and the progress bar animates over 250 ms. Both are instant when reduce motion is on.

## Fields: editable vs. calculated

| | Editable | Calculated |
|---|---|---|
| Background | White | Tint `#F1F5F9` |
| Border | 1px outline, primary on focus | None |
| Label | Above or floating | Same label style, plus a small "auto" chip |
| Cursor and keyboard | Yes, numeric keyboard | No, not focusable |

Prefix amounts with `₱`, and show `%` as a suffix on percentage inputs. Show validation messages directly under the field.

## Components

- **KPI card:** small label (muted), large value, optional category-colored icon or dot. Two per row on phones.
- **Hero card:** the one big figure on a screen (hero value style), a small label above it and a short caption under it. Dashboard: total allowance. Month: "Left to spend", or "Over budget by" in red with an error icon.
- **Status badge:** pill with icon + text: "On track", "Near limit", "Over budget", "Over 100%", "Add daily rate".
- **Budget progress bar:** category color fill. Turns Warning at 90% and Error above 100%, with a text line such as "₱320.00 over".
- **Warning banner:** full-width, tinted background, icon, plain-language message and a hint on how to fix it (for example, "Allocations total 110%. Reduce one category to 100% or less."). Where it fits, two lines: what happened (semi-bold), then the next step (muted). The Dashboard banner also has an "Open <month>" action and a close button.
- **Entry list item:** note, date (muted), amount right-aligned, delete action (swipe or icon button).
- **Empty state:** simple illustration or icon, one sentence, one clear action button.
- **Icon badge:** a category or section icon (24) on a 40 × 40 tint of its own color, radius 12. Used in card headers and Settings rows.
- **Quick-add sheet:** opened by the center button. Category chips (Savings, Wants, Family Support; the picked one shows a check mark), a ‹ month › switcher, amount, note and date. A month's own "Add Wants" style buttons open the same sheet with the category and month fixed.
- **Settings rows:** labeled groups (Internship, Data, App) of rows with an icon badge, title, current value and chevron. Internship rows open a full-screen editor for that part. Destructive rows are red in text as well as color.
- **Bottom navigation:** Dashboard, a center "Add entry" button, Months. Settings opens from a gear in the app bar of Dashboard and Months.

## Charts (`fl_chart`)

- Use the fixed category colors. Always show a legend.
- Dashboard charts: monthly allowance (bar), monthly expenses by category (stacked bar), cumulative savings (line with soft area), budget vs actual by category (grouped bar). Above them, a donut of one month's budget split with the allowance in the center and a ‹ month › switcher.
- Label axes with compact peso values (for example, ₱2k). Keep gridlines faint.
- Handle all-zero data gracefully with an empty-state message instead of a broken chart.
- Short month labels on the x-axis (Nov, Dec, Jan, ...).

## Content and tone

- Plain, encouraging language. No finance jargon: "Left to spend", not "residual balance".
- Warnings explain what happened and what to do, never just "Error".
- Use the exact category names: **Commute, Savings, Wants, Family Support**.

## Accessibility

- Tap targets of at least 48 dp, with visible focus states.
- Respect system font scaling; layouts must not clip at larger text sizes.
- Provide semantic labels for charts and icons.

## Things to avoid

- Gradients, glows, glassmorphism, colored shadows
- Emoji as decoration
- Rows of identical cards with no hierarchy
- Red used for anything that isn't actually over budget or an error
- Jargon in labels and messages
- Color as the only signal for a status

## Visual direction

- Feel: friendly, modern, simple. Soft cards on a light background, generous whitespace, one strong accent (indigo), large rounded numbers.
- Each screen has one hero element: the Dashboard has the total allowance and a donut of the budget split; a month has "left to spend".
- Card radius is 20. No heavy shadows.
- The primary action lives in the thumb zone: a center "Add entry" button in the bottom bar.
- Use a dismissible alert banner at the top of a screen when a category is near or over its budget.
- Celebrate good moments briefly (goal reached, month finished under budget) with a short message and one soft animation. No looping.
- Colors: mostly neutral surfaces, with the indigo accent for about 10% of any screen.
- The reference screenshot in `docs/inspiration/` is for inspiration only. Match our colors, font and rules, and do not copy it.

## Onboarding

- Shown on first launch only, before setup. Settings has a "Replay intro" option.
- Three slides with a Skip button and progress dots: what Trakki does, how the budget split works, and that all data stays on the phone.
- Then a step-by-step setup, one question per step with a progress indicator: internship dates, daily rate, commute, budget split, review.
- Finish with a short welcome message and land on the Dashboard.
- Respect the system "reduce motion" setting.