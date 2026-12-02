# Implementation Plan: Zavala Behavior Suite

Spec: `SPEC.md` (approved 2026-10-09). Tasks: `tasks/todo.md`. Harness lessons: `planning/behaviors/HARNESS-NOTES.md`.

## Overview

Build the behavior inventory and its tests, one area at a time. The first slice (indent/outdent) goes all the way through the process: behavior sentences, full-snapshot tests, recorded mutation checks, and the report. You review that slice before anything else is built, because the main risk is repeating the first attempt's weak tests at scale. After that, the riskiest infrastructure (the app-hosted editor tests) gets proven, the full P1 inventory is drafted for you to edit, and then each P1 area is covered in its own task.

## Architecture Decisions

- **Outline DSL via OPML.** `makeOutline("- A\n  - B")` converts the text to OPML in memory and loads it with `Account.importOPML(Data, tags:)` into a temp `AccountManager` (the pattern upstream `VOKTestCase.loadOutline` already uses). `expectOutline` renders the live outline back into the same DSL and compares strings, so a failure prints a readable tree diff. OPML is only the loader here, and no test asserts on it (persistence is out of scope).
- **Mutation checks are stored, not just performed.** Each verified behavior has a small patch in `planning/behaviors/mutations/<ID>.patch` that breaks it. `tools/mutate.sh <ID>` applies the patch, runs that one test, expects a failure, and reverts. This makes the spec's "prove it can fail" rule repeatable, and it makes the success-criterion-4 audit a script run.
- **Report keys off the test display name.** Every behavior test's name starts with its ID (`ED-010 …`). `tools/behavior-report.sh` runs the layers on Mac and iPad, collects the failing names, and prints `ID · sentence · destination` by looking each ID up in `BEHAVIORS.md`. Upstream tests without IDs show up under "unmapped failures".
- **L2 test isolation.** The hosted app must not open the real accounts folder (`~/Library/...`), iCloud, or windows from your last session. If the app has no existing seam for this, add a minimal one: an environment/launch check that points `AccountManager` at a temp folder and disables CloudKit. This is a production-code change, so it's an *ask-first* item under the spec's boundaries and gets its own commit.
- **Test targets are created in Xcode by you, not by editing `project.pbxproj` by script.** The first attempt needed `tools/fix_project.py` for this. A target made in Xcode's UI takes about 2 minutes and is reliable. I wire up everything else.

## Task List

### Phase 1: Foundation and first slice
- [x] Task 1: Outline snapshot DSL and its own tests
- [x] Task 2: Inventory files, mutation tool, and L1 behavior report
- [x] Task 3: Indent/outdent slice, end to end (ED-01x)

### Checkpoint A: Quality bar review (you)
- [ ] You read the indent/outdent tests and inventory entries and confirm "this is the quality I want", or say what to change. Nothing else is built until then.

### Phase 2: Editor-level tests (highest technical risk)
- [x] Task 4: `ZavalaTests` hosted target with isolated app state
- [x] Task 5: L2 spike: Tab in a real `EditorViewController`, cursor checked, on Mac and iPad

### Checkpoint B
- [x] L1 and L2 green on both destinations; report covers both layers; L2 run time noted
  - 2026-10-09: full report (L1+L2, Mac+iPad, warm build) 91s. L2 itself: ~0.8s Mac, ~1.6s iPad; 10/10 consecutive runs passed.

### Phase 3: Full P1 inventory
- [x] Task 6: Draft every P1 behavior sentence (all `uncovered`)

### Checkpoint C: Inventory review (you)
- [ ] You edit, cut, or add behavior sentences. This list defines what "covered" means for P1.

### Phase 4: P1 coverage (one area per task)
- [x] Task 7: Create rows (Return, Shift-Return, inside/outside/before/after)
- [x] Task 8: Split and join (Return mid-text, Delete at start)
- [x] Task 9: Delete rows
- [x] Checkpoint D
  - 2026-10-09: report all green on Mac and iPad (2:12). Random mutations ED-075, ED-055, ED-014: all killed.
- [x] Task 10: Move up/down
- [x] Task 11: Collapse/expand (single, all, effect on hidden children)
- [x] Task 12: Complete/uncomplete
- [x] Checkpoint E
  - 2026-10-09: report all green on Mac and iPad (2:23). Random mutations ED-012, ED-011, ED-018: all killed.
- [x] Task 13: Notes (create, delete, Option-Return)
- [x] Task 14: Cut, copy, paste, duplicate
- [x] Task 15: Drag and drop (local and between outlines)
- [x] Checkpoint F
  - 2026-10-09: report all green on Mac and iPad (2:48, after Task 15 with no changes since). Random mutations ED-170, ED-012, ED-150: all killed.
- [x] Task 16: Group and sort rows
- [x] Task 17: Keyboard navigation and focus (L2-heavy)
  - 2026-10-09: ED-230..ED-239 covered, each mutation killed. Mac and iPad green. The iPad red for ED-210 (Task 16) is under Outstanding, as recorded in its commit.
- [x] Task 18: Multi-step undo/redo sequences
- [x] Task 18a: Text formatting
- [x] Task 18b: Title and tags field
- [x] Checkpoint G
  - 2026-10-09: report all green on Mac and iPad (3:30 for the whole script, builds included, nothing else testing). L1: 154 tests, 9 known issues, ~4s Mac / ~7s iPad. L2: 65 tests, 8 known issues, ~64s Mac / ~74s iPad. Random mutations ED-211, ED-135, ED-055: all killed. No `uncovered` rows left in the inventory.
- [x] Task 19: L3 smoke flows (~10, Mac)
  - 2026-10-10: 13 flows in `ZavalaUITests/SmokeFlows.swift`, each named with the IDs it confirms; every flow checks the app started isolated (0 outlines). Passed 3 runs in a row with the final code (each ~4:15, 2 known issues = ZB-012). Full report with L3 all green (7:36: L1+L2 Mac and iPad, L3 Mac). Flows fail under mutations ED-050 and ED-130 (the ED-130 flow was extended to cover un-completing after the first check survived).
  - Found ZB-012 (typing then Tab/Return gets no undo step of its own). ED-252's L2 test hid it by saving the typing first; it now types as real keys do, with the bug under `withKnownIssue`, and a new mutation patch (killed).
  - Decided 2026-10-10: L3 is not in the default report; run it with `tools/behavior-report.sh --with-l3` when nobody is using the Mac (revisit with a second Mac).
- [x] Task 20: P1 completion audit
  - 2026-10-10: 116 P1 behaviors, all `covered · verified`, each with a mutation patch; no `uncovered` rows.
  - Random mutations (picked by `sort -R`): ED-115, ED-150, ED-059, ED-230, ED-091, ED-019, ED-155, ED-273, ED-154, ED-272: 10/10 killed. (ED-273's first run didn't run: the test host hung before connecting; re-run killed.)
  - Report, L1+L2 on Mac and iPad, warm build: all green in 3:24. L1: 154 tests (~4 s Mac, ~6 s iPad); L2: 65 tests (~64 s Mac, ~74 s iPad).
  - Open: on 2026-10-10 L2 on Mac was sometimes much slower (360 s and 137 s instead of ~64 s, all passing; single tests up to 55 s) and once the test host hung. Cause not found; the screen wasn't locked and no stray app or runner was running. Possibly Automation Mode (enabled for L3) starting during L2 runs: `automationmode-writer` was running during an L2 run. A cold run after mutations took 5:18.

### Checkpoint H: P1 done
- [ ] All spec success criteria 1–5 met for P1
  - 2026-10-10: review prepared: https://claude.ai/artifact/VFk2eMqpZpcaarVYLES8Gd (criteria 1–5 met; also asks you to sign off Checkpoints A and C, and to decide on the 12 known bugs).

### Phase 5: Settings (P2) and sync (P3)
- [x] Task 21: P2 inventory (settings, search/replace, tags, links, images, numbering, zoom, history, Open Quickly, backlinks, lock, print, export, share), then plan its coverage tasks
  - 2026-10-10: inventory drafted in `BEHAVIORS.md` (P2): 14 areas, 108 rows; all `uncovered`, each with an intended layer, many marked **(?)** where the code alone didn't settle the sentence. Coverage tasks are **not** planned yet: they wait for your review of the inventory (proposal at the end of the P2 section: Tasks 23–31).
- [x] Task 22: Sync/CloudKit inventory only (P3)
  - 2026-10-10: 45 `SY-` behaviors in `BEHAVIORS.md` (account/setup, when sync runs, sending, receiving, merging, sharing), all `uncovered` by design. Drafted from code only, nothing run against iCloud; three sentences flagged as uncertain (SY-016, SY-037, SY-041). Testing it would need a seam around `CKContainer`/`VCKZone` first.

### Phase 6: Persistence (P1b) and Phase 7: Settings (P2), done 2026-10-13/14
- [x] Persistence plan added to SPEC (P1b); PS-001..052 written. 29 of 30 covered; PS-043 needs a seam. Found ZB-013, ZB-014 (unfiled).
- [x] Settings: ST-001..009, 011..014, 016..018, 022, 024 covered (18 of 24). Found ZB-015, ZB-016 (unfiled). Open: ST-010, 019, 020, 021, 023, 025.
- [ ] Remaining P2 areas, 2026-10-15: EX, SR, TG, NM, ZM, HS, BL, LK, IM covered or all but a few rows; LC complete (10 of 10, four seams); OQ 3 of 4 (OQ-004 blocked); PR, SH still open. Per-row status is in `planning/behaviors/BEHAVIORS.md`. P3: SY.
- See `planning/HANDOFF.md` for the full current state, the recommended order, and the rules for resuming.

## Verification runs

- 2026-10-09, `a26a8843` (Tasks 1–16 and 18 committed): all green on Mac and iPad, L1 and L2. Mac L2 alone: 42 tests, 8 known issues. Took two runs: another session was running tests at the same time, and its runs killed this run's test host (shared iPad simulator, and the one Mac). L1 Mac and L1/L2 iPad came from a run on a private iPad simulator; L2 Mac from a run with no other tests running. Timing isn't meaningful under that contention (5:17 for the shared run); measure at Checkpoint G on a quiet machine.

## Outstanding (look into at the end of the project)

- [ ] **Open issue: ED-210 on iPad** (recorded 2026-10-09; decided: keep the full assertion on Mac, investigate at the end)

  **What happens.** ED-210 (`GroupSortEditorBehaviors/ed210()`): with Bravo and Charlie selected in row-selection mode, Group Rows (Opt-Cmd-G) groups them correctly on both platforms, and undo/redo restore the exact outlines. On Mac the cursor then sits in the new empty row (`"" @ 0`), as the sentence says. On the iPad simulator there's no cursor and nothing selected afterwards. The test asserts the cursor on Mac only (`#if targetEnvironment(macCatalyst)`); everything else is asserted on both.

  **What was checked.**
  - Not timing: waiting up to 2 s for a cursor on iPad (state-based wait) times out with `no cursor`, `selected=[]`.
  - Group from the cursor (no row selection) on iPad *does* put the cursor in the new row (`"" @ 0`). So the difference is specific to starting from row-selection mode.
  - Entering row-selection mode with Esc (the editor's own `toggleMode`) instead of `selectRows` on iPad: right after Esc, `selectedTitles` was `[]` and there was no cursor, so Group then had nothing to act on ("No responder handled Cmd-Option-g"). On Mac, Esc leaves the row selected. So on iPad, row-selection mode itself doesn't seem to hold in the harness, at least via Esc.
  - `selectRows` (used by ED-210, ED-072, ED-074) does select the rows on iPad: its own `#expect(selectedTitles == titles)` passes. The editor's `didSelectItemAt` only resigns the text view and calls `updateUI()`, which `selectRows` matches, so the harness looked equivalent to a tap.
  - `GroupRowsCommand` creates the row with `createRows(_:beforeRow:moveCursor: true)`; the cursor move goes through `applyChangesRestoringState` → `moveCursorToRow`, which has no platform branch. If the cell isn't ready it retries once in a `Task`.

  **Not yet known.** Whether this is real iPad behavior (a Zavala bug, or deliberate: a comment near `restoreCursorPositionAfterScroll` says on iOS Zavala doesn't want the cursor and keyboard to come back until the user selects something) or a harness artifact (for example, what is first responder on iPad after the text view resigns, or whether the collection view keeps its selection). ED-072 and ED-074 (Delete Rows from row-selection mode) pass on iPad, so row-selection mode works at least long enough for a menu command.

  **Next steps.** (1) On iPad, log `UIResponder.currentFirstResponder` and `collectionView.indexPathsForSelectedItems` before and after Group, and after Esc. (2) Read `toggleMode` and the selection/first-responder handling in `EditorViewController` for iOS-only paths. (3) If possible, try it by hand on an iPad or the simulator with a hardware keyboard: select two rows, press Opt-Cmd-G, and see where the cursor is. (4) Then either make ED-210 assert the iPad behavior (stating the platform in the sentence), file it as a ZB bug with `withKnownIssue`, or fix the harness.

## Parallelization

Phase 4 area tasks are independent once Tasks 1–6 are done, and could run in parallel sessions. They all edit `BEHAVIORS.md`, but different sections of it, so conflicts are small. Running them one after another is simpler and lets each checkpoint catch drift in quality.

## Risks and Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Tests drift back to weak assertions as volume grows | High | Mutation patch required per behavior; Checkpoint A sets the bar; Task 20 re-runs 10 random mutations |
| Hosted app touches your real outlines/iCloud | High | Task 4 isolation is proven before any L2 test; temp folder asserted by a test |
| `EditorViewController` can't be driven headlessly (needs a window/scene, first responder) | High | Task 5 is a spike done before bulk work. Fallback: drive from a window in the test host's scene; last resort, move those behaviors to L3 |
| Xcode 27 beta / branch-pinned dependencies break builds | Med | Pins are in `Package.resolved`; never `swift test`; rebase on upstream deliberately |
| Upstream behaviors that are async or animation-timed (collapse, scroll) are flaky in L2 | Med | Turn editor animations off in tests (`disableEditorAnimations` default exists); wait on state, never sleep |
| Mac vs iPad behavior differs and causes false failures | Low | Sentence states the platform; test branches on platform |

## Decisions

- 2026-10-13: Persistence behavior is in scope (P1b); byte format and migration stay out of scope. Nothing is pushed or filed without the user asking.
- 2026-10-13: iCloud-synced settings go through `AppDefaults.syncedStore` so settings tests are safe and work unsigned.
- 2026-10-09: Plan approved. Search/replace and tags are P2.
- 2026-10-10: L3 smoke flows are optional (`--with-l3`), not in the default report, until tests can run on a second Mac.
