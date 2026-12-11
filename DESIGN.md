# DESIGN.md

Visual and interaction guidelines for Trakki. The goal: **clean, modern, minimalist, and beginner-friendly.** A first-time user should understand every screen without instructions.

## Principles

1. **Calm, not clinical.** Plenty of whitespace, soft surfaces, one accent color. Money apps feel stressful, so Trakki should feel friendly.
2. **Inputs vs. results must be obvious.** What you can type into and what the app calculates must never be confused.
3. **Color never works alone.** Every status (ok, warning, error) pairs its color with an icon and a text label. Every category pairs its color with its icon and name.
4. **Numbers are the hero.** Important figures are large, bold and clearly labeled.

## Color

Material 3, light theme first. Define these as constants in `lib/core/theme`.

| Role | Hex | Notes |
|---|---|---|
| Primary (deep pink, brand) | `#BE185D` | White text on it is 6.04:1 |
| Primary tint (light pink) | `#FDF2F8` | Hero cards and selected states |
| Background | `#F1F5F9` | |
| Surface / cards | `#FFFFFF` | |
| Text | `#0F172A` | 16.35:1 on the primary tint |
| Muted text | `#64748B` | |
| Muted text on tint | `#475569` | 6.94:1 on the primary tint |
| Divider / outline | `#CBD5E1` | |
| Calculated-field tint | `#E2E8F0` | One step darker than the page, so a calculated field reads as a filled box on the page and on a card |

**Brand.** Trakki's brand color is pink (the logo is a piggy bank). Pink is the accent only: buttons, the center "Add entry" button, focus rings, selected states, and the hero tint. Keep surfaces mostly neutral, with pink on about 10% of any screen. Pink is never a category color and never a status color.

**Page background and cards.** Cards are flat white on the `#F1F5F9` page. The tonal step between them, not a shadow or border, is what separates a card. Text that sits directly on the page background (section titles, captions) uses "Muted text on tint", never plain Muted.

**Tints.** Use "Muted text on tint" instead of plain Muted text whenever text sits on the page background, the calculated-field tint or the primary tint. Plain Muted is under WCAG AA on all three (4.34:1, 3.86:1 and 4.36:1); it is only for text on white. Primary text on the primary tint is 5.53:1.

**Error vs. brand.** Error red (`#C81E1E`) and brand pink sit close in hue, so an error is never shown by color alone: it always has the error icon and a text label, and pink is never used for anything that looks like a status (no pink badges, banners or progress bars).

**Status colors:** Success `#059669`, Warning `#EA580C` (orange), Error `#C81E1E` (red, 5.24:1 on the page background, so red text passes AA there too). Each is paired with an icon (check, warning triangle, error circle) and text.

Keep text contrast at WCAG AA or better (4.5:1 for body text).

## Category palette

Users pick a category's color from this fixed palette of eight. Store the **token** (for example `sky`), never the hex, so the palette can be tuned or given a dark theme later without changing stored data.

| Token | Hex | On white | On background | Default for |
|---|---|---|---|---|
| `sky` | `#0284C7` | 4.10:1 | 3.74:1 | Commute, Transport |
| `emerald` | `#059669` | 3.77:1 | 3.44:1 | Savings |
| `amber` | `#A16207` | 4.92:1 | 4.49:1 | Wants |
| `violet` | `#7C3AED` | 5.70:1 | 5.20:1 | Family Support, Family |
| `teal` | `#0F766E` | 5.47:1 | 5.00:1 | School |
| `lime` | `#4D7C0F` | 4.99:1 | 4.56:1 | Food |
| `slate` | `#475569` | 7.58:1 | 6.92:1 | Rent & Bills, Spending |
| `brown` | `#92400E` | 7.09:1 | 6.47:1 | |

Rules:

- Every palette color is at least 3:1 against white and the background (WCAG 1.4.11 for graphics), and its icon is at least 3:1 on its own 40 × 40 tint. A theme test checks all three.
- Excluded on purpose: pink (brand), red and orange (error and warning). The old indigo primary is not reused either.
- No two active categories in a plan share a color. With eight colors and at most eight categories, a free color always exists. A new category gets the first free color in table order.
- Emerald is both the Savings default and the Success color. That is intended: savings reaching its goal is good news.
- Teal and emerald are close in hue but differ in lightness. Since eight hues cannot all be told apart with color blindness, categories are always shown with their icon and name (legends, lists, chips), never by color alone.
- An unknown token (for example from a hand-edited backup) falls back to the first free color.

## Typography

- Font: Plus Jakarta Sans, bundled as an asset (not downloaded at runtime). Weights: 400, 500, 600, 700.
- Before adopting a font, verify that it contains the peso sign (U+20B1) and tabular figures. If either is missing, report it in your summary and propose an alternative (DM Sans or Manrope) instead of using fallbacks.
- Money and numeric figures use tabular figures (`FontFeature.tabularFigures()`).
- Scale: hero value 40 / bold (one per screen); screen title 24 / semi-bold; section title 18 / semi-bold; KPI value 24 / bold; body 16; label 14 / medium; caption 13 / medium. Nothing that carries information is below 13; the only smaller text is the "auto" chip on calculated fields (12 / regular), which repeats what the field's semantic label already says. Buttons and chips are 14 / medium. The one large input, the daily rate in setup, is 28 / bold.
- Labels and captions that contain numbers use tabular figures.
- Amounts must never rely on shrinking alone. When a figure is long for its box (over about 7 characters in a half-width card), use the compact peso format for display and keep the full amount in the semantic label. Whether it fits is measured at the current text size, not counted in characters. A hero figure may shrink to 75% before it turns compact; KPI values and the donut centre never shrink the full amount. Dense money rows use a fixed right-aligned money column, and the name column wraps.
- Layouts stack at text scale 1.3 and above.
- Never use more than one font family.

## Layout and shape

- 8-pt spacing grid (4, 8, 12, 16, 24, 32, 48). Screen padding 16.
- Cards: radius 20, flat white, **no border and no shadow**. Separation comes from the white card on the `#F1F5F9` page and from spacing (padding 16, hero cards 24). Hero cards use the primary tint. Inside a card, separate rows with whitespace or an inset hairline divider, never with nested boxes.
- Borders are only for editable input fields (they signal "you can type here") and focus rings.
- No shadows on cards. A floating control that overlaps content (the center "Add entry" button) may keep a small neutral elevation.
- Inset hairline dividers are `#CBD5E1`, 1px, starting at the content's left edge; groups inside a card are 16 apart. A calculated field keeps its tint, and a banner keeps its tinted fill. Input outlines are 1px `#CBD5E1`, primary on focus.
- Inputs and buttons: radius 12. Minimum tap target 48 × 48.
- One-column layout, scrollable. Group content into titled sections.

## Icons

- Use Flutter's built-in Material Icons (`Icons.*`), rounded variants only (`_rounded`). No icon packages and no emoji.
- Size 20 or 24, color inherited from the text or status color. Icon-only buttons need a semantic label and a 48 × 48 tap target.
- Status icons: success `check_circle_rounded`, warning `warning_amber_rounded`, error `error_rounded`.
- Exception: empty-state icons may be 48, since they act as illustrations.

**Category icons.** Each category has one icon, used everywhere. Users pick it from this set. Store the **token**, never the code point.

| Token | Icon | Token | Icon |
|---|---|---|---|
| `bus` | `directions_bus_rounded` | `bolt` | `bolt_rounded` |
| `savings` | `savings_rounded` | `wifi` | `wifi_rounded` |
| `shopping_bag` | `shopping_bag_rounded` | `phone` | `smartphone_rounded` |
| `favorite` | `favorite_rounded` | `health` | `medical_services_rounded` |
| `home` | `home_rounded` | `fitness` | `fitness_center_rounded` |
| `food` | `restaurant_rounded` | `games` | `sports_esports_rounded` |
| `groceries` | `local_grocery_store_rounded` | `coffee` | `local_cafe_rounded` |
| `school` | `school_rounded` | `pets` | `pets_rounded` |
| `books` | `menu_book_rounded` | `gift` | `card_giftcard_rounded` |
| `travel` | `flight_rounded` | `child` | `child_care_rounded` |

Preset defaults: Commute and Transport `bus`, Savings `savings`, Wants `shopping_bag`, Family Support and Family `favorite`, Food `food`, School `school`, Rent & Bills `home`, Spending `shopping_bag`. An unknown token falls back to `category_rounded`.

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
| Background | White | Tint `#E2E8F0` |
| Border | 1px outline, primary on focus | None |
| Label | Above or floating | Same label style, plus a small white "auto" chip (no outline) |
| Cursor and keyboard | Yes, numeric keyboard | No, not focusable |

Prefix amounts with `₱`, and show `%` as a suffix on percentage inputs. Show validation messages directly under the field.

## Components

- **KPI card:** small label (muted), large value, optional icon. Two per row on phones.
- **Hero card:** the one big figure on a screen (hero value style) on the primary tint (on a month, the tint covers the top band with the figure; the inputs below stay on white), a small label above it and a short caption under it. Dashboard: total income for the dashboard range, with the range in the label (for example "Total income · Nov 3, 2026 – May 3, 2027" or "Total income · last 6 months"). Month: "Left to spend", or "Over budget by" in red with an error icon.
- **Status badge:** pill with icon + text: "On track", "Near limit", "Over budget", "Over 100%", "Fixed costs too high", "Add income", "Set a monthly cap".
- **Budget progress bar:** category color fill. Turns Warning at 90% and Error above 100%, with a text line such as "₱320.00 over". Savings uses its own color and turns Success when the goal is reached; it is never red or orange. Fixed-amount categories skip the 90% warning (paying rent exactly is normal).
- **Warning banner:** full-width, tinted background with no outline, icon, plain-language message and a hint on how to fix it (for example, "Allocations total 110%. Reduce one category to 100% or less."). Where it fits, two lines: what happened (semi-bold), then the next step (muted). The Dashboard banner also has an "Open <month>" action and a close button.
- **Entry list item:** note, date (muted), amount right-aligned, delete action (swipe or icon button).
- **Empty state:** simple illustration or icon, one sentence, one clear action button.
- **Icon badge:** a category or section icon (24) on a 40 × 40 tint of its own color, radius 12. Used in card headers, Settings rows and the By category list.
- **Quick-add sheet:** opened by the center button. Category chips for every category that takes entries (2 to 8, wrapping onto a second line; the picked one shows a check mark; starts on the last used category), a ‹ month › switcher, amount, note and date. A month's own "Add <category>" buttons open the same sheet with the category and month fixed.
- **Category picker fields:** a grid of the eight palette swatches (each with a check mark when picked, and the token name as its semantic label; colors in use by another category are disabled with "In use" in their label) and a grid of the category icons. Both have 48 × 48 targets.
- **Removing a category:** Savings has no remove action. Otherwise a confirm dialog says what happens, following the archive rule in `CLAUDE.md`: a category with no entries is removed; one with entries stays in earlier months and disappears from the current month, or from next month when the current month already has entries in it (in general, from the month after the last current-or-later month with entries). The dialog names that month.
- **Settings rows:** labeled groups (Plan, Categories, Data, App) of rows with an icon badge, title, current value and chevron. Plan rows (name, dates, income) and Categories rows open a full-screen editor. Destructive rows are red in text as well as color.
- **Bottom navigation:** Dashboard, a center "Add entry" button (solid brand pink), Months. Settings opens from a gear in the app bar of Dashboard and Months.

## Dashboard

From top to bottom:

1. Alert banner (when there is one).
2. Hero card: total income for the dashboard range. The range is the whole plan when it has an end date, otherwise the last 6 months up to the current month, and the label always says which.
3. KPI cards (two rows of two): Saved, Spent, Left to spend (this month), Savings rate (saved ÷ income over the range). They do not depend on how many categories there are.
4. Budget split donut for one month, with a ‹ month › switcher.
5. **By category** list: one compact row per category in the plan's order: icon badge, name, "₱actual of ₱budget" over the dashboard range, and a thin progress bar (actual ÷ budget) in the category color with the progress bar rules above. A status badge appears only when a row is near limit, over budget, or (for Savings) the goal is reached. Categories archived during the range are included, so the rows add up. No more than eight rows; rows stack cleanly at large text sizes.
6. Charts: monthly income (bar), monthly expenses by category (stacked bar), cumulative savings (line with soft area).

## Charts (`fl_chart`)

- Use each category's palette color. Always show a legend with each category's icon and name.
- Charts must work with 2 to 8 categories:
  - Donut: one slice per category in the plan's order, income in the center. Categories at ₱0 are not drawn but stay in the legend with ₱0.00. No minimum slice size; tiny shares are read from the legend. When the split is over 100% or fixed costs are more than the income, show the message instead of the donut.
  - Expenses stacked bar: one stack per category except Savings, in the plan's order.
  - Legends wrap in two columns.
- Label axes with compact peso values (for example, ₱2k). Keep gridlines faint.
- Handle all-zero data gracefully with an empty-state message instead of a broken chart.
- Short month labels on the x-axis (Nov, Dec, Jan, ...).
- Every chart has a semantic description built from its data, naming each category.

## Content and tone

- Plain, encouraging language. No finance jargon: "Left to spend", not "residual balance".
- Warnings explain what happened and what to do, never just "Error".
- Category names are the user's own. Show them exactly as the user typed them (trimmed), never translated, abbreviated or re-cased. Messages insert the name as is ("Food is ₱320.00 over budget."). Preset names are written exactly as in `CLAUDE.md` (for example **Commute, Savings, Wants, Family Support** for Intern).
- Say "plan" and "income", not "internship" and "allowance", except inside the Intern preset's default plan name ("Internship").

## Accessibility

- Tap targets of at least 48 dp, with visible focus states.
- Respect system font scaling; layouts must not clip at larger text sizes.
- Provide semantic labels for charts and icons, including each category's name on its color swatch, icon badge and chart segment.

## Things to avoid

- Gradients, glows, glassmorphism, colored shadows
- Borders or outlines around cards, and boxes or outlines nested inside cards (outlines are for editable fields and focus rings only)
- Shadows on cards
- Emoji as decoration
- Rows of identical cards with no hierarchy
- Red used for anything that isn't actually over budget or an error
- Pink used for categories or statuses
- Jargon in labels and messages
- Color as the only signal for a status or a category

## Visual direction

- Feel: friendly, modern, simple. Flat white cards on a light grey page, generous whitespace, one strong accent (brand pink), large rounded numbers.
- Each screen has one hero element: the Dashboard has total income and a donut of the budget split; a month has "left to spend".
- Card radius is 20. No shadows on cards.
- The primary action lives in the thumb zone: a center "Add entry" button in the bottom bar.
- Use a dismissible alert banner at the top of a screen when a category is near or over its budget.
- Celebrate good moments briefly (goal reached, month finished under budget) with a short message and one soft animation. No looping.
- Colors: mostly neutral surfaces, with the pink accent for about 10% of any screen.
- The reference screenshot in `docs/inspiration/` is for inspiration only. Match our colors, font and rules, and do not copy it.

## Onboarding

- Shown on first launch only, before setup. Settings has a "Replay intro" option.
- Three slides with a Skip button and progress dots: what Trakki does (plan your income, track spending, grow savings), how the budget split works (fixed costs first, then percentages, and anything left goes to Savings), and that all data stays on the phone.
- Then a step-by-step setup, one question per step with a progress indicator:
  1. **Preset:** Intern, Student, Employee or Custom, each with a one-line description and its category icons.
  2. **Plan dates:** start date, and an "Ends on" switch with an end date (on for Intern, off for the others).
  3. **Income:** a two-option toggle ("Fixed amount per month" or "Daily rate × workdays") and the amount or rate. Can be skipped ("Skip for now").
  4. **Categories:** the preset's list. Rename, change color and icon, add (up to 8), remove (at least 2, Savings can't be removed). Fixed and per-day categories show their amount, or their daily rate and monthly cap, inline. A per-day category without a cap shows "Set a monthly cap" under the field and the step can't continue until it is set or the category is removed; a fixed category without an amount shows "Enter an amount" the same way.
  5. **Budget split:** one percentage field per percentage category, a live "Left over goes to Savings" line, and the over-100% error.
  6. **Review.**
- Finish with a short welcome message and land on the Dashboard.
- Respect the system "reduce motion" setting.
