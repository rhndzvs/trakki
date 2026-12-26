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

All colors are tokens in `lib/app/theme/app_colors.dart`: `AppColors` for light and `AppDarkColors` for dark. Never write a hex value in a widget.

**Widgets read colors from the theme:** `context.colors.surface1`, `context.colors.category(key)`, and `context.textStyles.body` (`AppPalette` in `app_palette.dart`). Never use `AppColors`, `AppDarkColors`, or the styles in `AppTextStyles` in a widget: they never change with the theme. A test checks it. The tables below give the light hexes; section 2.6 has the dark ones.

The app is neutral: white cards on a light grey screen, or charcoal cards on a near-black one. Pink is only the accent, on buttons, the Add button, progress bars, selected states, and the active tab.

### 2.1 Brand

| Token | Hex | Use |
|---|---|---|
| `primary` | `#C93B73` | Fills with white on them: buttons, selected chips, the Add button, the selected calendar day, a switch that is on, the lighter end of the Balance card's gradient. Also the text in that card's white pill, in both themes. The same in dark |
| `onPrimary` | `#FFFFFF` | Text and icons on `primary`, and the fill of the Balance card's pill. At 30% (`dividerOnPrimary`), the line between Income and Expenses on that card |
| `accent` | `#C93B73` | Pink directly on a surface: links, text buttons, the active tab, focus, check marks, progress bars, chart bars and lines, the active page dot. The same as `primary` in light, lighter in dark |
| `primarySoft` | `#F8B4CB` | The "piggy pink". Illustrations, chart fills, highlights |
| `primaryContainer` | `#FCE4EC` | Selected cards, segments, and icons, tonal buttons, soft backgrounds |
| `onPrimaryContainer` | `#7A1F45` | Text on `primaryContainer` |
| `balanceDeep` | `#A92D63` | Bottom left of the Balance card's gradient (section 5) |
| `balanceLight` | `#EC79A5` | Top right corner of the Balance card's gradient. Nothing may sit on it |

`primary` on `surface0` is 4.50:1, exactly at the limit: do not make either one lighter or darker without checking. `primary` is a deeper pink on purpose. A lighter pink looks nicer but white text on it fails the 4.5:1 contrast rule. Use `primarySoft` for decoration and `primary` for anything the user has to read or tap. Check contrast again if you change the hex.

### 2.2 Surfaces (see Elevation, section 5)

| Token | Hex | Use |
|---|---|---|
| `surface0` | `#F7F7F8` | Screen background, and Android's native splash |
| `surface1` | `#FFFFFF` | Cards, the bottom tab bar, sheets, dialogs, unselected chips |
| `surface2` | `#EDEDF0` | Things inside cards: calculated fields, icon circles, nested rows, progress tracks. Also the two circles in Home's header |
| `surfaceInput` | `#FFFFFF` | Editable input fields |
| `outline` | `#ECECEF` | The 1 dp line around cards and unselected chips, and on top of the bottom tab bar |
| `scrim` | `#141416` at 40% | Behind bottom sheets and dialogs |

### 2.3 Text

| Token | Hex | Use |
|---|---|---|
| `textPrimary` | `#141416` | Main text, amounts |
| `textSecondary` | `#66666E` | Labels, helper text |
| `textHint` | `#73737B` | Placeholders in empty fields, only on `surfaceInput`: at least 4.5:1 on it, and at least 3:1 against `textPrimary`, so a placeholder never looks typed (a test checks both) |
| `textDisabled` | `#9A9AA2` | Disabled controls, and the line around inputs at rest. Too light for text that must be read |

### 2.4 Status

| Token | Hex | Use |
|---|---|---|
| `success` | `#24744F` | On track, target reached, income amounts, Saved on Insights (at least 4.5:1 on every surface and on `successContainer`; at limit and savings in progress stay neutral, see section 11) |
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
| 50/30/20 | Needs | `house` | `teal` |
| 50/30/20 | Wants | `shoppingBag` | `lilac` |
| 50/30/20 | Savings | `piggyBank` | `pink` |
| With family | Needs | `house` | `teal` |
| With family | Family Support | `heart` | `peach` |
| With family | Wants | `shoppingBag` | `lilac` |
| With family | Savings | `piggyBank` | `pink` |

Color keys live in `lib/domain/models/category_style_keys.dart` (`CategoryColorKeys`). `CategoryColors` in `app_colors.dart` maps each key to its hex, and widgets read it with `context.colors.category(key)`.

**Confetti** (`ConfettiColors`, only on "You're all set!"): `primary`, `primarySoft`, and the category colors `pink`, `gold`, `sage`, and `sky`. Decoration only.

### 2.6 Dark mode

Part of v1.0: Settings has an Appearance choice, System (default), Light, or Dark (section 10). System follows the phone, and changes at once when it does. Light and Dark ignore the phone. `ThemeMode` is chosen in one place, `TrakkiApp`, from the saved choice.

Everything follows the app's theme, not the phone's: the colors, the status and navigation bar icons, the mascot's shadow, and, on Android 12 and later, Android's own splash. On Android 11 and older that splash follows the phone, so it can be the other color for a moment before the app's first frame.

| Token | Dark hex |
|---|---|
| `surface0` / `surface1` / `surface2` | `#111113` / `#1B1B1E` / `#2A2A2F` |
| `surfaceInput` | `#1B1B1E` |
| `outline` | `#2C2C31` |
| `scrim` | `#000000` at 60% |
| `textPrimary` / `textSecondary` / `textDisabled` | `#F2F2F4` / `#A6A6AE` / `#6A6A72` |
| `textHint` | `#888890` |
| `accent` | `#F07FA8` |
| `primarySoft` | `#8A4A63` |
| `primaryContainer` / `onPrimaryContainer` | `#3D1B2A` / `#F8B4CB` |
| `success` / `warning` / `danger` | `#5CC493` / `#E5A84B` / `#F2705C` |
| `successContainer` / `warningContainer` / `dangerContainer` | `#15321F` / `#35280F` / `#3A1C18` |
| Category `plum` | `#A8609A` (the light one is 2.3:1 on a dark card) |

The same in both: `primary`, `onPrimary`, the Balance card's gradient, the other seven category colors, and the confetti.

- `primary` is only 3.6:1 on a dark card, too low for text. Pink text and icons on a surface are always `accent`; white on `primary` is 4.8:1.
- Tests check every dark pair: text at least 4.5:1 on all three surfaces and on its container, category colors and the line around inputs at least 3:1. Disabled text is not held to this.
- `primarySoft` is quiet on purpose (2.7:1 on a card). It never carries meaning alone: budget bars and the target line have a legend and stand beside `accent`.
- The pictures are never edited. Only the mascot's ground shadow is drawn in `surface2` (`mascotShadow`), because its light grey would glow.
- Known limits of the pictures: the pig's plum outline nearly disappears on a dark screen (her curly tail is filled with pink, so it still shows), and the splash word "Trakki" is 3.9:1, enough for large text only.
- To add a color, give it a light and a dark value in `AppPalette`, and add it to `test/app/theme/app_palette_test.dart`.

## 3. Typography

Font: **Plus Jakarta Sans**, bundled in `assets/fonts/` (weights 400, 500, 600, 700, 800). Do not load fonts from the network, since the app has to work offline.

Defined in `lib/app/theme/app_text_styles.dart`.

| Style | Size / line height | Weight | Use |
|---|---|---|---|
| `display` | 28 / 36 | 800 | Hero amount on the dashboard, and the headline "You're all set!" |
| `headline` | 20 / 28 | 700 | Screen titles, big KPI numbers |
| `title` | 16 / 22 | 700 | Card titles, section headers |
| `body` | 14 / 20 | 400 | Default text, inputs |
| `bodyStrong` | 14 / 20 | 600 | Emphasis in lists |
| `bodySmall` | 13 / 18 | 400 | Helper text, secondary info |
| `label` | 12 / 16 | 600 | Chips, captions, axis labels |

Rules:

- Use only these seven styles. Home's greeting is a `headline` that may shrink to 17 sp to stay on one row (section 10).
- Amounts use `bodyStrong` or larger. The one exception is an amount inside a pill or status chip (such as `BalancePill` and `StatusChip`), which uses `label`. Turn on tabular figures for money text if the font supports it, so digits line up in lists.
- Sentence case everywhere. No ALL CAPS.
- Do not go below 12 sp.
- A one-line label inside a button or pill (`AppButton`, `AppChoiceChip`, `AppSegmentedControl`, `StatusChip`) passes `AppTextStyles.labelHeightBehavior` to its `Text`. Plus Jakarta Sans has much more empty space above its capitals than below its baseline, so text centered by its line box looks low; this setting splits the extra line height evenly and leaves it off above the first line, which centers the letters within 1 px at any text scale. The seven styles themselves do not change.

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
- Bottom tab bar height: `tabBarHeight` (64), plus the system navigation area below it (see section 9).
- Room for the Add button: on screens that show the floating Add button (Home, Budget, Activity), scrolling content ends with extra bottom padding `addButtonClearance` (88 = `lg` margin + the 56 dp button + `lg` gap). The last item can then scroll fully clear of the button and the tab bar. The value comes from `AppScaffold.contentBottomPadding(context)`, so screens without the button (Insights, Settings, onboarding) get 0. A screen's main scrolling list uses it as its bottom padding. `EmptyState` adds it by itself when it is a screen's whole content.
- A lone main button at the bottom of a screen (the tour's "Get started", setup's "Continue") fills the content width: `AppButton` with `expand: true` inside the screen padding. The intro tour's sizes live in `AppTourSize` (`app_spacing.dart`).
- Label and value rows (such as Total income): the label takes the free width and wraps; it is never cut off. The value keeps its natural width, right-aligned at the row's end, and never takes more than half the row.
- Content stays in one column on phones. Do not build multi-column layouts for v1.

## 5. Elevation

Trakki uses **flat, neutral surfaces**: white cards on a light grey screen, and a slightly darker grey for anything inside a card. In dark, each level is a little lighter than the one below. The steps are faint in both, so cards have a thin outline. There are no drop shadows.

The levels are `AppSurfaceLevel` in `app_elevation.dart`, and the one gradient in `app_gradients.dart`.

| Level | Color | What sits here |
|---|---|---|
| 0 | `surface0` | Screen background |
| 1 | `surface1` | Cards, list groups, unselected chips |
| 2 | `surface2` | Anything inside a card: calculated fields, icon circles, nested rows, progress bar tracks |
| Overlay | `surface1` over a `scrim` that covers the whole screen, the Add button and tab bar included | Bottom sheets and dialogs |

Rules:

- No `BoxShadow` anywhere (a test checks it). Set `elevation: 0` and `surfaceTintColor: transparent` in the theme.
- Never put a Level 1 card inside another Level 1 card. Go to Level 2 instead.
- Nothing deeper than Level 2, with one exception: Home's Balance card (`AppCard`'s `prominent`), because it holds the screen's main figure.
- Pressed state: overlay `accent` at 8% on top of the current surface. A selected chip, which is `primary` itself, uses `onPrimary` at 8% (`pressedOverlayOnPrimary`). So does the Balance card, with the overlay drawn above the gradient, which would hide one below.

**Borders.** Only these five, all drawn without changing any size:
- Level 1 cards: 1 dp `outline`. `AppCard` adds it. Selected cards (pink fill), Level 2 cards, and the Balance card have none.
- Unselected `AppChoiceChip`s: 1 dp `outline`, like cards.
- Text inputs: 1 dp `textDisabled` at rest, because a field has the same color as the card it is on, and 2 dp `accent` while focused (`danger` with an error).
- The intro tour's speech bubble: 1 dp `outline`, like cards.
- The bottom tab bar: 1 dp `outline` on its top edge only. The bar and the cards are both `surface1`, so without it a card scrolling behind the bar blends into it.

Buttons never get borders.

**The one gradient: Home's Balance card.** It is still, and nothing else in the app has a gradient (a test checks that).
- The whole card goes from `balanceDeep` (up to 0.25) at the bottom left to `primary` at the top right. White on it is 4.8:1 or more.
- The shine starts in the top right corner: `balanceLight`, with a soft diagonal streak of white (22% at its middle, nothing at its sides), goes to `primary` in a circle, then fades out. With everyday amounts it covers about half the card.
- White text on anything lighter than `primary` fails 4.5:1, so the light circle always ends before the nearest text or icon (`BalanceShinePainter`). It reaches at most half the card's width, and less when long amounts or large text come closer. Only the fade, which is never lighter than `primary`, goes behind text.
- Text and icons right on the card are full-strength `onPrimary`; status colors and faded text are too hard to read there. A test draws the card and checks every pixel behind them. The one exception is the pill: `primary` text on an `onPrimary` fill (4.8:1), in both themes.

The ground under the intro tour's mascot is part of her pictures, not a shadow drawn by the app.

## 6. Editable versus calculated

This is a core requirement. The two types must never look alike.

| | Editable field | Calculated field |
|---|---|---|
| Fill | `surfaceInput` (white, or the card color in dark) | `surface2` |
| Line around it | 1 dp `textDisabled` (2 dp `accent` while focused) | None |
| Text color | `textPrimary` | `textSecondary` |
| Trailing icon | Pencil | Calculator |
| Behavior | Tap to type | Not focusable |
| Widget | `AppTextField`, `AmountField`, `PercentField`, `CountField` | `CalculatedField` |

Both always have a visible label above them.

Editable fields that show saved data get it as `value`. A new `value` replaces the text only while the field does not have focus, so data streaming back from the database never overwrites what the user is typing or moves the cursor. A read-only field (`DateField`) has no typing to protect, so it always shows the new `value`, even with focus.

A field loses focus when the keyboard closes (Android's back button included) or the user taps outside it, so no pink line or cursor stays behind. A drag is not a tap: the user can scroll while typing. A tap on another field moves the focus there.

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

Accounts have their own six icons: `wallet`, `money`, `bank`, `deviceMobile`, `creditCard`, `piggyBank` (`AccountIconKeys` in `lib/domain/models/account.dart`). `AppIcons.forAccountKey` falls back to `wallet`. They are always `accent`: accounts have no color of their own.

`user` is the person icon in the profile circle, and `bell` is the notification button on Home. `arrowsLeftRight` is a transfer. They are not category icons, so they are not in the registry.

**The logo** is a soft pink pig with a dark plum outline, peeking over the word "Trakki" in `primary`. The pictures are finished files: do not redraw, recolor, or edit them.
- `assets/brand/`: `peek` and `letter_0` to `letter_5` share one 1200 × 960 canvas. Stack them at the same size and they line up. Only the splash uses them (section 10).
- The mascot, only in the intro tour and on "You're all set!" (section 10): `guide_shadow`, `guide_base`, `guide_eyes_open`, `guide_eyes_happy`, `guide_mouth_smile`, `guide_mouth_open`, and `guide_arm` share one 1200 × 1360 canvas, stacked in that order. In dark, only `guide_shadow` is tinted as it is drawn (section 2.6). The arm turns around the point 66.7% across and 71.8% down. `guide_peek` is a separate 1200 × 960 picture. `guide_cheer_base`, `guide_cheer_arm_left`, and `guide_cheer_arm_right` are the celebrating mascot, on the same canvas as the standing one.
- App icon (Android): the pig peeking over a `primary` band, on `primaryContainer`. Android 8 and later use the adaptive icon (`ic_launcher_foreground` over `ic_launcher_background`, cut to the phone's own shape); older versions use `ic_launcher.png`.
- The `piggyBank` icon is still the one for savings and empty states.

## 8. Components

Every reusable component lives in `lib/shared/widgets/`. This is the full list. If you need something that is not here, add it to this table and to `shared/widgets/` at the same time.

| Component | Purpose | Notes |
|---|---|---|
| `AppScaffold` | Page frame with consistent padding and app bar (built) | Background `surface0`. Optional `title` (headline style), FAB, and bottom navigation. Body always clears the status bar and system navigation bar. Side padding `lg`; pass `padding: EdgeInsets.zero` for frames that hold other screens. With a FAB, passes `addButtonClearance` down to the screens in its body; read it with `AppScaffold.contentBottomPadding(context)` (0 without a FAB, see section 4) |
| `AppCard` | Level 1 container (built) | Radius `radiusMd`, padding `lg`, 1 dp `outline` border, no shadow. `level: AppSurfaceLevel.two` for a card nested inside another. Optional `onTap` with pressed overlay. `selected: true` fills it with `primaryContainer`. `prominent: true` gives it the gradient, for Home's Balance card only (section 5); it can be tapped but not selected. A tappable `prominent` card is announced as one button whose parts can still be read one by one. Only the plain Level 1 card has the border |
| `ChoiceTile` | One option in a pick-one list (built) | Built on `AppCard`. Title, optional description and icon; both texts wrap and are never cut off. Selected: `primaryContainer` fill plus a filled check icon (never color alone), announced as selected. `leading` replaces the icon with another widget, and `descriptionSemanticsLabel` with other words for screen readers. `footer` adds a widget under the description, such as the split bar on the starting plans |
| `CurrencyTile` | One currency in a pick-one list (built) | A `ChoiceTile` with the emoji flag (`headline`) on the left, the name, then "PHP · ₱" ("AED" alone when the symbol is the code). Announced as the name and code only. The phone's own emoji font draws the flag, so it looks a little different on each brand. Used by onboarding and the Currency sheet |
| `KpiCard` | One headline number with a label (built) | Built on `AppCard`. Label (`bodySmall`, `textSecondary`, two lines, then ellipsis) over the amount through `MoneyText` (`headline`). Optional `valueColor` (`success` for Saved). One size only: Home's one big number is Balance. No trend in v1 |
| `ChartCard` | Titled card that holds a chart (built) | Built on `AppCard`. Title (`title`, a heading for screen readers), optional subtitle, the chart, an optional legend. An `empty` widget replaces the chart and legend when there is nothing to plot |
| `ChartLegend` | Swatch and name per chart series (built) | `Wrap` of a `swatch` square in the series color and its name (`label`, `textSecondary`). A dashed series gets a dashed swatch, so it differs by more than color |
| `AppBarChart` | Bar chart of Money values (built) | `grouped` (bars side by side) or `stacked` mode. Takes x labels, `ChartSeries` (name, color, Money values) and a `semanticLabel`. Data only, no providers. Style from `ChartStyle` |
| `AppLineChart` | Line chart of Money values (built) | One or two `ChartSeries`; a `dashed` series is drawn dashed. Same rules as `AppBarChart` |
| `ChartStyle` / `ChartScale` | Shared chart look (built, `charts/chart_style.dart`) | See section 12. The only file where money becomes a `double`, for plot positions only |
| `AppButton` | Primary, secondary (tonal), and text variants (built) | 48 dp height, `radiusFull`, optional leading icon, loading state (spinner, taps blocked). `expand: true` fills the width. `labelMaxLines` (default 1) lets a label wrap, and the button grow, where it must stay whole at large text. The label is centered by `AppTextStyles.labelHeightBehavior` (section 3), not by padding: vertical padding stays 0 and the 48 dp minimum height centers the line. Never nudge a label's padding or position on a single screen |
| `AppIconButton` | Icon-only button (built) | 48 dp target, required `semanticLabel` (also the tooltip). `tonal: true` for steppers. `circled: true` puts the icon on a neutral 40 dp (`circleButton`) `surface2` circle, still with a 48 dp target (Home's bell). `showDot: true` puts an 8 dp (`badgeDot`) `accent` dot on the icon's top corner: there is something to see. The dot is silent, so the label must say it too. `iconStart` moves the icon off center, to line it up with text near it; the 48 dp target stays the same. Used by the back button on the setup steps |
| `AppTextField` | Editable text input (built) | See section 6. Label always visible above the field. Syncs from `value` only while unfocused. Loses focus when the keyboard closes or on a tap outside. A prefix always shows. `formatOnBlur` tidies the text when focus is lost. Errors are passed in, or come from an optional `validator` once the user has edited. Optional `leading` and `trailing` widgets beside the input. `large: true` uses `headline` for the main amount of a form. `maxLines` for notes. `readOnly` with `onTap` makes a field that cannot be typed in and opens no keyboard (used by `DateField`). A tap can still give it focus, but it always shows `value` |
| `ProfileNameField` | The optional profile name (built) | An `AppTextField` that shows "Keep the name to 15 characters or fewer." while the name is too long. Empty is fine. An older, longer name passed as `savedName` shows no error until it is changed. Used by onboarding's name step and the Profile screen |
| `AmountField` | Editable money input with currency prefix (built) | Returns `Money` (null while empty or invalid), parsed with integer math by `MoneyParser`. The symbol always shows, also while empty. Refuses letters and a third decimal as they are typed. `AmountInputFormatter` adds thousands commas while typing and keeps the cursor beside the same digits; erasing a comma erases the digit next to it. When the field loses focus, the amount gets two decimals ("12,345.00"); empty or invalid text stays as it is. Optional `validator` on the parsed amount. `large: true` for the main amount. The prefix and digits get smaller while they would not fit on the line (`AppTextField.shrinkToFit`); the field's height stays within 2 dp |
| `AppChoiceChip` | Pill chip for picking one of many (built) | 48 dp, `radiusFull`. Side padding `chipPadding` (20). Selected: solid `primary` with `onPrimary` text, announced as selected. It has no check mark: the one place where a choice shows by color alone (section 15). Unselected: `surface1` with a 1 dp `outline` border. Optional `icon` with its own `iconColor`; it stays when selected and turns `onPrimary`, so a chip never changes width. Used by the range chips on Insights, the Activity filters, and the transaction sheet's category picker. Label centered with `labelHeightBehavior` (section 3) |
| `AccountPicker` | Pick one account (built) | A `label` over `AppChoiceChip`s with each account's icon in `accent`. `onNone` adds a last chip, "None", selected while no account is, or not at all with `undecided: true`, while the user still has to choose. Optional `message` under the chips. Used by the transaction, transfer, pay, and income source sheets, and by setup |
| `AccountFields` | The name, amount, and icon of an account (built) | "Name", an `AmountField` "Amount", and an `IconPicker` with the six account icons. Reports each change and shows the account errors (section 10). Below zero, a `CalculatedField` "Amount now" sits above an empty "New amount". Optional `amountNote`. Used by the account sheet and setup |
| `PaydayFields` | When a source pays (built) | "Payday" as an `AppSegmentedControl` (No set date, Once a month, Twice a month), then its `CountField`s and helpers (section 10, Income source sheet). Reports the paydays, or null while they are not valid. `PaydayFields.amountLabel` names the amount to go with them. Used by the income source sheet and setup |
| `CountField` | Editable whole number with − and + (built) | Workdays, and the day a month starts on. `min` and `max`; reports only valid numbers that changed. Optional `onValidityChanged` reports on every edit whether the text is valid, so a form can turn Save off while the field shows an error. Errors: "Enter a number." and "Enter a number from 0 to 31.". Buttons are tonal `AppIconButton`s, disabled at the limits, and dismiss the keyboard |
| `PercentField` | Editable percent input (built) | Returns basis points (`30.25` → 3025), up to two decimals, 0 to 100, parsed with integer math by `PercentParser`. `%` suffix. Refuses letters and a third decimal as they are typed. Error: "Enter a percent from 0 to 100.". Syncs from `value` only while unfocused |
| `AppSegmentedControl` | Pick one of 2 or 3 options (built) | 48 dp, `surface2` track, selected option in `primaryContainer` with a filled check icon (never color alone), announced as selected in a group. Labels centered with `labelHeightBehavior` (section 3). A label that does not fit gets smaller; it is never cut off |
| `AppSwitchTile` | On/off setting with a label (built) | Label, optional helper text, Material 3 `Switch` (colors from the theme). The whole row toggles it, 48 dp minimum. Null `onChanged` disables it |
| `DateField` | Date picker field (built) | Looks like an editable field (same fill, pencil icon) and shows the date as `DateFormatter.day` ("Nov 3, 2026"). Tapping opens the platform date picker (`surface1`, like other dialogs), limited by optional `firstDate` and `lastDate`. Reports a calendar day (`DateOnly`). Cannot be typed in, so it always shows `value`, even when a tap gives it focus |
| `CalculatedField` | Read-only calculated value (built) | See section 6. Shows `Money` through `MoneyText`, `surface2` box, calculator icon, read-only semantics, optional helper text. `CalculatedField.text` shows a read-only value that is not money (such as a category's kind) in the same style |
| `IconPicker` | Pick a category or account icon (built) | Grid of the 16 category icons, or of the icons given in `icons` (accounts, section 7), each a 48 dp square. Selected: `primaryContainer` fill plus a filled check (never color alone). Each is announced by name ("Game controller") and selected state |
| `ColorPicker` | Pick a category color (built) | The 8 category colors (section 2.5) as 48 dp circles. Selected: a `textPrimary` check on a `surface0` disc, readable on every swatch. Each is announced by name and selected state |
| `MoneyText` | Formats and displays `Money` (built) | The only way to show money. Takes a text style token, optional color and formatter. Tabular figures, single line. An amount that does not fit shrinks, never cut off: six figures stay at 12 or more on a 320 dp phone with every currency, also at 2x text (a test checks it). `signed: true` puts "+" before positive amounts (negative ones always show "-"), so direction is in the text, not only the color |
| `CategoryIcon` | A category's round icon (built) | Icon (`inline`) in its category color on a `surface2` circle (`xxl`). Takes the saved icon and color keys; unknown keys fall back. `CategoryIcon.custom` for a non-category icon (income, accounts). Used by `CategoryTile`, `TransactionTile`, Home's "Where it went", and the Accounts screen |
| `ProfileAvatar` | The profile circle (built) | 40 dp (`circleButton`) `surface2` circle in a 48 dp touch target, with the name's first letter as a capital (`title`, `textPrimary`), or the `user` icon without a name. Large text shrinks to stay inside. Pressed overlay, announced as the button "Profile and settings". Opens Settings |
| `SectionHeader` | Section title with optional action (built) | `title` style, marked as a heading for screen readers. The action is a text `AppButton` |
| `CategoryTile` | Icon, name, allocated, actual, progress (built) | Used on budget screen and dashboard. Takes a `CategoryLine` and a formatter, does no math. Category icon in its category color on a `surface2` circle, name (2 lines), `StatusChip` with the section 11 text, `AppProgressBar`, then Allocated (Target for savings), Spent (Saved for savings), and Left (To go for savings, never below zero). No allocation and nothing spent shows "Not set". An archived category also shows a neutral "Archived" `StatusChip` (no icon, no status color). Optional `onTap` |
| `AppListTile` | One row in a settings list (built) | Optional leading widget, title, optional subtitle (`textSecondary`), optional trailing widget. 56 dp minimum (`listTileMinHeight`), one line each with ellipsis; `titleMaxLines` (default 1) lets a title wrap where it must stay whole at large text. When the subtitle loads later than the row, `reserveSubtitle: true` keeps an empty subtitle line until it arrives, so the row never changes height. With `onTap`, the whole row is pressable with the pressed overlay. Sits inside an `AppCard`, no border |
| `TransactionTile` | One transaction row (built) | `CategoryIcon` (income: `coins` in `accent`), the note or else the category name ("Income" for income), then "Category · Nov 3, 2026", and the signed amount through `MoneyText` ("-₱250.00", income "+₱1,000.00" in `success`, a savings deposit "+₱500.00" in `textPrimary`, archived categories included). Received pay passes `sourceName`: "Salary" over "Pay · Nov 15, 2026", or its note over "Salary · Nov 15, 2026". Text ends with ellipsis; the amount never takes more than half the row. Optional `dateLabel` replaces the full date where it cannot fit (only the intro tour, "Today"). Optional `onTap`, 48 dp minimum |
| `EntryRow` | The layout of one logged entry (built) | An icon, a title over a caption, and an amount on the right that never takes more than half the row. `TransactionTile` and Activity's `TransferTile` are built on it, so their rows line up. `titleMaxLines` (default 1). Optional `onTap` with the pressed overlay, 48 dp minimum |
| `AppProgressBar` | Progress toward an allocation (built) | Track `surface2`, fill uses status color, `radiusFull`, 8 dp tall. Fill clamped to 0–100%; animates with `AppMotion`. Also shows onboarding's setup progress, filled with `accent`, and each category's share in Home's "Where it went", filled with its category color. Give it the full width: in a loose space its track shrinks to the fill |
| `StatusChip` | Small label such as Over budget or On track (built) | Icon plus text. Background is the status container (`surface2` for neutral states), text `textPrimary`, icon in the status color. Colors and icons come from `StatusStyle` (section 11). No status: neutral label without an icon. Label centered with `labelHeightBehavior` (section 3) |
| `WarningBanner` | Inline warning or error message (built) | Uses status containers. Tones `warning` and `danger`, each with its own icon. Announced when it appears |
| `EmptyState` | Illustration, message, and one action (built) | Piggy theme: icon (default `piggyBank`) on a `primaryContainer` circle, optional title, message, optional tonal action. As a screen's whole content it leaves room for the Add button at the bottom; inside a list it does not, because the list already does. `compact: true` is for one empty section of a screen: an `AppCard` with a smaller icon beside the title (`bodyStrong`) and message, and the button below. Used on Budget |
| `AppPageIndicator` | Dots for swipeable pages (built) | 8 dp (`pageDot`) dots in `primarySoft`; the current page is a 24 dp (`pageDotActive`) pill in `accent`, so it differs by shape as well as color. The width animates with `AppMotion` (none with reduce motion). Announced as "Page 2 of 3". Not interactive. Used by the onboarding intro tour |
| `MonthSwitcher` | Previous, current, next period selector (built) | Takes the period's first and last day and two callbacks; a null callback disables that arrow. Label like "Nov 3 - Dec 2, 2026" from `DateFormatter.range`. Arrows are 48 dp `AppIconButton`s labelled "Previous period" and "Next period" |
| `AppBottomSheet` | Modal sheet (built) | `AppBottomSheet.show(context, title, child)`. `radiusLg`, `surface1` over the scrim, no shadow, drag handle. Opens above the whole app, tab shell included. Its content stays clear of the status bar and the system navigation area, scrolls, and moves above the keyboard. Close it with `AppBottomSheet.close(context, result)`, never `Navigator.pop`: it does nothing when the sheet is already closing, so a save that finishes late never closes the screen behind it. For a title or buttons that change with the form, `AppBottomSheet.showBody(context, builder)` with an `AppSheetBody(title, child, footer)`: the optional `footer` stays pinned below the scrolling content. Returns the value the sheet is closed with |
| `AppSnackbar` | Brief confirmations (built) | `AppSnackbar.show(context, message)`, or `AppSnackbar.showOn(messenger, message)` with a `ScaffoldMessenger` looked up before an `await` (for example when the sheet that started it has closed). A new message replaces the one showing. Look comes from the theme: `textPrimary` background, `surface0` text (dark on light, and light on dark), floating, no shadow |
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
| Home | `house` | Getting-started steps, Balance (all accounts), then "Where it went" and "Recent" for the current period |
| Budget | `wallet` | Income, allocations, and category tracking for the selected period |
| Activity | `receipt` | Transaction list |
| Insights | `chartBar` | This week's spending by day, then figures and charts for a range of periods |

Settings is not a tab. The profile circle on Home opens it, and Back returns to Home. Home stays highlighted on Settings and on every screen under it, also when Budget opened that screen.

- A floating **Add** button, a 56 dp (`addButtonSize`) `primary` circle with an `onPrimary` `plus`, opens the add-transaction bottom sheet. It shows on Home, Budget, and Activity themselves, not on Insights, and not on a screen opened from a tab (Settings, Profile, Notifications, Accounts).
- While any sheet is open, its scrim covers the Add button and the tab bar, so neither can be tapped. Back, a tap on the scrim, or a swipe down closes only the sheet.
- Use Material 3 `NavigationBar`, themed with `surface1`. There is no pill behind the active tab (the indicator is transparent): its icon is filled, and its icon and label are `accent`. The others are `textSecondary`. Its Material elevation stays 0, and a 1 dp `outline` line is painted over its top edge, so its height does not change (section 5).
- The bar is `tabBarHeight` (64) tall instead of Material's default 80, set once in the theme. Labels always show. Flutter stops growing tab labels at 1.3x text size, so the tallest content is about 57 dp (32 for the transparent indicator around the icon, 4 gap, 21 label) and fits at every text size. If labels should ever grow past 1.3x, the bar must grow too: a 2x label needs at least 68 dp.
- System bars: the app draws edge to edge, with a transparent status bar and navigation bar, dark icons in the app's light theme and light icons in its dark theme (whatever the phone uses), and no system contrast scrim (`AppSystemBars.styleFor`, applied once in `app.dart` and the app bar theme). The screen background (`surface0`) shows behind the status bar. The tab bar (`surface1`) fills the gesture area on the shell; on other screens the screen background does. `AppScaffold` keeps content clear of both bars.

## 10. Screen notes

**Splash** (`features/splash/`). Plays once per cold start over the whole app, which loads underneath. Background `surface0`. Times are in `AppSplashMotion`, sizes in `AppSplashSize`.
- Android's own splash comes first: plain `surface0` (`#F7F7F8`, or `#111113` in dark) with no picture and no launcher icon. On Android 12 and later it follows the Appearance choice, on older versions the phone. It stays until all pictures and the saved settings (they hold the Appearance choice) are ready, so Flutter's first frame is already in the chosen theme, also with reduce motion. If the settings are not ready 1 s after the pictures, the splash plays anyway, in the phone's theme until they are.
- The same animation plays on every cold start, before and after onboarding. It takes 1 s and starts to move at once:

| Time | What happens |
|---|---|
| 0 to 0.35 s | The peeking pig rises with a slight overshoot, in a 300 × 240 dp box in the center of the screen, cut off at 61% of its height so it comes from behind the word |
| 0 to 0.6 s | The six letters bounce in one after another |
| 0.6 to 0.8 s | The finished logo holds |
| 0.8 to 1.0 s | Fade out |

- Coming back from the background never replays it.
- Taps never reach the app while it shows. A tap skips to the fade.
- Reduce motion: no movement and no fade. The finished logo shows for 0.6 s.
- Screen readers get one label, "Trakki". The app underneath is hidden from them until the splash is gone.

**Startup.** Normally hidden behind the splash, and seen only if loading takes longer. While settings load, a plain `surface0` screen with a small spinner and nothing else, so neither onboarding nor the app flashes. If settings cannot load, an `EmptyState` with "Try again".

**Onboarding.** An intro tour of three pages, then six setup steps with one question each (name, currency, month start day, template, accounts, income).

*Intro tour* (`features/onboarding/presentation/widgets/tour/`). A `PageView`: swipe, tap Next, or tap Skip. Nothing about it is saved; closing the app mid-onboarding starts again on page 1.
- Each page: an illustration, then a heading (`headline`, announced as a heading) and a description (`body`), both centered. The illustration keeps its shape and shrinks first on small screens and large text; if the page still does not fit, it scrolls. The controls below never scroll away.
- The heading and the description start in exactly the same place on all three pages, so nothing jumps on a swipe (a test compares them). The illustration area takes the height above `AppTourSize.textReserve` × the text scale, at least `demoMinHeight`, whatever the page's own text; the illustration (at most `demoMaxHeight`) sits at its bottom, near the heading. The heading keeps the height of the tallest of the three, so at large text a one-line heading can have an empty line under it. A longer description only grows downward.
- Copy:
  1. "Welcome to Trakki" / "A simple way to plan your money, track what you spend, and watch your savings grow."
  2. "Plan every peso" / "Split your income into categories like savings, wants and family support, each with its own budget."
  3. "Track as you go" / "Log an expense in a few taps and see right away how each category is doing."
- `AppPageIndicator` centered above the bottom row on every page ("Page 1 of 3").
- Pages 1 and 2: "Skip" (text `AppButton`) on the bottom left, "Next" (primary) on the bottom right; at large text they share the row. Page 3: only "Get started" (primary), full content width, in exactly the place of "Continue" on the setup steps, `lg` from the bottom (tests compare them). Skip and Get started open the name step; Next moves one page (200 ms, `easeOutCubic`; a jump with reduce motion).
- "Get started" fades page 3 out while the name step fades in (`TourSetupFade`, 250 ms, `AppTourMotion.setupFade`). Taps do nothing during the fade, because "Continue" on the name step sits where "Get started" was. With reduce motion there is no fade. Skip, going back to the tour, and the setup steps between each other always change at once.
- Back: the system back gesture on pages 2 and 3 goes to the previous page; on page 1 it leaves the app. Back on the name step (button or gesture) returns to the tour on the page the user left.
- Illustrations (decorative: no taps, skipped by screen readers, text scale held at 1.0 inside, drawn on a fixed `AppTourSize.canvas` and scaled to fit). Amounts are fixed demo values, the With family template (PRD 6.5) on ₱14,000.00, shown through `MoneyText`:
  - The mascot is the `guide_*` pictures (section 7), moved by `TourGuidePose` and `TourPeekPose`. Times are in `AppTourMotion`, sizes in `AppTourSize`. Everything stays inside the canvas, at every moment (a test checks the pixels).
  - Each page plays once, then holds the same frame that reduce motion shows, and nothing runs: page 1 for 3.5 s, page 2 for 4.7 s, page 3 for 4 s. The cards on pages 2 and 3 take the first 3.5 s. A page plays again when it, or the app, comes back.
  1. The mascot (280 dp tall, open eyes) says hello once. She bobs up 6 dp at 0.5, 1.5, and 2.5 s over a shadow that stays still. Her arm turns to -20° at 0.5 s and +10° at 1 s, and so on until 3 s, then rests by 3.5 s. Her mouth swaps between open and smile every 0.3 s from 0.3 to 3 s, then smiles. A `SpeechBubble` "Hi!" (`surface1`, 1 dp `outline`, `headline` in `accent`) at her top right pops in at the start and stays. Reduce motion: arm at rest, smile, bubble showing.
  2. The mascot (`guide_peek`, 110 dp wide) rises once from behind the right side of the "Total income" card, rests her paws 5 dp over its top edge, bobs 3 dp twice (2 s each), then stays still. The card (₱14,000.00) is there from the start, then Needs, Family Support, Wants, and Savings (the template's icons and colors) appear one by one, each counting up to its amount (₱7,000.00, ₱2,800.00, ₱2,100.00, ₱2,100.00) while its bar fills to its share. Nothing is left over, so there is no "Unallocated" line. The group sits in the middle of the canvas: the space above her and below the cards differs by at most `sm` (a test checks it).
  3. Wants ("On track" the whole time) and Savings, with an empty "Today" list. The "+" pulses, "Lunch" (−₱350.00, Wants) slides in, the Wants bar grows and Left counts down to ₱1,750.00. Then a savings deposit (+₱500.00) slides in on top and Savings moves forward. No warning look anywhere. The mascot (110 dp tall) stands to the right of the two rows and waves gently; when the deposit lands she gets happy eyes, which stay, and hops twice (8 dp, done at 3.36 s). Then the wave gets smaller until her arm is at rest at 4 s. The rows are narrower to make room and slide in beside her, never across her. The full date does not fit there, so they say "Wants · Today" and "Savings · Today". Reduce motion: happy eyes, arm at rest.

*Setup steps.* One question per screen.
- On top, one under the other: the back button alone on its row, then `xs` below it `SetupProgress`: "Step 1 of 6" (`label`, left-aligned) over an `AppProgressBar` in `accent`, the full content width, that is full on step 6. Announced only as "Step 1 of 6". The question starts `xl` below the bar.
- These three stay in the same place on every step and while the content scrolls under them, at every text size. Scrolled content stops `sm` below the bar.
- The step text, the bar, the question, and the fields share one left edge, the screen padding. The back arrow's drawn line starts there too. Its glyph has empty space on its left (`AppIconSize.caretInset`), so the 48 dp button starts at the screen edge and `iconStart` places the arrow inside it (a test checks the pixels).
- Each step is a heading (`headline`) and its input, starts scrolled to the top, and has no explanatory text except the hints on steps 3, 4, and 5, the helpers of the payday fields, the start day's preview, and the choices' own descriptions.
- The main button is pinned at the bottom and stays above the keyboard: "Continue", in the same place on steps 1 to 5. On step 5 the accounts' total is pinned above it. On step 6 the text button "I'll add it later" is in that place, and "Start tracking" is `xs` above it. There is no Skip button.
- Back (button or gesture) goes to the previous step and keeps every answer; from step 1 it returns to the tour. Nothing is saved until step 6 is finished.

1. "What should we call you?": a `ProfileNameField` "Your name". It can be left blank. A name that is too long turns "Continue" off.
2. "Which currency do you use?": the 15 currencies (PRD section 7) as `CurrencyTile`s (PHP selected).
3. "When does your budget month start?": "Your budget resets on this day, like payday.", then two parts (sizes in `AppCalendarSize`):
   - `StartDayGrid`: an `AppCard` with days 1 to 28, seven to a row (1 selected). The selected day is a 40 dp filled `primary` circle with its number in `bodyStrong`, `onPrimary`; the others are `body` with no circle. The whole cell can be tapped. It is 48 dp tall, and as wide as the screen allows: 48 dp from a 376 dp wide screen, about 46 dp at 360, and 40 dp at 320, the one exception to the 48 dp minimum. The card's side padding is only `xs` for this reason. A number shrinks only when large text would not fit its circle. Each is announced as the button "Day 15" and its selected state.
   - `BudgetMonthPreview`: the `SectionHeader` "Your budget month", then two calendar pages (`AppCard`s, 96 dp wide: the short month in `title`, `onPrimary` on a `primary` header, over the day in `display`) with an `arrowRight` between them, for the first and last day of the current period (`BudgetPeriod.containing` and the app's clock), then "Starts again every 15th" (`bodySmall`, `DateFormatter.ordinal`). Announced as one sentence with the full dates, again whenever it changes: "Your budget month: Dec 15, 2026 to Jan 14, 2027. Starts again every 15th". The arrow is silent.
   - A new day fades in on the grid and the pages (section 13).
4. "Pick a starting plan": "How your money gets split. You can change it later.", then 50/30/20 (selected, `chartPieSlice`), With family (`heart`), and Blank (`squaresFour`) as `ChoiceTile`s with a short description each. For the first two it states every percentage ("Needs 50%, family support 20%, wants 15%, and savings 15%."). Under it, a `TemplateSplitBar`: 8 dp tall with `radiusFull` ends, one segment per category in its category color, as wide as its percent, with 2 dp (`AppStroke.thin`) between them. It is decorative and skipped by screen readers. Blank has none.
5. "Where is your money?": "Type how much is in each one.", then one `AppCard` per account in the order they were added (an `AppListTile` with its icon in `accent`, the name, the amount, and a pencil), and a tonal "Add account" button. It starts with Cash (`money`) at ₱0.00.
   - A row or the button opens `SetupAccountSheet` ("Edit account" or "Add account"): `AccountFields`, with Save pinned in the footer and off until every field is valid. A row at zero opens with an empty amount, which stays zero when left alone. An existing account also has the text button "Remove". It asks nothing, because nothing is saved yet.
   - "Total" is pinned above "Continue", so it stays in view with many accounts. With no accounts it is hidden, and "Continue" still works.
6. "Add your income": name (placeholder "e.g. Salary"; left blank it is saved as "Salary", and nothing says it is optional), pay model (Fixed or Per day, Fixed selected whatever the template), `PaydayFields` ("No set date" selected), an `AmountField` labelled "Amount each month", "Amount each payday" (two paydays, with the `CalculatedField` "Comes to each month" under it), or "Daily rate", which "Start tracking" needs, then `AccountPicker` "Goes to" with the accounts of step 5 and "None" (selected at first, and again when the chosen account is removed; left out with no accounts). Paydays that are not valid show the error of the income source sheet. A name over 30 characters shows "Keep the name to 30 characters or fewer." while typing. "Start tracking" can always be tapped, the one exception to Save being disabled until every field is valid, because the error can be off screen. Without an amount above zero it shows "Enter an amount above zero." or "Enter a daily rate above zero." under the field. With any error it saves nothing and scrolls the first one into view on every try. "I'll add it later" saves everything but the income, accounts included, whatever these fields hold. While either saves, "Start tracking" shows its loading state and both ignore taps. If saving fails, a `WarningBanner` at the end of the content scrolls into view and says nothing was saved.

**You're all set!** (`AllSetScreen`, `/all-set`). Shown once, right after step 6 saves setup, with or without income, then Home (PRD 6.1). It loads no data, so it has no empty, loading, or error state. Times are in `AppCheerMotion`, sizes in `AppCheerSize`.
- The mascot, the headline "You're all set!" (`display`, centered, announced as a heading), and a full-width "Go to Home" at the bottom, in exactly the place of "I'll add it later" (a test compares them). No other text. It opens with no page transition.
- The mascot is 299 dp tall, with `jumpRoom` (56) above her. When space runs out only she shrinks, and her jump with her. Layers, bottom to top: `guide_shadow`, `guide_cheer_base`, `guide_eyes_happy`, `guide_mouth_open`, `guide_cheer_arm_left`, `guide_cheer_arm_right`. They are loaded on setup step 6, so none pops in.
- She jumps every 900 ms while the screen is open. Points are shares of the picture:

| Part | Turns or scales around | Movement |
|---|---|---|
| All but the shadow | 0.5, 0.96 | 12%: x1.08 y0.90. 40%: up 51 dp, x0.95 y1.06. 68%: landed, x1.09 y0.89. 82%: x0.98 y1.02. 0% and 100%: rest |
| Left arm | 0.353, 0.718 | -8° at 0% and 100%, +16° at 40% |
| Right arm | 0.647, 0.718 | The left arm, mirrored |
| Shadow | 0.5, 0.97 | Full at 0% and from 68%; at 40%, 60% wide at 60% opacity |

- Confetti (`Confetti`, a `CustomPainter`) plays once, for 3 s: 100 small rectangles and dots shoot from the two bottom corners of the screen, spread over its upper two thirds, then fall, spin, and fade. It is behind the mascot and the text, and taps pass through it.
- In the background everything pauses, and it continues on return. Reduce motion: she stands still, with no confetti. Screen readers get only the headline and the button.
- The layout ignores the keyboard, which may still be closing from step 6, so nothing moves.

**Home** (`OverviewScreen` in the code). A greeting, the profile circle, and the bell in place of a title. Then the getting-started card, until its steps are done. Then a card per payday to confirm. Then the Balance card, with the only big number on the screen, then "Where it went", then "Recent". Everything is for the current period, except the balance itself, which carries over.

What is built:
- Header (`HomeHeader`, rules in PRD 6.13): on the left today's date in `bodySmall`, `textSecondary` ("Saturday, December 26"), over the greeting with the name in `headline` ("Good evening, Ana!"), announced as a heading. When the greeting does not fit on one row at 20 sp, it takes the largest size that does, down to 17 sp (`AppTextStyles.greetingMinSize`); if 17 is still too wide, it wraps at 17. The phone's text size setting applies on top. `sectionGap` below it. On the right, after an `md` gap, a `ProfileAvatar` and then the notification bell (PRD 6.14): a `circled` `AppIconButton` with `bell`, a dot while there are notifications, announced as "Notifications, 2 warnings" ("Notifications" with none). It is not an app bar, which has one line of fixed height: the greeting may wrap between words, and the header scrolls with the page. When the longest word of the date, or of the greeting at 17 sp, does not fit beside the buttons (large text, a very long name), both move below the buttons at full width, so nothing is cut off. Only a name wider than the whole screen breaks inside a word. It also shows above the loading and error states.
- Getting-started card (`GettingStartedCard`, an `AppCard`, rules in PRD 6.11): the heading "Getting started", "1 of 3 done" under it, then three `AppListTile`s: "Add your income", "Plan your budget", "Log your first expense". A done step has `checkCircle` in `success` and "Done", and cannot be tapped. A step left has `circle` in `textSecondary`, "To do", and `caretRight`, and the whole row opens it. Each row is one announcement ("Add your income, To do"). Titles wrap at large text. It loads with the rest of the screen, so it never flashes.
- Payday cards (`PaydayCards`, rules in PRD 6.18), only while there is something to confirm. Each `PaydayCard` is an `AppCard`: the source's name (`title`), "Payday Nov 15, 2026" (`bodySmall`), the expected amount (`headline`, or "No workdays entered yet" in `bodyStrong`), "To GCash" ("No account", "BPI is archived"), and `caretRight`. That part is one button and opens the pay sheet. Under it, on the right: "Not yet" (tonal) and "Received" (primary), stacked when large text does not fit. "Received" shows the snackbar "Pay received". Two cards show, `cardGap` apart, then the text button "Show 3 more".
- Balance card (`BalanceCard`, a `prominent` `AppCard`, rules in PRD 6.12), `sectionGap` above and below. Everything on it but the pill is `onPrimary`. The whole card is one button, announced as "Accounts", that opens the Accounts screen. It has no edit button or arrow:
  - The heading "Balance" (`title`), then the balance in `display`. Below zero it reads "-₱320.00" after a `warningOctagon` icon, announced as "Below zero". With no active account, "Add your accounts" (`headline`) takes its place, with no icon and no pill.
  - `BalancePill`: a white (`onPrimary`), `radiusFull` pill, at least 24 dp tall, with `label` text in `primary`: "▲ ₱1,200.00 this period" or "▼ ₱1,200.00 this period". It is left out when nothing changed. The triangles are announced as "Up" and "Down". It shrinks to fit.
  - Under it, side by side: "Income" with `trendUp` and "Expenses" with `trendDown` (`inline` icon, `bodySmall` label), each over its amount (`title`), with a 1 dp `dividerOnPrimary` line between them. When either does not fit in half the card (large text), they stack, without the line. Each is one announcement ("Expenses, ₱1,760.00").
  - Amounts shrink to fit the card instead of being cut off. No explanatory text: with no income it shows ₱0.00.
- "Where it went" (`WhereItWentCard`, a `ChartCard`): one row per category in `sortOrder`, archived ones last. Each has its `CategoryIcon`, the name (`bodyStrong`, two lines, then ellipsis), and the amount on the right (never more than half the row), over an `AppProgressBar` in the category color. An archived one has the neutral "Archived" `StatusChip` under its name. The bar is the category's share of all the category totals, savings included (`CategoryTotal.shareBasisPoints`). Each row is one announcement: name, amount, and percent. With no categories, the card is left out.
- "Recent" (`RecentCard`, an `AppCard`, rules in PRD 6.8): a `SectionHeader` with the action "See all", then up to 3 `TransactionTile`s, as on Activity. A row opens the edit sheet. "See all" opens Activity on the current period, on top of Home, so Back returns. With no transactions in the period, the card is left out.
- No period with data at all: only the greeting and the getting-started card, which is this screen's empty state, plus the Balance card once there is an account. Loading and error states ("We couldn't load this screen. Your data is still on this phone." with "Try again").
- The list ends with the Add button clearance; the Add button opens the transaction sheet.

**Insights** (`InsightsScreen`, `/insights`). Title "Insights", no Add button. The week, then the range chips, the figures, and the chart cards stacked vertically.
- "This week" (`WeekCard`, an `AppCard`, rules in PRD 6.15), `sectionGap` below it:
  - The heading "This week" (`title`) with the dates on the right, "Dec 20 - 26" (`bodySmall`, `DateFormatter.week`; they move below at large text), then the week's total (`headline`).
  - Seven bars, `weekBarWidth` (24) wide in a plot `weekHeight` (120) tall, from the shared `ChartStyle` and `ChartScale`. There is no value axis or guide line, because a tap gives the exact amount.
  - Today's bar is `accent`, the others `primarySoft`. Under each bar are the day name and date number: `bodyStrong` for today, `body` in `textSecondary` for the rest. They shrink at large text. No "Today" label. Days still to come are empty.
  - A tap anywhere in a day's column, labels included, shows its amount in the chart tooltip, and it stays until another tap on that day or on another one. A day with nothing spent does nothing.
  - Screen readers get one summary with each day so far, its full date, and its amount.
- Range chips (`AppChoiceChip`, one row that scrolls sideways): This period (default), Last 3, Last 6, All time, Custom. The choice is Insights' own (not Home or the Budget and Activity period) and survives tab switches.
- Custom opens a sheet "Custom range" with "From" and "To" `MonthSwitcher`s (24 periods back up to today's period). From after To shows the danger banner "Pick a From month that is not after To." and disables Save.
- Under the chips, a caption "Nov 3, 2026 - Dec 2, 2026 · 2 periods" (`DateFormatter.day`, "1 period" for one). The range starts no earlier than the first period with data and ends no later than today's, so Last 6 with data in two periods says "2 periods".
- `KpiCard`s (`KpiGrid`): "Planned income" at full width, then "Spent" and "Saved" side by side at equal heights, Saved in `success`. The name says it is not Home's Income, which is money received.
- Four `ChartCard`s:
  1. "Planned income per period": bars in `accent`. Empty: "No income in this range."
  2. "Spending by category" (savings is left out): stacked bars in category colors, with a legend; categories with nothing spent in the range are left out. Empty: "No spending logged in this range."
  3. "Savings progress" ("Running total since the start of the range."): cumulative saved in `accent`, cumulative target dashed in `primarySoft`, with a legend. Empty: "No savings category yet. Add one in Settings."
  4. "Budget versus actual" (for savings, the budget is the target): grouped bars per category, Budget in `primarySoft` and Actual in `accent`, with a legend. Empty: "No categories yet. Add some in Settings."
- No danger color in any chart; savings never looks like a warning.
- No period with data at all: `EmptyState` with `chartBar`, "Nothing to show yet" / "Log an expense or income to see it here." A range that ends before the first period with data: "Nothing in this range." Loading and error states, with the same words as Home.

**Profile** (`ProfileScreen`, `/overview/profile`, inside the tab shell so the tab bar stays, with Home highlighted; back button in the app bar, no Add button). Opened by the first row of Settings.
- Title "Profile", a `ProfileNameField` "Name", then Save (disabled until the name changes, and while it is too long) and, when a name is saved, the text button "Remove name". Saving an empty field removes the name too.
- Saving or removing returns to Settings with the snackbar "Name saved" or "Name removed". A failed save shows a banner and stays. Back leaves without saving.
- Opening the screen hides any snackbar, which could cover the buttons. Loading and error states.

**Notifications** (`NotificationsScreen`, `/overview/notifications`, inside the tab shell so the tab bar stays, with Home highlighted; back button in the app bar, no Add button). Opened by the bell on Home. Rules in PRD 6.14.
- Title "Notifications", then one `NotificationTile` (an `AppCard`) per item, `cardGap` apart. The whole card is one button and one announcement, and opens Budget on the current period.
- The plan over income comes first: a `warningOctagon` icon in `danger` beside Budget's banner text, "Your budget is ₱X over your income. Lower an allocation to fix it." (`bodySmall`).
- A category: its `CategoryIcon`, name (2 lines), and the same `StatusChip` as on Budget ("92% used", "Over by ₱320.00"). An archived one also has the neutral "Archived" chip.
- Empty: `EmptyState` with `bell` and only "Nothing needs your attention." Loading and error states ("We couldn't load your notifications. Your data is still on this phone." with "Try again").

**Accounts** (`AccountsScreen`, `/overview/accounts`, inside the tab shell so the tab bar stays, with Home highlighted; back button in the app bar, no Add button). Opened by Home's Balance card. Rules in PRD 6.16.
- Title "Accounts", then an `AppCard` with "Total" (`bodySmall`, `textSecondary`) over the total in `display`, a tonal "Add account" button (with two or more active accounts, a tonal "Transfer" button with `arrowsLeftRight` takes the right half of its row), and the active accounts, oldest first. Each is an `AppCard` with an `AppListTile`: its icon in `accent` (`CategoryIcon.custom`), the name, and on the right its amount (never more than half the row). Tapping one opens the edit sheet.
- An amount below zero, the total included, has a minus sign after a `warningOctagon` icon (`AccountAmount`).
- Archived accounts sit in a collapsed "Archived" section ("2 archived"), shown only when there are any, with no amounts, because they are not in the total. Each has a "Restore" text button ("<name> restored").
- No accounts: "No accounts yet" / "Add one to see your Balance.", with "Add account". With only archived ones, the same text takes the place of the total. Loading and error states ("We couldn't load your accounts. Your data is still on this phone." with "Try again").

**Account sheet** (`AppSheetBody`, Save pinned in the footer).
- Title "Add account" or "Edit account". "Name" (up to 30 characters), an `AmountField` "Amount", then "Icon" (`IconPicker` with the six account icons, `wallet` first).
- Editing shows the amount now in the field, with the note "Changing the amount is not income or an expense." under it. For an account below zero, a `CalculatedField` "Amount now" shows it and the field is an empty "New amount", because a typed amount is never below zero. An amount left alone is not saved.
- Save stays disabled until every field is valid. Errors: "Enter a name.", "Keep the name to 30 characters or fewer.", "Enter an amount of 0 or more.". Snackbars "Account added" or "Saved changes"; a failed save shows a banner and changes nothing.
- Edit mode adds a text button Archive. It asks inside the sheet ("Archive GCash? Its ₱350.00 leaves your Balance. Restoring brings it back.", without the money part at zero, with Keep it / Archive), then closes with "Archived".

**Transfer sheet** (`TransferSheet`, `AppSheetBody`, Save pinned in the footer). Opened by "Transfer" on the Accounts screen, or by tapping a transfer on Activity (edit mode). Rules in PRD 6.17.
- Title "Transfer" or "Edit transfer". A large `AmountField` "Amount", then `AccountPicker`s "From" and "To", then `DateField` "Date" (default today, with the same limits as a transaction's).
- While To is empty, "Choose an account." shows under it. Save stays disabled until every field is valid. The other errors: "Enter an amount greater than 0." and "Pick today or an earlier day."
- Warning banners above Save, which stays enabled: "GCash will go to -₱200.00." for each account the transfer would lower to below zero, and, in edit mode with one side archived, "BPI is archived, so changing this changes your Balance."
- Edit mode adds a text button Delete. It asks inside the sheet ("Delete this transfer? This can't be undone.", then the archived note when it applies, with Keep it / Delete).
- Snackbars "Transferred", "Saved changes", and "Deleted". A failed save shows a banner and changes nothing.

**Budget.** `MonthSwitcher` on top. A card with income sources (editable workdays, calculated income). A card with allocations (percent or fixed, calculated amount beside each). An "Unallocated" row, visible whenever the period has income or an allocated amount (exact rule below), with an "Add to savings" toggle. A list of `CategoryTile`s with progress. Over-allocation shows a `WarningBanner` at the top.

What is built so far:
- `MonthSwitcher`, from 24 periods back up to today's period (the next arrow is disabled there; future months cannot be opened), with a "Back to this period" text button when away from today's period.
- Over-allocation banner: "Your budget is ₱X over your income. Lower an allocation to fix it.", with X from `overAllocatedBy`.
- A summary card: Unallocated as the headline (`display`), then Total income and Total allocated, then the `AppSwitchTile` "Add leftover to savings" (no helper text while it can be used), saved for the viewed period only. With no savings category it is off and disabled, with the helper "Add a savings category to use this." The card shows only when the period has a source entry (even at ₱0.00), a total income above zero, or a total allocated above zero (`PeriodSummary.hasTotals`). Otherwise every amount on it would be ₱0.00, so it is left out. A percent-only plan with no income has no card, and so no switch, until there is income.
- Income: one block per source (archived sources only if they have a row for the period, read-only). Each block has the daily rate or fixed amount ("Amount each payday" with two paydays) as an `AmountField` (it changes the viewed period only; later periods start from it), workdays as a `CountField` for per-day sources, and "Expected this period" as a `CalculatedField`. Valid edits save right away; invalid input shows an error and is not saved. One-off income transactions show as a "One-off income" `CalculatedField`.
- Categories: `CategoryTile`s in `sortOrder`. Tapping one opens its allocation in an `AppBottomSheet` titled with the category name:
  - `AppSegmentedControl` "Percent" / "Fixed amount", then a `PercentField` ("Percent of income") or `AmountField` ("Amount"). Switching mode converts nothing: the field starts empty, or from the saved value if it was saved in that mode.
  - `CalculatedField`s "This comes to" and "Unallocated after this change", updating as the user types.
  - A change that puts the plan over shows a danger `WarningBanner` "This puts your budget ₱X over your income." (X from `overAllocatedBy`) and disables Save. On a plan that is already over, a change that lowers the excess is allowed, with a warning banner "Your budget is still ₱X over your income."
  - Savings categories add the note `Any leftover money is added on top of this when "Add leftover to savings" is on.` It names the switch but not where it is, because the switch is on the Budget screen and can be hidden there.
  - Save (with loading state) writes to the viewed period only and closes the sheet. If it fails, a banner says "We couldn't save that. Please try again."
- Plan copy: opening a period with no plan copies the nearest period's plan, then a snackbar says "Plan copied from Nov 3 - Dec 2, 2026. Edit anything you like." It shows once, on whichever tab (Budget or Activity) opened the period first.
- Status wording: savings still in progress that has reached its target says "Target reached" (neutral style), never a negative "to go".
- Archived categories: a period still shows an archived category that has an allocation or transactions in it, with its numbers and an "Archived" label, so the lines always add up to the totals. Tapping it still opens its allocation. Archived categories with neither are not shown.
- Empty states are compact `EmptyState`s under their section headers, so both fit above the Add button on a normal phone. The buttons open their screen on top of Budget: Back returns to Budget on the same period, and the tab bar highlights Home meanwhile (section 9).
  - No source entry and no one-off income, current period: "No income for this period yet" / "Add an income source to start planning.", with "Add income" (opens Income sources).
  - The same in a past period: "No income in this period" / "Tap + and add income dated in this period.", with no button (PRD 6.2).
  - One-off income only: just its `CalculatedField`, no empty state.
  - No categories, any period: "No categories yet" / "Add one to start planning.", with "Add category" (opens Categories).
- The whole screen has loading and error states.

**Activity.** The same period header as Budget (`MonthSwitcher` and "Back to this period"). Both tabs share the viewed period, so switching tabs keeps it.
- Filter chips (`AppChoiceChip`, one row that scrolls sideways): All, Income, Transfers (only when the period has one), then one per active category in `sortOrder`, plus archived categories that have transactions in the period. Pick one at a time. The filter goes back to All when the period changes.
- A totals line: Spent (expenses, savings deposits left out), Saved (only when there are deposits), and Income, all through `MoneyText`, for what the filter shows. Transfers are in none of them, so with the Transfers chip on the line is left out.
- Transactions and transfers grouped by day: newest day first, under a small date header ("Nov 3, 2026", `label` style), newest first within a day. Each row is a `TransactionTile` or a `TransferTile`; tapping it opens its edit sheet.
- `TransferTile`: `arrowsLeftRight` in `textSecondary`, "GCash to BPI" (up to two lines), "Transfer · Nov 3, 2026", and the amount in `textPrimary` with no plus or minus.
- Nothing in the period: `EmptyState` "Nothing logged yet" / "Tap + to add an expense or income.", or in a past period "Nothing logged in this period" / "Tap + and pick a date in this period.". No button, because the Add button is on the screen. A filter with no matches: "Nothing here for this filter." with a "Show all" action. Loading and error states. The list ends with the Add button clearance.

**Add transaction sheet.** Opened by the Add button on Home, Budget, and Activity, by "Log your first expense" on Home, or by tapping a transaction (edit mode).
- It opens at its full height with its final title: no spinner first, and no jump.
- Order: a large `AmountField` ("Amount"), then `AppSegmentedControl` Expense / Income, then the category as `AppChoiceChip`s with each category's icon (expenses only), then the account as `AppChoiceChip`s with each account's icon, labelled "Paid from" for an expense and "Goes to" for income, then `DateField` "Date" (default today, no later than today, as early as the oldest period that can be opened), then "Note (optional)" (up to 200 characters, three lines).
- New income, with an income source: "Where is it from?" follows Expense / Income, with a chip per source and "Something else". None is selected at first, "Choose one, so your pay never counts twice." shows under them, and Save is disabled. A source turns the rest of the sheet into the pay sheet's fields and keeps what was typed.
- Turning a saved expense into income, with an income source, shows a warning banner: "Is this your pay? Delete it, then add it again with + and pick its source, so it isn't counted twice."
- Category choices: active categories in `sortOrder`. When editing, the transaction's own category stays offered even if it was archived since. With nothing to choose: `EmptyState` "No categories to spend from yet. Add one in Settings." Income still works.
- Account choices (rules in PRD 6.6): active accounts, oldest first, then "None". A new transaction starts on the last account used. When editing, the transaction's own account stays offered even if it was archived since. The field is hidden for a savings deposit, and when there is no account to choose.
- Title: "Add expense", "Add income", or "Add to savings" when a Savings category is picked. In edit mode: "Edit expense", "Edit income", "Edit savings deposit".
- Save is pinned at the bottom (`AppSheetBody` footer) and stays disabled until the transaction is valid. Field errors: "Enter an amount greater than 0.", "Choose a category.", "Pick today or an earlier day.", "Keep the note to 200 characters or fewer.". Saving closes the sheet with the snackbar "Added" or "Saved changes". If it fails, a banner says nothing was changed.
- Edit mode adds a text button Delete. It asks inside the sheet ("Delete this transaction? This can't be undone." with Keep it / Delete), then removes it (a soft delete), closes, and shows "Deleted".
- The form starts from the transaction once; data saved elsewhere never overwrites what the user is typing.

**Pay sheet** (`PaySheet`, `AppSheetBody`, Save pinned in the footer). Opened by a payday card, by tapping received pay on Activity or in "Recent" (edit mode), or inside the Add sheet by choosing a source. Rules in PRD 6.18.
- Title "Receive pay", "Edit pay", or "Add income". Under it "Salary · Payday Nov 15, 2026" (`bodySmall`; not in the Add sheet).
- A large `AmountField` "Amount", starting from the expected amount. With another amount: "Your budget still plans with ₱7,000.00."
- Only in the Add sheet, for a source with paydays: "Payday" as `AppChoiceChip`s with the date.
- `AccountPicker` "Goes to" with "None". While the source has no usable account, none is selected and "Choose an account, or None." shows.
- When it applies, "Does GCash's amount already include this pay?" with the chips "Yes" and "No", none selected ("Choose Yes or No."). "Yes" shows "Your Balance stays the same."
- `DateField` "Date received" (the payday, or today when that is still to come), then "Note (optional)".
- From a card, the text button "Skip this payday" asks inside the sheet: "Skip this payday? Home won't ask about it again. Your budget stays the same." (Keep it / Skip).
- Edit mode has Delete, which asks "Delete this pay? ₱7,000.00 leaves GCash. Home asks about this payday again." The last sentence is "This can't be undone." when no card comes back.
- Snackbars "Pay received", "Saved changes", "Skipped", and "Deleted". A failed save shows a banner and changes nothing.

**Settings** (`/settings`, inside the tab shell so the tab bar stays, with Home highlighted; back button in the app bar, no Add button). Opened by the profile circle on Home. First a card without a header, then five groups, each a `SectionHeader` over an `AppCard`. Appearance holds one control, the others `AppListTile`s:
- Profile: the `user` icon, "Profile", and the saved name under it, or "Add your name". It opens the Profile screen and hides any snackbar.
- Budget: "Income sources" and then "Categories", each with its active count ("1 active", "4 active"), opening its own screen. Until a count has loaded, its line stays empty but keeps its height (`reserveSubtitle`), so nothing moves and no made-up zero shows. Coming back to Settings shows the last counts right away.
- Preferences: "Currency" ("PHP · ₱", or just "AED" when the symbol is the code) and "Month starts on" ("Day 3"), each opening a sheet.
- Appearance: an `AppSegmentedControl` "System", "Light", "Dark", with no description. A tap saves it and the whole app changes at once, with no snackbar. If saving fails, nothing changes and a snackbar says "We couldn't save that. Please try again." The card's padding is `sm`, so the labels stay readable on a 320 dp phone at 200% text.
- Data: "Back up data" (`uploadSimple`), "Restore from backup" (`downloadSimple`), and "Export transactions (CSV)" (`fileCsv`), each with `caretRight`. While one is working, that row shows a small spinner (announced "Working") instead of the caret, and all three ignore taps. Under the card, a `bodySmall` `textSecondary` line: "This file is not encrypted. Keep it somewhere private, like your own cloud storage." The words "JSON" and file formats are never shown (only "CSV", in the row name).
  - Back up and CSV open the share sheet, then show the snackbar "Backup file ready" or "Transactions file ready". Closing the share sheet without choosing an app shows nothing. No transactions: snackbar "No transactions to export yet.".
  - Restore opens the system file picker. Cancelling does nothing. A file that cannot be restored shows a danger `WarningBanner` under the note, for example "This isn't a Trakki backup file. Nothing was changed.", "This backup was made by a newer version of Trakki. Update the app, then try again.", "This file is too big to be a Trakki backup. Nothing was changed.", or "This backup file is damaged or incomplete. Nothing was changed.". A good file opens the restore sheet.
  - Failures: "We couldn't make the backup file. Please try again." and "We couldn't make the transactions file. Please try again." in the same banner.
- About: one row with only the version and build number, "1.0.0 (1)" (`AppInfo.versionLabel`). No label, icon, or caret, and it cannot be tapped.
- Loading and error states.

**Restore sheet** (`features/backup/presentation/widgets/restore_preview_sheet.dart`, `AppSheetBody`, buttons pinned in the footer). Opened from Settings only.
- Title "Restore backup", then "Made on Nov 20, 2026" (`DateFormatter.day`, local day), then `CalculatedField.text`s "Transactions", "Categories", "Income sources", and "Accounts" with the counts in the file.
- A danger `WarningBanner`: "Restoring replaces everything on this phone. This cannot be undone. Back up first if you want to keep what is here."
- The "not encrypted" line, and a tonal "Back up current data first" button above the primary "Replace all data". Backing up first keeps the sheet open and confirms inside it with a `checkCircle` (`success`) and "Backup file ready", not a snackbar, which would be hidden behind the sheet. Opening the sheet hides any snackbar for the same reason.
- "Replace all data" shows its loading state, and both buttons are disabled while anything is working. On success the sheet closes, the snackbar says "Backup restored", and Budget, Activity, and Home go back to today's period. On failure a danger banner in the sheet says "We couldn't restore that backup, so nothing was changed. Please try again."

**Income sources** (`/settings/income`, inside the tab shell so the tab bar stays; back button in the app bar, no Add button).
- A tonal "Add income source" button on top, then the active sources, oldest first. Each is an `AppCard` with an `AppListTile`: the income icon (`coins` in `accent`, as on income transactions), the name, "Per day · Since Nov 3, 2026" (pay model and the first day of the period it started in), and on the right its income this period through `MoneyText` (only when it has an entry this period; never more than half the row). Tapping one opens the edit sheet.
- Archived sources sit in a collapsed "Archived" section ("2 archived"), shown only when there are any, each with a "Restore" text button ("<name> restored").
- Empty state: "No income sources yet. Add one to start budgeting." Loading and error states. The list ends with `sectionGap` plus `AppScaffold.contentBottomPadding` (0 here).

**Income source sheet** (`AppSheetBody`, Save pinned in the footer).
- Adding ("Add income source"): "Name" (up to 30 characters), an `AppSegmentedControl` "Fixed amount" / "Per day", the payday fields, an `AmountField` "Amount each month", "Amount each payday" (two paydays), or "Daily rate", then, for a fixed source with two paydays, the `CalculatedField` "Comes to each month", then `AccountPicker` "Goes to" (left out with no accounts), then "Started in": a `MonthSwitcher` from 24 periods back up to today's period (default today's; the next arrow is disabled there) with the helper "Pick an earlier month to include past income."
- Payday fields (`PaydayFields`): "Payday" with an `AppSegmentedControl` "No set date" / "Once a month" / "Twice a month". No set date has the helper "Home won't ask about it. Log the pay with + when it arrives." The others have `CountField`s from 1 to 31: "Day of the month" (15), or "First day" (15) and "Second day" (30). After 28: "In a shorter month, this means its last day." Two days that could meet in February: "Pick two different days. The first must be 27 or earlier."
- Editing ("Edit income source"): "Name", a `CalculatedField.text` "Pay model" with the helper "To change the amount for a month, open that month on the Budget tab.", the payday fields, and "Goes to". There is no amount field, because every period keeps its own amount. The one exception: a fixed source changed between one and two paydays shows it, starting from the same monthly total, with "Counts from this month on. Past months keep their amount."
- Save stays disabled until every field is valid. Errors: "Enter a name.", "Keep the name to 30 characters or fewer.", "Enter an amount greater than 0.". Snackbars "Income source added" or "Saved changes"; a failed save shows a banner and changes nothing.
- Edit mode adds a text button Archive. It asks inside the sheet ("Archive this income source? This and past months keep their income. It will not be added to new months." with Keep it / Archive), then closes with "Archived". With a payday still to confirm it adds "You have not confirmed the pay for Nov 15, 2026, and Home will stop asking about it."

**Categories** (`/settings/categories`, inside the tab shell so the tab bar stays; back button in the app bar, no Add button).
- A tonal "Add category" button on top, then the active categories in `sortOrder`. Each row is an `AppCard` with `CategoryIcon`, name, kind ("Spending" or "Savings"), and a drag handle (`dotsSixVertical`, 48 dp, announced "Reorder <name>"). Tapping a row opens the category sheet.
- Dropping a row shows the new order right away and saves it. If saving fails, the list goes back to the saved order and a snackbar says "Couldn't save the new order."
- Archived categories sit in a collapsed "Archived" section at the bottom ("2 archived"), shown only when there are any. Each has a "Restore" text button; a restored category goes to the end of the list ("<name> restored").
- Empty state: "No categories yet. Add one to start planning." Loading and error states.

**Category sheet** (`AppSheetBody`, Save pinned in the footer).
- Title "Add category" or "Edit category".
- Kind: when adding, an `AppSegmentedControl` Spending / Savings. When editing, a `CalculatedField.text` "Kind": the kind cannot change, because it decides how the category's history is counted.
- "Name" (up to 30 characters), then "Icon" (`IconPicker`) and "Color" (`ColorPicker`). New categories start with `wallet` and `pink`.
- Save stays disabled until the category is valid. Errors: "Enter a name.", "Keep the name to 30 characters or fewer.". Snackbars "Category added" or "Saved changes"; a failed save shows a banner.
- Edit mode adds a text button Archive. It asks inside the sheet ("Archive this category? Its history stays and you can restore it later." with Keep it / Archive), then closes with "Archived". There is no permanent delete.

**Currency sheet.** The same `CurrencyTile`s as onboarding (the saved one selected), under the note "Changing the currency only changes the symbol. Amounts are not converted." Tapping one saves it and closes with "Currency set to USD". If saving fails, a banner is pinned at the bottom, because the list is longer than the screen.

**Month starts on sheet.** A `CountField` "Day of the month" (1 to 28) with the helper "The day each budget month begins, like a payday." When the day differs from the saved one, a warning `WarningBanner`: "Your months will start on day X. Existing budgets stay, but transactions near the month edges may move to a different month. Workdays you entered for this month stay with the old month, so this month starts empty." Save (disabled until the day changes, and while the field shows an error; the warning is hidden then too) saves it and closes with "Months now start on day X". Budget and Activity go back to today's period.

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
- Use category colors from section 2.5. Use `accent` for single-series charts.
- No chart borders, no heavy grid lines. Light horizontal guides only, in `surface2`.
- Axis labels use `label`. Large amounts are abbreviated on axes (for example `₱15k`), and exact values show in tooltips.
- Every chart needs a legend (if more than one series) and an empty state.
- Tooltips use Level 2 color with `textPrimary`.

As built (`lib/shared/widgets/charts/`):
- The theme helper is `ChartStyle` in `chart_style.dart`; `AppBarChart`, `AppLineChart`, and the "This week" card on Insights use only it. That card has no value axis or guides (section 10). Sizes are tokens in `AppChartSize` (`app_spacing.dart`): plot height 200, and line widths in `AppStroke`.
- The value axis (`ChartScale`) has four guide lines at round amounts (1, 2, 2.5, or 5 times a power of ten), chosen with integer math from the largest value. All-zero data still gets a small scale, so nothing divides by zero. Axis labels come from `MoneyFormatter.compact` ("₱900", "₱1.5k", "₱15k", "₱1.2M"), and their space (`axisReserved`, 44) grows to fit the widest one ("AED 2.5k", large text); tooltips use `MoneyFormatter.format` on the original amount.
- Period labels are the month the period starts in ("Nov"), with a two-digit year when the range crosses a year ("Nov 26"), from `DateFormatter.shortMonth`.
- No chart animation (section 13 allows motion only on progress bars, numbers, and sheets), so reduce motion needs nothing extra.
- More than 8 groups: each group gets at least `minGroupWidth` (48), and the chart scrolls sideways inside its own box; the page never scrolls sideways.
- Every chart is wrapped in `Semantics` with a short text summary for screen readers (for example "Planned income per period: Nov ₱14,000.00, Dec ₱15,200.00"); the drawing itself is excluded from semantics.

## 13. Motion

- Duration 200 ms, `Curves.easeOutCubic`. Tokens: `AppMotion` in `app_motion.dart`.
- Animate progress bars, number changes, and sheet transitions. Nothing else, with five exceptions: the start day on setup step 3 (the selected circle and the two calendar pages fade to the new day, with the same duration and curve), the fade from "Get started" into setup (section 10), and the splash, the intro tour, and "You're all set!", all below.
- Switching between light and dark, by the phone or in Settings, is not animated: the whole app changes at once. Only the icons inside Flutter's own buttons take 200 ms to change color.
- Respect the system "reduce motion" setting: `AppMotion.durationFor(context)` gives zero when it is on.
- **The splash plays once per cold start** (section 10): the logo pops in, 1 s with its fade, the same before and after onboarding. It never loops or replays, and a tap skips it. All its times and curves are in `AppSplashMotion` (`app_motion.dart`). With reduce motion it is a still picture for 0.6 s.
- **"You're all set!" loops the mascot's jump and plays confetti once** (section 10), built in Flutter code. One clock runs both, only in the foreground; coming back continues it. With reduce motion nothing runs.
- **The onboarding intro tour plays each page's illustration once** (section 10). "You're all set!" is the only screen where an illustration loops. The tour waits until the splash no longer hides it. Each illustration is built in Flutter code (no animation files or packages) and played by `TourPlayback`: one clock (a `Ticker`) per page, which hands out a `TourClock`. Its step plays the cards once over `AppTourMotion.play` (3.5 s) and then stays at the finished frame. Its elapsed time moves the mascot. At the page's end the clock stops and holds the finished frame, and a rebuild never starts it again. It runs only on the current page and while the app is in the foreground; it stops and rewinds when the page changes, the app goes to the background, or the widget is disposed. With reduce motion on, nothing runs and each page shows its finished frame. Progress becomes a whole step from 0 to 100 (`TourSteps`) before any amount is worked out, so money never passes through a `double` and the finished frame is exact. Charts stay unanimated.

## 14. Voice and copy

- Short and friendly. Talk to the user as "you".
- No jargon ("allocation" is fine inside budget screens, but explain it once during onboarding).
- Empty states say what to do next. Example: "Nothing logged yet" / "Tap + to add an expense or income." The title says what is missing and the line says what to do, never the same thing twice. Do not say "your first one" on a screen that shows one period: it is wrong in every later month. There are two exceptions. Notifications: empty is good news there and nothing has to be done, so it is one short line. Home's Balance card: with no account it says only "Add your accounts", in place of the amount.
- Piggy puns are allowed in empty states and onboarding only, not in errors or warnings.

## 15. Accessibility checklist

- Text contrast is at least 4.5:1 and large text at least 3:1, in light and in dark.
- Touch targets are at least 48 × 48 dp. The one exception is the width of a day on setup step 3 on screens narrower than 376 dp (section 10).
- Status uses icon plus text, not color alone. The one exception is the selected `AppChoiceChip`, which is solid pink with no check mark. Screen readers still announce it as selected.
- Every icon-only button has a semantic label.
- The UI holds up at 200% font scale.
- Form errors are announced, and linked to their field.