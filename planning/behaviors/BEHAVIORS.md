# Zavala Behavior Inventory

The source of truth for what the behavior suite protects. See `SPEC.md` for the rules.

- **ID** never changes and is never reused. The test's display name starts with it.
- **Behavior** is one sentence about what the user sees, not about code.
- **Layer:** L1 model/command (`VinOutlineKitTests`), L2 editor (`ZavalaTests`), L3 smoke (`ZavalaUITests`).
- **Test:** `Suite/function()`, as `-only-testing` takes it.
- **Status:** `uncovered`, `covered · verified <date>` (its mutation in `mutations/<ID>.patch` failed the test), or `diverged → DV-nnn`. A `· known bug ZB-nnn` suffix means part of the test is wrapped in `withKnownIssue`.

Tools: `tools/behavior-report.sh` (what's broken), `tools/mutate.sh <ID>` (prove the test can fail).

---

# P1 — Outline editing and UI core

## ED: Editing — Indent / Outdent

Unless noted, undo restores the outline exactly and redo re-applies the edit; every test checks both.

| ID | Behavior | Layer | Test | Status |
|---|---|---|---|---|
| ED-010 | Indenting a row (Tab) makes it the last child of the row above it, bringing its children along | L1 | IndentBehaviors/ed010() | covered · verified 2026-10-09 |
| ED-011 | Indenting the first row at its level does nothing, and Indent is unavailable for it | L1 | IndentBehaviors/ed011() | covered · verified 2026-10-09 |
| ED-012 | After Tab, the cursor stays at the same character position in the moved row | L2 | IndentEditorBehaviors/ed012() | covered · verified 2026-10-09 |
| ED-013 | Indenting several adjacent rows makes them all children of the row above, in their original order | L1 | IndentBehaviors/ed013() | covered · verified 2026-10-09 |
| ED-014 | Indenting a row under a collapsed row expands that row so the moved row stays visible | L1 | IndentBehaviors/ed014() | covered · verified 2026-10-09 |
| ED-015 | Outdenting a row (Shift-Tab) moves it, with its children, to just after its parent; rows below it stay under the old parent | L1 | IndentBehaviors/ed015() | covered · verified 2026-10-09 |
| ED-016 | Outdenting a top-level row does nothing, and Outdent is unavailable for it | L1 | IndentBehaviors/ed016() | covered · verified 2026-10-09 |
| ED-017 | Outdenting several sibling rows keeps their order, placed just after their old parent | L1 | IndentBehaviors/ed017() | covered · verified 2026-10-09 |
| ED-018 | Outdenting a row together with one of its own children moves only the row; the child stays inside it | L1 | IndentBehaviors/ed018() | covered · verified 2026-10-09 |
| ED-019 | Indenting an incomplete row under a completed row marks that row incomplete | L1 | IndentBehaviors/ed019() | covered · verified 2026-10-09 · known bug ZB-001 |
| ED-020 | Indenting a completed row under an incomplete row whose children are then all complete marks that row complete | L1 | IndentBehaviors/ed020() | covered · verified 2026-10-09 · known bug ZB-001 |
| ED-021 | Outdenting the last incomplete child of a row whose other children are complete marks that row complete | L1 | IndentBehaviors/ed021() | covered · verified 2026-10-09 |
| ED-022 | Indenting while editing a row keeps its new text; undo restores both the position and the earlier text | L1 | IndentBehaviors/ed022() | covered · verified 2026-10-09 |

---

# Known Zavala bugs

Places where Zavala behaves wrongly. The test asserts the correct behavior and wraps the wrong part in `withKnownIssue("ZB-nnn …")`, so the suite stays green. If the fork fixes the bug, that test fails with "Known issue was not recorded". Then remove the `withKnownIssue`, mark the bug fixed here, and add a divergence entry.

| ID | Bug | Behaviors | Status |
|---|---|---|---|
| ZB-001 | Undo doesn't reverse automatic completion changes made by indent: undo moves the row back but the new parent keeps its changed completion. (Outdent's undo does reverse it, ED-021.) | ED-019, ED-020 | open |

---

# Observed Zavala quirks

Current behaviors that look unintended. They're recorded so the fork can decide on purpose whether to keep them. These aren't tested unless promoted to a numbered behavior.

- Outdent collects the rows below the outdented row (`siblingsToMove` in `Outline.moveRowsLeft`) but never uses them; those rows stay under the old parent (ED-015).
- OPML import ignores `<expansionState>`: it's applied before the rows exist (`Account.importOPML`), so every imported row opens expanded.

