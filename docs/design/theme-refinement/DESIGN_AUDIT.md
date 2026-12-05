# FocusTrace — consolidated theme design audit

## 1. Design direction and evidence

Midnight is the strongest baseline: high legibility, distinct gradient bubbles, clear app-card separation, and strong visual identity. Light is functional but flat/washed out; Peach Rose is warm and attractive in Settings but loses visual richness and card hierarchy on the dashboard. Subjective initial scores: Midnight 8.5/10, Light 6.5/10, Peach Rose 7/10. These are visual opinions, not user-study results or measured accessibility scores.

Preserve the bubbles, existing metrics, app categories, compact navigation and local-first identity. Refine the system instead of rebuilding it. Screenshot references are indexed in `README.md`. Screenshots show different moments and app lists, so compare layout and visual treatment rather than demanding identical data. Only Light restrictions and Peach Rose settings are supplied; their other theme variants need inspection.

## 2. Component feedback and intended fixes

| Component | Observed weakness | Target / suggested change | Priority |
|---|---|---|---|
| Shared theming | Light/Peach app rows appear flat whereas Midnight has distinct cards. Some chip colours look reused from dark mode. Root cause unverified. | Audit tokens, state and component structure; restore equivalent grouping and readable semantic colour roles. Keep consistent geometry. | P0 |
| Light categories | Yellow Entertainment, peach Activity, cyan Web, lavender Productivity text appear pale against tinted backgrounds. | Darken foregrounds and provide appropriate light tints; validate contrast including category icons. | P0 |
| Status colours | Difficulty, trends, muted/disabled text and empty tracks may be hard to distinguish. | Theme-specific semantic foreground/background/border combinations. Keep directional text/icons. | P0 |
| Light surfaces | Grey-blue chart/list panels and white page lack a clean hierarchy; header surface in restrictions feels disconnected. | Use near-white page and clean white cards, subtle cool-neutral borders; avoid overusing blue-grey fills. | P1 |
| Light bubbles | Gradients feel muddy, coloured shadows heavy, dark TikTok endpoint harsh; rings faint. | Softer gradients, lighter endpoints as needed, reduce glow/shadow (roughly 50–70% as a trial, not a fixed spec), subtle or absent decorative rings. | P1 |
| Peach Rose bubbles | Nearly all bubbles are pink, with a few peach ones; depth and differentiation lost. | Complementary rose, sage, lavender, peach and dusty blue gradients. Preserve icon colours and size semantics. Restrained glow. | P1 |
| Midnight bubbles | Strong chart identity, but excess whitespace and decorative rings. | Preserve existing vibrant gradients and depth; evaluate spacing/rings across themes without sacrificing touch targets or chart layout. | P2 |
| App list grouping | Light/Peach lack visibly distinct card surfaces; outer card can feel heavy. | Restore individual cards or equivalent clear grouping. Consider removing redundant outer frame only if a shared treatment is better in all themes. | P0/P1 |
| App list density | Large vertical gaps, many pills and thick progress bars compete with metrics. | Trial 15–20% reduction of unnecessary vertical padding; thin progress bars modestly; make comparison chips lighter and less dominant. Preserve readability and tap targets. | P1 |
| App list labels | “Current list” is vague; D/W/M can be unclear; three repeated New chips add noise. | Prefer “App usage” / “Usage breakdown” via localisation; clarify existing comparison periods via accessible text or explanation. Collapse identical New indicators only if semantics and behaviour remain intact. | P1/P2 |
| Category filters | Selected All looks grey/black, rather than theme-aware; long chips take considerable space. | Theme-accent tint, readable foreground and clear selection outline/state; retain horizontal scrolling and category totals. | P1 |
| Trends | Red for any increase / green for any decrease can imply that beneficial activity is bad. | Consider neutral directional indicators unless goal-context exists. Preserve comparison meanings, numerical values and history states. | P1 / follow-up if behavioural change |
| Restrictions header | Add button visually dominates; grey header clashes with body. | Align header surface with page; compact theme-accent Add button with clear affordance and accessible target. | P1 |
| Restriction cards | App names truncate; difficulty and remaining time compete in one row. | App icon/name and overflow on first row; difficulty + daily limit as secondary metadata; remaining time on separate aligned row above progress track. Allow long names and text scaling. | P1 |
| Restrictions progress | Empty tracks extremely faint. | Improve track visibility without implying usage when empty; verify fill/track states. | P0/P1 |
| Restrictions search/tabs | Search oversized; Today/This week underline feels dated; Limit buttons have strong outlines. | Compact search, shared segmented treatment if appropriate, soften Limit button borders and keep clear actions. Preserve existing filtering/time semantics. | P1 |
| Settings | Peach Rose settings looks good; heading weight differs from Restrictions, some descriptions long, grouping inconsistent. | Align typography and spacing, consider slightly smaller icons/chevrons; shorten summaries only where detail remains available in the relevant screen. Preserve privacy text and access to explanations. | P1 |
| Navigation | Selected icon has colour only; otherwise basic appearance. | Consider a subtle selected surface or stronger selected affordance consistent across themes; maintain accessible selection semantics and nav destinations. | P2 |
| Theme selection | Theme name alone may not communicate visual differences (picker not shown). | Inspect existing picker; consider miniature previews and clear current selection, with no new dependencies or behaviour change. | P2 |
| Midnight surfaces | Individual app cards have slightly greenish-grey tone compared with navy background. | Optional subtle navy harmonisation after verifying contrast; avoid changing Midnight unnecessarily. | P2 |

## 3. Proposed semantic colour tokens

These HEX values are design starting points, **not** exact sampled existing values or a mandatory palette. Map roles onto the repository's existing theme system. Check composited contrast and adjust if necessary; maintain existing brand names. Do not paste these values into individual widgets.

| Token | Midnight (reference direction) | Light (Glacier direction) | Peach Rose |
|---|---|---|---|
| Background | `#070B13` | `#F7F9FC` | `#211B20` |
| Surface | `#101722` | `#FFFFFF` | `#2B2229` |
| App card | `#181F2A` | `#FFFFFF` | `#382C34` |
| Primary accent | `#8DD2EF` | `#096B89` | `#F0BBA6` |
| Primary text (proposed) | `#F1F4F8` | `#182330` | `#F5E8E9` |
| Secondary text | `#98A5B7` | `#64748B` | `#BDAAB4` |
| Border (decorative) | `#293342` | `#DFE6EE` | `#493B45` |

Light surface and app card can share white if borders/spacing provide clear separation. Decorative borders need not meet control-boundary contrast, but meaningful UI outlines must. Preserve existing Midnight tokens where they already work.

### Category chip roles (foreground / background)
| Category | Light | Dark starting point (adapt for Peach Rose if needed) |
|---|---|---|
| Entertainment | `#89600F` / `#F8EDCD` | `#F4D078` / `#443925` |
| Activity | `#A3472B` / `#FAE9E2` | `#F4AD94` / `#49332E` |
| Web | `#166A88` / `#DDEFF6` | `#82CDE5` / `#293E48` |
| Productivity | `#7251A6` / `#EEE6FA` | `#C9B3EE` / `#3B304B` |

Audit all remaining categories and status tokens too. Category colour semantics should not change across themes; shade/tint may change. Do not infer category from bubble colour unless that is already an explicit encoding.

### Peach Rose chart gradient candidates
| Palette family | Light endpoint | Dark endpoint |
|---|---|---|
| Rose | `#E9B4C7` | `#AD6685` |
| Sage | `#C3DBC2` | `#729985` |
| Lavender | `#D3C5ED` | `#9380B4` |
| Peach | `#FFD1B9` | `#C98D76` |
| Dusty blue | `#B8D4E9` | `#7399BA` |

Use subtle depth with restrained shadows. Preserve stable/deterministic colour assignment if present. Avoid changing app colour mappings between refreshes for no reason. Bubble sizes should communicate duration consistently; audit existing mapping and minimum-size behaviour, but don't silently change it. If the chart uses proportional area, diameter scales with square root of duration; any minimum size or compression should be understood before suggesting changes.

### Other semantic roles to inspect
Elevated surfaces; primary/secondary/muted/disabled text; selected/unselected/pressed states; category chip colours; trend up/down/neutral and success/warning/error; restriction difficulty and remaining-time states; chart palette/gradient/glow/rings; progress fill/track; borders/dividers; system bars where app-controlled. Use existing theme roles when possible, avoid speculative refactors and direct widget-specific HEX constants.

## 4. Structural targets

**Dashboard:** Keep date navigation and tracked total, then Usage Bubbles, then app list. Bubble chart stays a signature element. Consider reducing unused vertical space without compressing bubble packing or clipping icons. App cards should use consistent layout: app icon + name/category/launches, right-aligned time and percentage, secondary comparisons, progress bar. Use a consistent spacing scale and visual grouping across themes.

**Restrictions:** Shared rounded card; icon + full app name + overflow; difficulty and daily limit below; remaining time aligned above track. Header Add action compact, search and tabs cohesive, Limit actions readable. No change to actual restriction logic or available controls.

**Settings:** Maintain grouped preference rows and section labels; unify heading typography and icon alignment. Shorten summaries cautiously. Do not remove privacy information or obscure permission implications.

## 5. Acceptance criteria
- [ ] Light normal text and chips pass targeted WCAG AA contrast; meaningful controls and indicators remain distinguishable. Actual rendered/composited combinations checked, not just isolated HEX values.
- [ ] App rows are clearly grouped in Light and Peach Rose, with shared structure across themes; no redundant heavy framing.
- [ ] Peach Rose bubbles have a coherent multicolour gradient palette; Light bubbles have cleaner gradients and less heavy glow; Midnight retains its existing visual identity.
- [ ] App icons remain recognisable; sizes, usage values, launches, percentages and existing comparison meanings remain unchanged.
- [ ] Category and trend states are clear without relying on colour alone. Missing history is not mislabelled as new activity.
- [ ] Restriction cards handle long app names and remain readable across progress states; search, tabs and limit actions retain their function.
- [ ] Typography, padding, radius, surface hierarchy and selected states are consistent; touch targets, text scaling and localisation are preserved.
- [ ] All existing themes and theme persistence work; affected screens have no visible regressions, clipping or overflow in checked states.
- [ ] Relevant tests, build and static checks run; screenshot comparisons captured if available. Any unverified items are explicitly reported.
- [ ] No unrelated feature changes, new dependencies, backend changes, commits or pushes.

## 6. Deferred ideas — do not implement without separate approval
- Bubble tap duration tooltip if not already available; this is an interaction change, not a theme fix.
- Larger chart/packing algorithm changes, new comparison semantics based on user goals, major dashboard redesign.
- New themes: Forest (`#111C18`, `#1E2E26`, `#A3D1A8`), Lavender Dusk (`#191624`, `#282337`, `#C0AAEF`), Warm Sand (`#F5F0E8`, `#FFFCF6`, `#986B49`), AMOLED (`#000000`, `#111111`, `#8DD2EF`). Forest is the preferred next candidate, after existing themes are polished. These are exploratory suggestions only.

**Priority rule:** Contrast and shared component correctness first; visual polish second; extras last. Use the screenshots as evidence and repository code as the source of truth. Do not implement every suggestion blindly if it conflicts with accessibility, existing interactions or a proven design constraint.
