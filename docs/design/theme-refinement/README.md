# FocusTrace — theme refinement handoff

**Goal:** polish Light and Peach Rose to match the quality and visual identity of the existing Midnight default, without redesigning the application or changing its behaviour.

1. Extract this folder into a temporary location or a project documentation folder (e.g. `docs/design/theme-refinement/`).
2. Open the FocusTrace repository in Claude Code and give it `CLAUDE_PROMPT.md` as the task. Ensure it can read the adjacent `DESIGN_AUDIT.md` and `assets/reference/`.
3. Have Claude implement and verify the scoped improvements, then compare the new screenshots against the supplied references.

Repository reference supplied by the project: https://github.com/sneri12pic/FocusTrace . The current local checkout is the source of truth; this package does not claim to have inspected its code or branch.

## Package contents
- `CLAUDE_PROMPT.md` — implementation instructions, scope, workflow and reporting requirements.
- `DESIGN_AUDIT.md` — consolidated feedback, proposed colour tokens, priorities and acceptance criteria.
- `assets/reference/` — eight original screenshots, renamed for convenience.

## Reference index
| File | Screen |
|---|---|
| `01-light-usage-bubbles.jpg` | Light dashboard bubbles |
| `02-light-app-list.jpg` | Light usage list |
| `03-light-restrictions.jpg` | Light restrictions |
| `04-peach-rose-usage-bubbles.jpg` | Peach Rose dashboard bubbles |
| `05-peach-rose-app-list.jpg` | Peach Rose usage list |
| `06-peach-rose-settings.jpg` | Peach Rose settings |
| `07-midnight-usage-bubbles.jpg` | Midnight dashboard bubbles (baseline) |
| `08-midnight-app-list.jpg` | Midnight usage list (baseline) |

**Evidence boundary:** screenshot-only design review, not a code audit. Proposed colours are starting points, not measured or approved design tokens. Differences between screenshots could arise from component states rather than theme logic; investigate before changing. Original screenshots contain personal app usage and status-bar information; keep them local or in an appropriate private workspace, not public source control or production assets. No repository files have been changed by this handoff.
