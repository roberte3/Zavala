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
- [ ] Task 17: Keyboard navigation and focus (L2-heavy)
- [x] Task 18: Multi-step undo/redo sequences
- [ ] Task 18a: Text formatting
- [ ] Task 18b: Title and tags field
- [ ] Checkpoint G
- [ ] Task 19: L3 smoke flows (~10, Mac)
- [ ] Task 20: P1 completion audit

### Checkpoint H: P1 done
- [ ] All spec success criteria 1–5 met for P1

### Phase 5: Settings (P2) and sync (P3)
- [ ] Task 21: P2 inventory (settings, search/replace, tags, links, images, numbering, zoom, history, Open Quickly, backlinks, lock, print, export, share), then plan its coverage tasks
- [ ] Task 22: Sync/CloudKit inventory only (P3)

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

- 2026-10-09: Plan approved. Search/replace and tags are P2.
