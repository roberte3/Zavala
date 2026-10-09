# Intent: Zavala Behavior Test Suite

Confirmed 2026-10-09.

- **Outcome:** A behavior inventory for Zavala's editing and UI core: a written list of the behaviors that matter, each backed by a test, so every change to the Embark-on-Mac project shows exactly which Zavala behaviors broke.
- **User:** The maintainer of the Embark-on-Mac fork, built on Zavala.
- **Why now:** Before the fork starts changing things. A first attempt (with a weaker model) produced tests that didn't check behavior anyone cared about.
- **Success:** A failing test reads as a plain behavior sentence. Every test would actually fail if that behavior changed (no tautologies, no assertions that restate the implementation). Intended changes are recorded in a divergence log rather than rewritten silently; the log becomes the record of how the new app differs from Zavala.
- **Priority:** (1) outline editing and UI core: rows, indent/outdent, move, collapse/expand, split/join, keyboard navigation, undo/redo; (2) settings; (3) sync/CloudKit.
- **Constraint:** Mac is the primary target. iPad coverage is a nice-to-have.
- **Out of scope:** Persistence and file format (being replaced), iPhone-specific behavior, salvaging the earlier attempt's tests.
