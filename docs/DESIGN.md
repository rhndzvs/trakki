# Trakki: Design System

Status: Draft v1
Related docs: PRD.md, ARCHITECTURE.md, AGENTS.md

---

## 1. Design principles

1. **Clean and calm.** Money apps get stressful fast. Lots of space, few colors, one clear action per screen.
2. **Consistent.** Same spacing, same radii, same type scale everywhere. If something is not in this file, add it here first, then use it.
3. **Friendly, not childish.** The piggy bank idea shows up in the color, the logo, and the empty states. Not in every corner of the UI.
4. **Honest numbers.** Amounts are large, aligned, and easy to scan. Warnings are clear but never scolding.
5. **Obvious input.** The user can always tell what they can edit and what the app calculates.

## 2. Color

All colors are tokens in `lib/app/theme/app_colors.dart`. Never write a hex value in a widget.

### 2.1 Brand

| Token | Hex | Use |
|---|---|---|
| `primary` | `#C93B73` | Buttons, active nav item, links, focus, key figures |
| `onPrimary` | `#FFFFFF` | Text and icons on `primary` |
| `primarySoft` | `#F8B4CB` | The "piggy pink". Illustrations, chart fills, highlights |
| `primaryContainer` | `#FCE4EC` | Tinted chips, selected states, soft backgrounds |
| `onPrimaryContainer` | `#7A1F45` | Text on `primaryContainer` |

`primary` is a deeper pink on purpose. A lighter pink looks nicer but white text on it fails the 4.5:1 contrast rule. Use `primarySoft` for decoration and `primary` for anything the user has to read or tap. Check contrast again if you change the hex.

### 2.2 Surfaces (see Elevation, section 5)

| Token | Hex | Use |
|---|---|---|
| `surface0` | `#FFF8FA` | Screen background |
| `surface1` | `#FBEDF2` | Cards |
| `surface2` | `#F5DCE6` | Things inside cards: calculated fields, chips, nested rows |
| `surfaceInput` | `#FFFFFF` | Editable input fields |
| `scrim` | `#2B1B22` at 40% | Behind bottom sheets and dialogs |

### 2.3 Text

| Token | Hex | Use |
|---|---|---|
| `textPrimary` | `#2B1B22` | Main text, amounts |
| `textSecondary` | `#6E5A63` | Labels, helper text |
| `textDisabled` | `#9C8A92` | Disabled controls |

### 2.4 Status

| Token | Hex | Use |
|---|---|---|
| `success` | `#2E8B62` | On track, target reached (at limit and savings in progress stay neutral, see section 11) |
| `warning` | `#B7791F` | Near limit |
| `danger` | `#D9402B` | Over budget, errors |
| `successContainer` / `warningContainer` / `dangerContainer` | `#DFF3E9` / `#FBEFD5` / `#FBE0DB` | Banner and chip backgrounds |

`danger` is an orange-leaning red so it does not blend into the pink brand color. Every status also uses an icon and a text label. Never rely on color alone.

### 2.5 Category colors

Users pick a category color from this fixed set, so charts always look good.

| Key | Hex |
|---|---|
| `pink` | `#E0558A` |
| `peach` | `#F4A582` |
| `plum` | `#7B3F6E` |
| `lilac` | `#A98BD6` |
| `teal` | `#3DA5A0` |
| `gold` | `#E8B04A` |
| `sky` | `#5B9BD5` |
| `sage` | `#8DB580` |

Template defaults (icon key / color key):

| Template | Category | Icon | Color |
|---|---|---|---|
| Intern starter | Commute | `bus` | `sky` |
| Intern starter | Savings | `piggyBank` | `pink` |
| Intern starter | Wants | `shoppingBag` | `lilac` |
| Intern starter | Family Support | `heart` | `peach` |
| 50/30/20 | Needs | `house` | `teal` |
| 50/30/20 | Wants | `shoppingBag` | `lilac` |
| 50/30/20 | Savings | `piggyBank` | `pink` |

Color keys live in `lib/domain/models/category_style_keys.dart` (`CategoryColorKeys`). `CategoryColors` in `app_colors.dart` maps each key to its hex.

### 2.6 Dark mode

Not in v1.0. Keep all colors behind tokens so a dark set can be added in v1.1 without touching widgets.

## 3. Typography

Font: **Plus Jakarta Sans**, bundled in `assets/fonts/` (weights 400, 500, 600, 700, 800). Do not load fonts from the network, since the app has to work offline.

Defined in `lib/app/theme/app_text_styles.dart`.

| Style | Size / line height | Weight | Use |
|---|---|---|---|
| `display` | 32 / 40 | 800 | Hero amount on the dashboard |
| `headline` | 24 / 32 | 700 | Screen titles, big KPI numbers |
| `title` | 18 / 24 | 700 | Card titles, section headers |
| `body` | 16 / 24 | 400 | Default text, inputs |
| `bodyStrong` | 16 / 24 | 600 | Emphasis in lists |
| `bodySmall` | 14 / 20 | 400 | Helper text, secondary info |
| `label` | 12 / 16 | 600 | Chips, captions, axis labels |

Rules:

- Use only these seven styles.
- Amounts use `bodyStrong` or larger. Turn on tabular figures for money text if the font supports it, so digits line up in lists.
- Sentence case everywhere. No ALL CAPS.
- Do not go below 12 sp.

## 4. Spacing, radius, and layout

Base unit is 4. Tokens live in `app_spacing.dart`.

| Token | Value |
|---|---|
| `xs` | 4 |
| `sm` | 8 |
| `md` | 12 |
| `lg` | 16 |
| `xl` | 24 |
| `xxl` | 32 |
| `xxxl` | 48 |

Radius:

| Token | Value | Use |
|---|---|---|
| `radiusSm` | 12 | Inputs, chips, small tiles |
| `radiusMd` | 20 | Cards |
| `radiusLg` | 28 | Bottom sheets, dialogs |
| `radiusFull` | 999 | Pills, avatars, progress bars |

Layout rules:

- Screen horizontal padding: `lg` (16).
- Card inner padding: `lg` (16).
- Gap between cards: `md` (12).
- Gap between sections: `xl` (24).
- Minimum touch target: 48 × 48 dp.
- Content stays in one column on phones. Do not build multi-column layouts for v1.

## 5. Elevation

Trakki uses **tonal elevation**. Cards have no borders and no drop shadows. Depth comes from a slightly deeper pink shade for every level, so the closer something is to the user's attention, the deeper its tint.

Tokens live in `app_elevation.dart`.

| Level | Color | What sits here |
|---|---|---|
| 0 | `surface0` | Screen background |
| 1 | `surface1` | Cards, list groups |
| 2 | `surface2` | Anything inside a card: calculated fields, chips, nested rows, progress bar tracks |
| Overlay | `surface1` over a `scrim` | Bottom sheets and dialogs |

Rules:

- No `BoxShadow`. No `Border` on cards. Set `elevation: 0` and `surfaceTintColor: transparent` in the theme.
- Never put a Level 1 card inside another Level 1 card. Go to Level 2 instead.
- Nothing deeper than Level 2.
- Pressed state: overlay `primary` at 8% on top of the current surface.

One exception to "no borders": **text inputs show a 2 dp `primary` outline while focused**. Without a visible focus indicator the field is hard to use. Cards, tiles, and buttons never get borders.

## 6. Editable versus calculated

This is a core requirement. The two types must never look alike.

| | Editable field | Calculated field |
|---|---|---|
| Fill | `surfaceInput` (white) | `surface2` |
| Text color | `textPrimary` | `textSecondary` |
| Trailing icon | Pencil | Calculator |
| Behavior | Tap to type | Not focusable |
| Widget | `AppTextField`, `AmountField`, `PercentField` | `CalculatedField` |

Both always have a visible label above them.

## 7. Icons

Library: **`phosphor_flutter`**.

Why: it has one consistent drawing style, comes in several weights, and has a large set that covers money, food, transport, health, and shopping. Flutter's built-in Material icons are free, but they look generic and mix styles. Phosphor looks more polished and costs one dependency.

**How icons are referenced: `AppIcons`, not `PhosphorIcons*`.** phosphor_flutter 2.1.0 (the latest release) does not compile on Flutter 3.50: its icon class extends `IconData`, which is now a final class. The package still ships the Phosphor fonts, so `lib/shared/widgets/display/app_icons.dart` (`AppIcons`) defines plain `IconData` constants that point at those fonts with the package's own code points. The glyphs are the same Phosphor icons. Never import `package:phosphor_flutter` in Dart code. A test fails if anything does. When a fixed phosphor_flutter ships, only `AppIcons` needs to change.

Rules:

- Use the Regular weight (`AppIcons.x`) by default and the Fill weight (`AppIcons.xFill`) only for the active nav tab and the selected check mark. No other weights.
- Sizes come from `AppIconSize` in `app_spacing.dart`: `inline` 20, `standard` 24 (default), `large` 32 (feature tiles and empty states).
- Icon color comes from the theme. Do not hardcode.
- Category icons are chosen from a fixed registry in code (`AppIcons.categoryByKey`), saved in the database as a string key. Never store icon code points, because they can change between package versions.
- Always wrap icons in `AppIcon` so size and color stay consistent.
- To add an icon, copy its code point from the same-named constant in phosphor_flutter's `phosphor_icons_regular.dart` (code points are the same in every weight).

Starter registry (add more as needed): `wallet`, `piggyBank`, `bus`, `car`, `forkKnife`, `shoppingBag`, `heart`, `house`, `gift`, `gameController`, `firstAid`, `graduationCap`, `phone`, `coffee`, `airplane`, `dotsThree`. The keys live in `lib/domain/models/category_style_keys.dart` (`CategoryIconKeys`, pure Dart). `AppIcons.forCategoryKey` maps a key to its icon and falls back to `dotsThree` for unknown keys.

The app logo is a piggy bank in `primary` on `primaryContainer`. Use the `piggyBank` icon as a placeholder until the real logo exists.

## 8. Components

Every reusable component lives in `lib/shared/widgets/`. This is the full list. If you need something that is not here, add it to this table and to `shared/widgets/` at the same time.

| Component | Purpose | Notes |
|---|---|---|
| `AppScaffold` | Page frame with consistent padding and app bar (built) | Background `surface0`. Optional `title` (headline style), FAB, and bottom navigation. Body always clears the status bar and system navigation bar. Side padding `lg`; pass `padding: EdgeInsets.zero` for frames that hold other screens |
| `AppCard` | Level 1 container (built) | Radius `radiusMd`, padding `lg`, no border, no shadow. `level: AppSurfaceLevel.two` for a card nested inside another. Optional `onTap` with pressed overlay. `selected: true` fills it with `primaryContainer` |
| `ChoiceTile` | One option in a pick-one list (built) | Built on `AppCard`. Title, optional description and icon. Selected: `primaryContainer` fill plus a filled check icon (never color alone), announced as selected |
| `KpiCard` | One headline number with label and optional trend or icon | Built on `AppCard` |
| `ChartCard` | Titled card that holds a chart | Built on `AppCard` |
| `AppButton` | Primary, secondary (tonal), and text variants (built) | 48 dp height, `radiusFull`, optional leading icon, loading state (spinner, taps blocked). `expand: true` fills the width |
| `AppIconButton` | Icon-only button (built) | 48 dp target, required `semanticLabel` (also the tooltip). `tonal: true` for steppers |
| `AppTextField` | Editable text input (built) | See section 6. Label always visible above the field. Keeps its own text from `initialValue`; errors are passed in |
| `AmountField` | Editable money input with currency prefix (built) | Returns `Money` (null while empty or invalid), parsed with integer math by `MoneyParser`. Refuses letters and a third decimal as they are typed |
| `PercentField` | Editable percent input | Returns basis points |
| `DateField` | Date picker field | Consistent date format |
| `CalculatedField` | Read-only calculated value | See section 6 |
| `MoneyText` | Formats and displays `Money` (built) | The only way to show money. Takes a text style token, optional color and formatter. Tabular figures, single line with ellipsis |
| `SectionHeader` | Section title with optional action (built) | `title` style, marked as a heading for screen readers. The action is a text `AppButton` |
| `CategoryTile` | Icon, name, allocated, actual, progress | Used on budget screen and dashboard |
| `TransactionTile` | One transaction row | Category icon, note, date, signed amount |
| `AppProgressBar` | Progress toward an allocation | Track `surface2`, fill uses status color |
| `StatusChip` | Small label such as Over budget or On track | Icon plus text |
| `WarningBanner` | Inline warning or error message (built) | Uses status containers. Tones `warning` and `danger`, each with its own icon. Announced when it appears |
| `EmptyState` | Illustration, message, and one action (built) | Piggy theme: icon (default `piggyBank`) on a `primaryContainer` circle, optional title, message, optional tonal action |
| `MonthSwitcher` | Previous, current, next period selector | |
| `AppBottomSheet` | Modal sheet | `radiusLg`, overlay elevation |
| `AppSnackbar` | Brief confirmations (built) | `AppSnackbar.show(context, message)`. Look comes from the theme: `textPrimary` background, `surface0` text, floating, no shadow |
| `AppIcon` | Phosphor icon wrapper (built) | Takes an `AppIcons` icon and an `AppIconSize` token. Color comes from the theme unless given |

Component rules:

- Components never use hardcoded colors, sizes, or text styles. Tokens only.
- Components take data and callbacks as parameters. They do not read providers.
- Every component must handle long text (ellipsis), large numbers, and large system font sizes without breaking.
- Every interactive component needs a visible pressed state and a 48 dp minimum target.

## 9. Navigation

Bottom navigation with four tabs, plus one add button.

| Tab | Icon | Content |
|---|---|---|
| Overview | `chartPieSlice` | Dashboard |
| Budget | `wallet` | Income, allocations, and category tracking for the selected period |
| Activity | `receipt` | Transaction list |
| Settings | `gearSix` | Categories, income sources, preferences |

- A floating **Add** button (`plus`, `primary`) opens the add-transaction bottom sheet. It shows on Overview, Budget, and Activity.
- Use Material 3 `NavigationBar`, themed with `surface1`, no shadow, and a `primaryContainer` indicator.

## 10. Screen notes

**Startup.** While settings load, a plain `surface0` screen with a small spinner and nothing else, so neither onboarding nor the app flashes. If settings cannot load, an `EmptyState` with "Try again".

**Onboarding.** Four steps with step dots on top and a back button (hidden on the first step; the system back gesture also steps back). The main button is pinned at the bottom.
1. Welcome: `piggyBank` on a `primaryContainer` circle (logo placeholder), "Welcome to Trakki", one line, and "Get started".
2. Basics: currency as `ChoiceTile`s (PHP selected), and the budget month start day as a −/+ stepper (1 to 28) with one sentence explaining it.
3. Template: Blank, 50/30/20, and Intern starter as `ChoiceTile`s with a one-line description each.
4. Income (optional): name, pay model (Fixed or Per day, Per day pre-selected for Intern starter), and an `AmountField` labelled "Amount each month" or "Daily rate". "Start tracking" (with loading state) and a "Skip for now" text button. If saving fails, a `WarningBanner` says nothing was saved.

**Overview.** Date range selector on top. A big total-income or net figure, then KPI cards in a two-column grid, then the four chart cards stacked vertically.

**Budget.** `MonthSwitcher` on top. A card with income sources (editable workdays, calculated income). A card with allocations (percent or fixed, calculated amount beside each). An "Unallocated" row that is always visible, with an "Add to savings" toggle. A list of `CategoryTile`s with progress. Over-allocation shows a `WarningBanner` at the top.

**Activity.** Filter chips for period and category, then transactions grouped by day.

**Add transaction sheet.** Amount first and largest, then type, category, date, note. Save button pinned to the bottom.

## 11. Status and feedback

| State | Calculator status | Color | Icon | Example text |
|---|---|---|---|---|
| On track | `ok` | `success` | `checkCircle` | On track |
| Near limit | `nearLimit` | `warning` | `warning` | 90% used |
| At limit | `atLimit` | `textSecondary` (neutral, no status color) | `gauge` | Used all of it |
| Over budget | `over` | `danger` | `warningOctagon` | Over by ₱320.00 |
| In progress (savings) | `inProgress` | `textSecondary` (neutral) | `piggyBank` | ₱1,200.00 to go |
| On target (savings) | `onTarget` | `success` | `checkCircle` | Target reached |
| Behind target (savings) | `behindTarget` | `warning` | `trendDown` | Behind target by ₱500.00 |

- Warnings state the exact amount, not just "over".
- At limit is not a warning. Spending exactly the plan is fine.
- Savings never shows `danger`, at limit, or over budget. Saving more than the target is good news.
- Progress bars clamp the fill at 100%. The calculator's progress value is not clamped, so the text can still say the exact amount.
- Errors use plain language that says how to fix it. Example: "Your budget is ₱1,200.00 over your income. Lower an allocation to continue."

## 12. Charts

- Library: `fl_chart`. Style charts only through a shared theme helper, so all four charts match.
- Use category colors from section 2.5. Use `primary` for single-series charts.
- No chart borders, no heavy grid lines. Light horizontal guides only, in `surface2`.
- Axis labels use `label`. Large amounts are abbreviated on axes (for example `₱15k`), and exact values show in tooltips.
- Every chart needs a legend (if more than one series) and an empty state.
- Tooltips use Level 2 color with `textPrimary`.

## 13. Motion

- Duration 200 ms, `Curves.easeOutCubic`.
- Animate progress bars, number changes, and sheet transitions. Nothing else.
- Respect the system "reduce motion" setting.

## 14. Voice and copy

- Short and friendly. Talk to the user as "you".
- No jargon ("allocation" is fine inside budget screens, but explain it once during onboarding).
- Empty states say what to do next. Example: "No expenses yet. Tap + to log your first one."
- Piggy puns are allowed in empty states and onboarding only, not in errors or warnings.

## 15. Accessibility checklist

- Text contrast is at least 4.5:1 and large text at least 3:1.
- Touch targets are at least 48 × 48 dp.
- Status uses icon plus text, not color alone.
- Every icon-only button has a semantic label.
- The UI holds up at 200% font scale.
- Form errors are announced, and linked to their field.