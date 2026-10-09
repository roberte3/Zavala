# Zavala Behavior Inventory

The source of truth for what the behavior suite protects. See `SPEC.md` for the rules.

- **ID** never changes and is never reused. The test's display name starts with it.
- **Behavior** is one sentence about what the user sees, not about code.
- **Layer:** L1 model/command (`VinOutlineKitTests`), L2 editor (`ZavalaTests`), L3 smoke (`ZavalaUITests`).
- **Test:** `Suite/function()`, as `-only-testing` takes it.
- **Status:** `uncovered`, `covered · verified <date>` (its mutation in `mutations/<ID>.patch` failed the test), or `diverged → DV-nnn`.

Tools: `tools/behavior-report.sh` (what's broken), `tools/mutate.sh <ID>` (prove the test can fail).

---

# P1 — Outline editing and UI core

## ED: Editing — Indent / Outdent

| ID | Behavior | Layer | Test | Status |
|---|---|---|---|---|

---

# Observed Zavala quirks

Current behaviors that look unintended. They're recorded so the fork can decide on purpose whether to keep them. These aren't tested unless promoted to a numbered behavior.

- OPML import ignores `<expansionState>`: it's applied before the rows exist (`Account.importOPML`), so every imported row opens expanded.

