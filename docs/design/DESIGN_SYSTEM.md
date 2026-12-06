# FocusTrace Design System

Source of truth: the code on `develop` at eb736f6 (dev 73: awareness overlay and
usage card comparison merged), extracted 2026-12-06. Main files:
`lib/src/presentation/app_theme.dart`, `widgets/summary_tile.dart`,
`widgets/app_category_widgets.dart`, `widgets/trend_color.dart`,
`widgets/usage_bubble.dart`, `screens/onboarding_screen.dart`,
`screens/home_shell.dart`, and the native overlay in
`android/.../BlockerService.kt`. When this document and the code disagree, the
code wins: fix the document.

---

## 0. Paste-ready brief (for mockup tools)

> FocusTrace is a calm, local-first Android screen-time app (Flutter, Material 3,
> Roboto). Tone: quiet, honest, non-judgemental, never alarmist. Layout: one
> column, 16dp page margins, rounded flat cards (no shadows), 12dp gaps between
> blocks. Numbers are bold (700–800) with tabular figures; secondary text is the
> muted colour. Bottom nav is three icons only (Home, Restrictions lock, Settings
> gear) on a translucent strip; the selected icon sits in a soft accent pill.
> There are four themes, each a full palette:
> - **Midnight** (default, dark): page #070A10, sheets #0D111A, accent sky blue #5BC0EB, text white.
> - **Peach Rose** (dark): page #211A1D, sheet #292025, cards #362A31, text #F5E8E7, muted #C4ADB5, accent peach #E7B49C, secondary rose #DCA3B2.
> - **Paper** (light): page #F5F7FA, white cards with #DDE4EC hairlines, text #182330, muted #526070, accent teal #096B89.
> - **Sage** (light): cream page #F4EFE6, sage sheets #EAE9DC, cards #FBF8F1, text #1E2A22, muted #5A6A5E, accent forest #1F5E3F, secondary sage #7FA67C.
> Trend colours: increase = red (error), decrease = green (#80D89D dark / #19703A light), flat or unknown = muted. Trend arrows are small filled triangles ▲▼, never emoji.
> Category pills: tinted stadium (colour at 14% alpha) with icon + label in the category colour: entertainment yellow, productivity purple, web blue, communication green, system grey, activity orange.
> Usage limit warnings: amber when about 5 minutes are left, red when about 1 minute is left or the limit is passed.
> Logo "Quiet Path": a stepped rounded path rising to a dot, sky blue #5BC0EB path, #A8DDF5 dot, on a #0E1520 rounded tile.

---

## 1. Principles

1. **Calm over alarm.** Colour is reserved for meaning (trend, category, warning). Surfaces stay neutral.
2. **Every screen in every theme.** A UI change applies to all four themes. A new colour role gets a value in every palette in the same change (see AGENTS.md, "UI changes across themes").
3. **Read from the theme, never hard-code.** Use `Theme.of(context).colorScheme` and `AppPalette.of(context)`. Hex literals in widgets are only allowed for the fixed semantic colours listed in section 4.
4. **Flat, not floating.** Cards have `elevation: 0`. Dark themes separate surfaces by tone steps; light themes add a 1dp hairline (`outlineVariant`). Shadows only on bubbles, tooltips and the native awareness card.
5. **Honest numbers.** No baseline means a neutral "—" with a caption ("No data" / "No usage"), never a fake percentage. Big changes are capped for display (">N%") but the screen reader hears the exact value.
6. **Accessible by default.** Text scales to 200%, layouts work at 320dp wide, tap targets are ≥48dp, state is never shown by colour alone.

---

## 2. Themes and colour tokens

Themes: `AppThemeChoice { midnight, paper, peachRose, sage }`. Midnight is the
default and fallback. Light themes are Paper and Sage (native code keeps the
same list in `BlockerService.LIGHT_THEMES`). Peach Rose stays dark.

Midnight uses `ColorScheme.fromSeed(#5BC0EB, dark)` with `surface #070A10`; its
card and container tones come from the seed. The other three use `_flatTheme`,
which maps explicit values onto the scheme.

### 2.1 Core roles

| Role (code) | What it is used for | Midnight | Peach Rose | Paper | Sage |
|---|---|---|---|---|---|
| `colorScheme.surface` / scaffold | Page background | #070A10 | #211A1D | #F5F7FA | #F4EFE6 |
| `AppPalette.sheet` | Section panels, bottom sheets, tooltips, onboarding sections | #0D111A | #292025 | #FFFFFF | #EAE9DC |
| `surfaceContainerLow` (Card) | App rows, usage cards, settings cards | seed | #362A31 | #FFFFFF | #FBF8F1 |
| `surfaceContainer` / `High` | Raised fills, heat-map base | seed | #403037 | #EDF1F5 | #DCE8D5 |
| `surfaceContainerHighest` | Tracks (progress, sliders) | seed | #5E4B56 | #CBD4DE | #C9D3BE |
| `onSurface` / `AppPalette.ink` | Main text and icons | #FFFFFF | #F5E8E7 | #182330 | #1E2A22 |
| `onSurfaceVariant` / `outline` | Muted text, captions, flat trend | seed | #C4ADB5 | #526070 | #5A6A5E |
| `primary` | Accent: actions, selected states, section headers | #5BC0EB | #E7B49C | #096B89 | #1F5E3F |
| `secondary` | Bars, secondary icons | seed | #DCA3B2 | #096B89 | #7FA67C |
| `outlineVariant` | Hairline borders | seed | #493B45 | #DDE4EC | #D6DDCB |
| `AppPalette.navStrip` | Bottom nav strip | #070A10 @70% | page @90% | page @90% | page @90% |
| `AppPalette.selectedChip` | Selected "All" filter chip | white | accent | accent | accent |

Rule: `sheet` and the Card colour must differ (tone or hairline), or rows vanish into their section.

### 2.2 Component roles in `AppPalette`

| Role | Use | Midnight | Peach Rose | Paper | Sage |
|---|---|---|---|---|---|
| `segmentTrack` | Segmented selector track | #161D29 | #3A2D34 | #EDF1F5 | #E4E7D8 |
| `segmentThumb` | Active segment pill | #5BC0EB | #E7B49C | #096B89 | #1F5E3F |
| `onSegmentThumb` | Label on active pill | #04131C | #2A1C1F | #FFFFFF | #FFFFFF |
| `timelineTrack` | Timeline, time with no use | #1B2330 | #443640 | #E4EAF0 | #E2E5D7 |
| `timelineFuture` | Timeline, not yet reached (hatched) | #121822 | #30252B | #F3F6F9 | #F1EEE5 |
| `insightTints[0]` | Insight card "time" wash | #152536 | #4A3036 | #E4F0F5 | #F2DFD3 |
| `insightTints[1]` | Insight card "entertainment" wash | #2A2617 | #3A3A2E | #FBF1DC | #DCE8D5 |
| `bubbleShadow` | Multiplier on bubble glow | 1.0 | 0.7 | 0.45 | 0.45 |

### 2.3 Bubble gradients (top-left light → bottom-right deep)

Midnight keeps per-brand gradients (YouTube red #FF5A6E→#B5122A, TikTok #58E7FF→#171B2F,
Instagram #FFC26A→#B832B2, WhatsApp #52D273→#128C7E, Spotify #69D86A→#169B45,
Discord #8EA1FF→#5865F2, Chrome #5DD68D→#1B74E4, Mail #FFD166→#E64B3C,
Settings #9DA8BA→#4D5868, code/editor #58B7FF→#1759C8, other #7BDFF2→#6A5AE0).
Other themes replace them with five palette gradients, picked stably by app name:

- **Paper:** teal #B5DCE8→#4F97B0, dusty blue #C4D3EC→#7A93C2, sea green #BFE0D6→#66A894, lavender #D5CFEC→#8D84BD, sand #EEDCC6→#C09C78
- **Peach Rose:** rose #E9B4C7→#AD6685, sage #C3DBC2→#729985, lavender #D3C5ED→#9380B4, peach #FFD1B9→#C98D76, dusty blue #B8D4E9→#7399BA
- **Sage:** sage #C3D8BE→#7FA67C, forest #A8C9AE→#4F8A5F, olive #DCD9AE→#A3A06A, moss #B9D6CF→#6E9C91, clay #EBCFB5→#C39A78

A new theme must supply its own five gradients unless it is meant to look like Midnight.

---

## 3. Category colours

One identity per category in every theme. Dark themes (Midnight, Peach Rose) share
the bright shades; light themes have darker shades so text on the tinted pill passes contrast.

| Category | Icon | Dark shade | Paper | Sage |
|---|---|---|---|---|
| Entertainment | `movie_outlined` | #FFD166 | #7D6420 | #6E6420 |
| Productivity | `work_outline` | #C4A7FF | #65589A | #6A4F9E |
| Web | `public` | #5BC0EB | #096B89 | #2F5F94 |
| Communication | `chat_bubble_outline` | #75D99C | #2F7A45 | #2E7A3E |
| System | `settings_outlined` | #B8C2D1 | #526070 | #56665A |
| Activity | `directions_run` | #FFA383 | #9A5038 | #94573A |

Read with `category.colorIn(context)`, never `category.color` directly. "Other" in
category charts is #8A94A6. Productivity counts as "good" use: its trends invert (more = green).

---

## 4. Fixed semantic colours

These are the only colours that are not theme roles.

| Meaning | Dark themes | Light themes | Where |
|---|---|---|---|
| Increase / bad / hard | `colorScheme.error` | `colorScheme.error` | `trendColor` |
| Decrease / good / easy | #80D89D | #19703A | `trendColor` |
| Flat / unknown | `onSurfaceVariant` | `onSurfaceVariant` | `trendColor` |
| Moderate difficulty | #FFD166 | #8A5A00 | `difficultyColor` |
| Onboarding amber sample | #FFC870 | #8A5A00 | Control page |
| Onboarding red sample | #FF8A80 | #B3261E | Control page |
| Granted permission check | #2ECC71 | #2ECC71 | Onboarding |
| Calendar range | #FF5A5F | #FF5A5F | Usage calendar |
| Heat scale | `surfaceContainerHigh` → vivid trend hue in 5 buckets (<30m, 30m–1h, 1–2h, 2–3h, >3h); red for most apps, green for productivity | | `usageHeatColor` |

### 4.1 Preferred-usage nudges (native, Android)

- Edge glow: 32dp gradient on all four screen edges, colour → transparent.
- **Amber** #FFB74D when about 5 minutes are left. **Red** #E53935 when about 1 minute is left or the limit is passed; red repeats on every return to an over-limit app and every 10 minutes.
- Red also vibrates as a rising double buzz: two bursts of five 90ms steps with amplitude 50→255, 200ms apart (fallback 450ms, 200ms gap, 450ms). It should feel like a warning, not a message notification.
- Label pill (no awareness card): #0D111A at 86% alpha, 24dp radius, white 14sp text, 48dp from the top.

### 4.2 Awareness card (app-open overlay)

Centred card shown when opening an app near or over its preferred limit. Follows the FocusTrace theme (light or dark), not the app underneath.

| State | Surface | Accent (icon, border at 63%) | Text | Secondary text |
|---|---|---|---|---|
| Amber, light | #FFF5E1 | #A86400 | #3B2810 | #664A28 |
| Amber, dark | #2A2417 | #FFC94D | #FFF5E8 | #E6D6BE |
| Red, light | #FFECE8 | #D0433A | #4A1A20 | #76363C |
| Red, dark | #2C1D20 | #FF7366 | #FFF0EE | #EDCDC9 |

Layout: width min(76% of screen, 360dp); padding 22dp; radius 24dp; elevation 6dp;
1dp border. Icon 44dp (clock for amber, lock for red), 12dp below it. Primary line
23sp medium ("5m left", "Limit reached", "12m over"), then 14sp regular "Used X of Y min".
Red adds a "Leave now" outlined stadium button, 48dp tall, min 160dp wide, 18dp gap.
Timing: fade in 200ms, hold 2s (amber) or 5s (red), fade out 300ms. 30s cooldown per app.

---

## 5. Typography

- Font: Roboto via Material 3 defaults. No custom font family.
- Use `theme.textTheme` styles and adjust only weight, colour or (rarely) size.
- Weights: **700** for titles, values and pill labels; **800** for page headlines, sheet titles and hero numbers; 600 for trend values; 400–500 only for body and captions.
- All durations, percentages and counts use `FontFeature.tabularFigures()`.

| Use | Style |
|---|---|
| Onboarding page headline | `headlineLarge` w800, height 1.15 |
| Onboarding body under headline | `bodyLarge`, muted |
| Screen title (AppBar) | default AppBar title |
| Dashboard day title | `titleMedium` w700 |
| Card or section title | `titleMedium` w700 (sheet header w800) |
| App name in a row | `titleMedium`, 1 line, ellipsis |
| Row duration (hero number) | `titleLarge` 19sp w700 tabular |
| Settings section header | `labelLarge` w700, `primary`, letterSpacing 0.3 |
| Secondary line (share, launches) | `bodySmall`, muted |
| Category pill | `labelSmall` (compact) or `labelLarge`, w700, category colour |
| Comparison label | `labelSmall` 11.5sp, muted |
| Comparison value | `titleSmall` 15sp w600 tabular, trend colour |
| Comparison caption ("No data") | `labelSmall` 10.5sp w400, height 1.15, muted |
| Primary CTA | 17sp w700 |

---

## 6. Spacing, sizing and shape

**Spacing scale (dp):** 2, 4, 6, 8, 10, 12, 16, 20, 24. The workhorses: 12 between
blocks, 8 inside groups, 16 card padding and page margins, 24 onboarding margins.

| Thing | Value |
|---|---|
| Page padding (lists) | 16 sides, 16 top, 40 bottom (clears the nav strip) |
| Card inner padding | 16 |
| Gap between app rows | 10 (Card bottom margin) |
| Icon to text in rows | 12 |
| Bottom-sheet header | 16, 18, 16, 8 |
| App icon in a row | 36 |
| Nav icon | 22, icons 56 apart |
| Min tap target | 48 (pills keep a small visual size inside a 48dp hit area) |
| Primary CTA height | 54 (onboarding), 48 elsewhere |

**Radii (dp):**

| Radius | Use |
|---|---|
| 2–4 | Bars, tiny marks |
| 8 | Progress bars, tooltips, small tap highlights |
| 10 | Comparison panel, inner panels |
| 12 | Default Card (settings, rows), pick-app rows |
| 14–16 | Theme option tiles, medium containers |
| 18 | Segmented selector track, permission tiles |
| 20 | Usage cards on details and Reports (`UsageCardTheme`), onboarding sections |
| 24 | Native awareness card and nudge label |
| 28 | Search field, large sheets |
| Stadium | Pills, chips, CTA buttons, Leave now |

---

## 7. Components

### 7.1 Surfaces
- **Page:** `surface`. AppBar matches the page (no scrolled-under tint).
- **Section panel** (`_Section`): `sheet` fill, radius 20, 1dp `outlineVariant` border, padding 16. Title row: `primary` icon + 10dp + `titleMedium` w700.
- **Card / app row:** `Card(elevation: 0)` on `surfaceContainerLow`, radius 12 (20 inside `UsageCardTheme`). Light themes add the hairline.
- **Bottom sheets and dialogs:** background `AppPalette.sheet`. Sheet header `titleMedium` w800. Action rows are `ListTile` with an outlined leading icon, title and one-line subtitle.
- **Tooltip** (bubbles): `sheet` at 94%, radius 8, 1dp `ink` at 12% border, shadow black 35% blur 18 offset (0,10), padding 12.

### 7.2 App usage row (`SummaryTile`)
Top row: 36dp app icon (red lock badge when blocked) | name (`titleMedium`) over a
Wrap of compact category pill and "N opens" | right-aligned duration (19sp w700) over
"X% of total". Then 12dp, a 5dp `LinearProgressIndicator` (radius 8, `primary` on
`onSurface` 8%). Then 12dp and the comparison panel when trend data exists.
Tap opens details; long-press (today only) opens the actions sheet.

### 7.3 Usage comparison panel (`UsageComparisonPanel`)
- One neutral surface inside the card: `onSurface` at 4.5% (light) or 6% (dark), radius 10. It must read as part of the card, not a nested card.
- Three equal columns: "Yesterday" (or "Previous day" for past dates), "Last 7 days", "Last 30 days". Separated by 1dp vertical dividers, inset 6dp top and bottom, colour `onSurfaceVariant` at 28%.
- Column: label (11.5sp, muted, centred, 1 line) → 3dp → value slot of fixed height (30sp scaled) so all states have equal height.
- Value: filled triangle ▲/▼ (10sp scaled, 5dp gap) + "23%". Only the triangle and the number carry trend colour. "0%" for no change, muted, no triangle. ">N%" above the display cap.
- No baseline: neutral "—" with a caption under it, "No data" (unavailable) or "No usage" (new usage). Never a percentage.
- Large text: when a column is narrower than 84sp scaled, the panel stacks into rows (label left, value right, 1dp horizontal dividers, 12dp side padding) instead of breaking words.
- Semantics: each cell is one label with the exact change, e.g. "Last 7 days, up 143 percent".

### 7.4 Category pill (`CategoryPill`)
Stadium, fill = category colour at 14%. Icon + label in the category colour, w700.
Compact: padding 8×3, icon 12, gap 4. Normal: padding 12×7, icon 16, gap 6.
Editable pills add a 14dp edit icon and a 48dp hit area. The generic `_Pill` uses 16% fill, padding 10×5, icon 15.

### 7.5 Usage bubbles
Circles sized by usage with a diagonal gradient (section 2.3), a 1dp-ish ring of
`ink` at 22% (90% when selected), and a coloured glow (alpha 0.3, or 0.5 selected,
× `bubbleShadow`; blur 14 / 24). Selected scales to 1.08 over 180ms easeOutCubic.
Near limit: gradient tinted towards `error` with a slow pulse, error ring and glow.
Badges (lock, status) are white 72% circles at the top-right / bottom-right.

### 7.6 Segmented selector
Track `segmentTrack`, radius 18, padding 4. Sliding thumb `segmentThumb` animates
240ms easeOutCubic; label on it uses `onSegmentThumb`.

### 7.7 Bottom navigation
Three `IconButton`s (home, lock_outline, settings), 22dp, 56dp apart, centred on a
`navStrip` band. Selected: `primary` icon on a `primary` 14% pill. Unselected: `ink`.
No labels on screen (tooltips carry them). Content must not scroll under the strip.

### 7.8 Buttons
- Primary: `FilledButton`, stadium, `primary` fill. Onboarding CTA is full-width, 54dp, 17sp w700.
- Secondary: `TextButton` (Skip, Cancel). Destructive actions use `error` and confirm in a sheet or dialog.
- Settings rows with a chevron open a screen or picker; action rows have no chevron.

### 7.9 Settings
Sections ordered by frequency: General → tracking → account → data → support. Each
section = header (labelLarge w700 primary) then one `Card` of `ListTile`s with
leading outlined icons. Theme picker uses a 32dp swatch: theme page colour circle with
a 14dp accent dot and an `outline` border.

### 7.10 Onboarding
Six pages in a `PageView`: Welcome (logo + theme picker), Time, Control (amber/red
samples), Permissions, Pick apps, Goal. Top-right Skip (`TextButton`, 48dp row). Page
header: headlineLarge w800 + muted bodyLarge. Content in `_Section` panels. Bottom:
dots (active 10dp `primary`, inactive 7dp `onSurface` 22%, 200ms) and the full-width
CTA. Pages scroll when needed but never show a scrollbar. Permission tiles: radius 18,
`sheet` fill, green check circle when granted, chevron when not.

### 7.11 Empty and error states
Centred, 48dp vertical padding, muted text, an optional retry `TextButton.icon`
(refresh). No illustrations beyond the onboarding phone drawing.

---

## 8. Icons and logo

- Material icons, outlined variants for navigation, list rows and actions (`lock_outline`, `visibility_off_outlined`, `block_outlined`). Onboarding uses `_rounded` variants.
- Default sizes: 22 nav, 24 list, 16 inline with text, 12–15 inside pills and badges.
- **Logo, Quiet Path** (`docs/brand/quiet-path/`): stepped rounded path rising to a dot. Dark tile #0E1520, path #5BC0EB, dot #A8DDF5 (light variant tile #EEF4F9). Adaptive launcher icon background #0E1520, splash #070A10 in both modes. Use the SVGs; do not redraw.

---

## 9. Motion and haptics

- Durations: 180ms (selection, bubbles), 200ms (dots, fades in), 240ms (segmented thumb), 300ms (fade out). Curve `easeOutCubic` for movement, `easeInOut` for pulses.
- Haptics (Settings > Interactions > Vibration, on by default): `tick` = selection click for selecting or toggling, `confirm` = light impact when something is saved, `refuse` = heavy impact when a change is refused (locked or cooling-down restriction). Red nudge pattern in 4.1.
- Sounds are opt-in and off by default (not built yet).

---

## 10. Layout and accessibility rules

- Support 320dp-wide screens and text scale 2.0. Tests use 320×640, 360×640 and 430-wide phones.
- Prefer `Wrap`, `Flexible` and `maxLines` + ellipsis over fixed widths. When a row of equal columns gets too narrow at large text, stack it into rows (see 7.3) rather than breaking words.
- Scale custom-painted sizes with `MediaQuery.textScalerOf(context).scale(...)`.
- Tap targets ≥48dp. Selected state = colour plus shape (pill, fill, check), never colour alone.
- Group compound values into one `Semantics` label with the exact number; mark section headers with `Semantics(header: true)`.
- All strings come from l10n (`context.l10n`) in en, de, es, fr, ja, pt, uk. Leave room for German, which runs about 30% longer.

---

## 11. Rules for small changes (agents)

1. Find the theme registry (`app_theme.dart`) and check the four themes before editing.
2. Reuse the existing widget for the job (`SummaryTile`, `UsageComparisonPanel`, `CategoryPill`, `_Section`, `UsageCardTheme`, `trendColor`, `difficultyColor`). Do not fork a near copy.
3. Colours: use a scheme role or an `AppPalette` role. A new role needs a value in all four palettes in the same change; preserve the intentional differences (Midnight brand bubbles, Peach Rose dark, light-theme hairlines).
4. Spacing and radii from section 6 only. Pick the nearest existing value rather than inventing 13 or 15.
5. Text: a `textTheme` style plus weight/colour. Tabular figures for numbers.
6. Check 320dp width and 2.0 text scale; add or update a widget test driven by the real theme registry when the change is visual.
7. New user-facing text goes into every ARB file. Update `docs/feature-parity.md` when a feature changes, and this file when a design rule changes.
