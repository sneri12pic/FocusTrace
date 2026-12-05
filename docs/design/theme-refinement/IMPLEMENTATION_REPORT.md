# Theme refinement - implementation report

Branch `feature/color-themes` (worktree `activityTracker-themes`), uncommitted. Dev build versionCode 42.

## Root causes confirmed in code

| Symptom in the screenshots | Actual cause |
|---|---|
| Light and Peach Rose app rows have no visible cards | `SummaryTile` is a `Card`, which paints `surfaceContainerLow`. The section card paints `AppPalette.sheet`. In both themes the two were set to the same colour, so the rows vanished into the section. Midnight works because its row colour (from the seed) differs from its sheet. |
| Pale category labels on Light | `UsageCategory.color` was a single set of pastel colours tuned for dark backgrounds and used in every theme. |
| "All" filter is grey/black on Light | The chip's fallback accent was the theme's ink colour (near-black on Paper), not an accent. |
| Grey band behind the Restrictions header | Material 3 scrolled-under elevation tints the AppBar with `surfaceContainer`. |
| Faint empty progress tracks | Track uses `surfaceContainerHighest`, which was only one step above the card colour. |
| Peach Rose bubbles almost all pink | It used two pink/peach pairs chosen by an even/odd character sum, so most apps landed on pink. |
| Light bubble glow heavy | The coloured shadow had the same opacity as on dark backgrounds. |
| Restriction names truncated ("10000 ...") | The name shared one row with the difficulty tag and the status column. |

## Changes

P0
- `AppPalette` row/section separation: Paper uses a near-white page (`#F5F7FA`), white sections and white rows with a hairline border (`CardTheme`); Peach Rose gets two new tonal steps, section `#292025` and row `#362A31`. Locked in by a test in `test/app_theme_test.dart`.
- Category colours now come from `colorIn(context)`: darker shades on light themes, the existing shades on dark themes (`color` getter unchanged).
- Light amber for "Moderate" difficulty darkened to `#8A5A00`.
- Stronger tracks: Paper `#CBD4DE`, Peach Rose `#5E4B56`.

P1
- Peach Rose bubbles: rose, sage, lavender, peach and dusty blue gradients, picked per app name with a stable hash.
- Bubble glow scaled per theme: Midnight 1.0, Peach Rose 0.7, Paper 0.45.
- Selected "All" chip uses the theme accent (Midnight keeps white).
- AppBar has no scrolled-under tint in Paper and Peach Rose.
- Restriction card: the app name has its own row; difficulty tag and rule summary share the second line. Applies to all themes.

P2
- Bottom navigation: the selected tab gets a soft accent pill, so selection is not shown by colour alone. Applies to all themes.

## Token choices and deviations from the audit

- Peach Rose keeps Ypo's own background, raised colour, text, muted text and accent (`#211A1D`, `#403037`, `#F5E8E7`, `#C4ADB5`, `#E7B49C`) instead of the audit's proposals, because Ypo chose them. Only the section, row, track and border colours are new.
- Paper rows share white with sections, separated by a `#DDE4EC` border, as the audit allows.
- Midnight tokens are unchanged.

## Contrast (computed, composited over the actual surfaces)

Paper: category labels on their tinted pills are 4.6 to 5.2:1, muted text 6.0:1 on the page and 6.4:1 on white, accent 6.0:1, trend green 5.3:1, amber tag 4.7:1.
Peach Rose: category labels on their pills are 5.1 to 6.7:1, muted text 6.5:1, body text 11.5:1.
Exceptions: empty progress tracks (1.5:1 against the card) and card borders (1.3:1) are decorative and do not meet 3:1. The filled part of each bar carries the meaning.

## Verification

- `dart analyze`: no issues. `flutter test`: 402 passed.
- `test/category_usage_section_test.dart` now pins a dark theme, because its checks assert the dark category shades.
- Rendered screenshots of the dashboard bubbles, app list, Restrictions and Settings in all three themes, using a temporary test with test data and real Roboto fonts. They are not committed and contain no personal data.
- Not verified: on-device rendering (the phone was not connected), real app icons in bubbles, enlarged text, narrow screens and the theme picker dialog.

## Deferred (needs a decision)

- Neutral colours for trend direction instead of red for any increase. This changes what the chips mean, so it needs a separate decision.
- Less padding in app rows, thinner progress bars, renaming "Current list", collapsing repeated "New" chips, a compact Add button and restyled search/tabs. These change layout or wording in all themes.
- Lighter TikTok and other brand gradients on Paper. Paper still uses Midnight's brand gradients, with only the glow reduced.
- The new themes in the audit (Forest and the others).

The screenshots in `assets/reference/` contain personal usage data. They were kept out of the repository.
