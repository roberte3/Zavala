# Tasks: Zavala Behavior Suite

Plan: `tasks/plan.md` · Spec: `SPEC.md`

Common commands (from SPEC.md):

```sh
export DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer
MAC='platform=macOS,variant=Mac Catalyst'
IPAD='platform=iOS Simulator,name=iPad Pro 11-inch (M5)'
L1() { xcodebuild test -project Zavala.xcodeproj -scheme VinOutlineKitTests -destination "$1" CODE_SIGNING_ALLOWED=NO "${@:2}"; }
```

Every area task follows the same loop for each behavior: write the sentence → write the test → see it pass → write the mutation patch → `tools/mutate.sh ID` sees it fail → mark `covered · verified <date>`.

---

## Phase 1: Foundation and first slice

### Task 1: Outline snapshot DSL and its own tests

**Description:** Test helpers that build an outline from indented text and compare a live outline against expected text, printing a tree diff on mismatch. Everything else depends on these, so they get tested first.

**Acceptance criteria:**
- [ ] `makeOutline(_:)` builds rows, nesting, `[x]` complete, `(+)` collapsed, and `> note` lines; `row(titled:)` finds a row or fails with its title.
- [ ] `expectOutline(_:_:)` round-trips: for 5 sample trees, `render(makeOutline(t)) == t`.
- [ ] A deliberate mismatch produces a failure message showing expected vs actual trees.

**Verification:**
- [ ] `L1 "$MAC" -only-testing:VinOutlineKitTests/OutlineSnapshotTests` passes, and same on `"$IPAD"`
- [ ] Manual: read one failure message and confirm the diff can be read at a glance

**Dependencies:** None
**Files:** `VinOutlineKit/Tests/VinOutlineKitTests/Support/OutlineSnapshot.swift`, `.../Support/OutlineSnapshotTests.swift`
**Scope:** S

### Task 2: Inventory files, mutation tool, and L1 behavior report

**Description:** Create the inventory and divergence files in the spec's format, `tools/mutate.sh`, and `tools/behavior-report.sh` (L1 for now, on both destinations).

**Acceptance criteria:**
- [ ] `BEHAVIORS.md` and `DIVERGENCES.md` exist with the spec's format and an empty ED section.
- [ ] `tools/mutate.sh ID` applies `planning/behaviors/mutations/ID.patch`, runs only that ID's test, exits 0 only if the test fails, and always restores the tree (also on Ctrl-C).
- [ ] `tools/behavior-report.sh` prints "all green" or one line per failing behavior as `ID · sentence · Mac|iPad`, and lists failures without an ID separately.

**Verification:**
- [ ] Run the report on a clean tree → all green on both destinations
- [ ] Add a throwaway `ED-999` test that always fails → report shows it; mutate script on a dummy patch restores `git status` to clean

**Dependencies:** Task 1
**Files:** `planning/behaviors/BEHAVIORS.md`, `planning/behaviors/DIVERGENCES.md`, `tools/mutate.sh`, `tools/behavior-report.sh`
**Scope:** M

### Task 3: Indent/outdent slice, end to end

**Description:** The reference slice: every indent/outdent behavior (Tab, Shift-Tab, multi-row selection, first child, top-level row, subtree carried along, undo/redo), written, tested, and mutation-verified.

**Acceptance criteria:**
- [ ] 6–10 ED-01x sentences in `BEHAVIORS.md`, each `covered · verified`.
- [ ] Each test asserts the full tree and undo/redo snapshots, through `MoveRowRightCommand`/`MoveRowLeftCommand`.
- [ ] Each has a mutation patch, and `tools/mutate.sh` fails the test for every one.

**Verification:**
- [ ] Report all green on Mac and iPad
- [ ] `for id in ED-010 …; do tools/mutate.sh $id; done` → every one reports "test failed as expected"

**Dependencies:** Tasks 1–2
**Files:** `BEHAVIORS.md`, `VinOutlineKitTests/Behaviors/IndentBehaviors.swift`, `planning/behaviors/mutations/ED-01*.patch`
**Scope:** M

## Checkpoint A: Quality bar review (you)
- [ ] You read `IndentBehaviors.swift` and the ED-01x entries and approve the quality bar, or say what to change. Stop here until you do.

---

## Phase 2: Editor-level tests

### Task 4: `ZavalaTests` hosted target with isolated app state

**Description:** You create an app-hosted Swift Testing unit test target named `ZavalaTests` in Xcode (File ▸ New ▸ Target ▸ Unit Testing Bundle, host = Zavala). I add the scheme/test plan wiring and make sure the hosted app runs against a temp accounts folder with CloudKit off.

**Acceptance criteria:**
- [ ] `ZavalaTests` builds and runs on Mac and iPad.
- [ ] A test asserts that the account manager's folder is under the temp directory and that CloudKit is disabled.
- [ ] Any production-code seam is approved by you beforehand, minimal, and in its own commit.

**Verification:**
- [ ] `xcodebuild test -scheme ZavalaTests -destination "$MAC"` and `"$IPAD"` pass
- [ ] Manual: your real outlines are unchanged after a run (compare modification dates)

**Dependencies:** Task 2
**Files:** `Zavala.xcodeproj` (via Xcode), `Zavala.xctestplan`, `ZavalaTests/Support/HostIsolationTests.swift`, possibly `Zavala/AppDelegate.swift`
**Scope:** M · **Needs you:** target creation; approval for any seam

### Task 5: L2 spike: Tab in a real editor

**Description:** Prove L2 works: open a DSL-built outline in an `EditorViewController` in a window, put the cursor at offset 3 of row B, send the Tab key command, and assert the tree and that the cursor is still at offset 3 in B. Extend the report to L2.

**Acceptance criteria:**
- [ ] `ED-012` (cursor kept after Tab) is covered, verified, and passes on Mac and iPad.
- [ ] Test helpers: `openEditor(outline)`, `placeCursor(row:offset:)`, `press(keyCommand)`, `cursor()`.
- [ ] Report includes ZavalaTests results.

**Verification:**
- [ ] Report all green on both destinations; `tools/mutate.sh ED-012` fails the test
- [ ] Run L2 five times in a row with no failures (flakiness check)

**Dependencies:** Tasks 3–4
**Files:** `ZavalaTests/Support/EditorHarness.swift`, `ZavalaTests/Behaviors/IndentEditorBehaviors.swift`, `tools/behavior-report.sh`, `BEHAVIORS.md`
**Scope:** M · **High risk:** if the editor can't be driven this way, stop and bring options to you

## Checkpoint B
- [ ] L1 + L2 green on Mac and iPad; full run time recorded in plan.md

---

## Phase 3: Full P1 inventory

### Task 6: Draft every P1 behavior sentence

**Description:** Go through `EditorViewController`, the row text views, `OutlineCommand` subclasses, and the menus/key commands, and write every P1 behavior as an `uncovered` sentence with its intended layer. Search/replace and tags are P2 and wait for Task 21.

**Acceptance criteria:**
- [ ] Every key command, menu action, and `OutlineCommand` in the P1 areas is listed with at least one behavior sentence.
- [ ] Sentences describe what the user sees, not code, and each states its layer (L1/L2).

**Verification:**
- [ ] Cross-check script/grep: every `UIKeyCommand` and `*Command.swift` in P1 areas is referenced by some entry
- [ ] Manual: you review

**Dependencies:** Task 5
**Files:** `planning/behaviors/BEHAVIORS.md`
**Scope:** S (one file, but a careful read of the editor code)

## Checkpoint C: Inventory review (you)
- [ ] You edit the list. Areas below are covered against the list as you approve it.

---

## Phase 4: P1 coverage

Each task below has the same shape:

- **Acceptance:** every sentence in the area is `covered · verified` on Mac and iPad, with full-tree and undo/redo assertions and a mutation patch.
- **Verify:** report green on both destinations, and `tools/mutate.sh` fails the test for every ID in the area.
- **Dependencies:** Checkpoint C.
- **Files:** `BEHAVIORS.md`, one L1 `Behaviors/<Area>Behaviors.swift`, at most one L2 `ZavalaTests/Behaviors/<Area>EditorBehaviors.swift`, and that area's mutation patches.
- **Split rule:** if an area has more than about 12 behaviors, it gets split into two tasks before starting.

- [ ] Task 7: Create rows: Return, Shift-Return, create inside/outside/before/after, cursor lands in new row
- [x] Task 8: Split and join: Return mid-text splits at cursor; Delete at start joins into previous; formatting kept
- [x] Task 9: Delete rows: single/multi, with children, cursor/selection afterward
- [x] **Checkpoint D:** all green both destinations; spot-run 3 random mutations
- [x] Task 10: Move up/down: within siblings, across parents, boundaries
- [x] Task 11: Collapse/expand: single, all, collapsing hides descendants, actions on collapsed rows
- [x] Task 12: Complete/uncomplete: Cmd-Return, children, hide-completed interaction
- [ ] **Checkpoint E:** all green; spot-run 3 random mutations
- [ ] Task 13: Notes: create/delete note, Option-Return newline, navigating topic⇄note
- [ ] Task 14: Cut, copy, paste, duplicate: subtree preserved, paste position, pasting plain text vs rows
- [ ] Task 15: Drag and drop: local reorder/reparent, drop from another outline
- [ ] **Checkpoint F:** all green; spot-run 3 random mutations
- [ ] Task 16: Group and sort rows
- [ ] Task 17: Keyboard navigation and focus: arrows/Ctrl-P/N across rows, Escape mode toggle, focus after each structural edit (mostly L2)
- [ ] Task 18: Multi-step undo/redo: sequences of mixed edits undo back to the exact original, then redo forward
- [ ] Task 18a: Text formatting (ED-270–276)
- [ ] Task 18b: Title and tags field (ED-290–293)
- [ ] **Checkpoint G:** all green; full run under 5 min on both destinations

### Task 19: L3 smoke flows

**Description:** You create a `ZavalaUITests` target in Xcode. Then about 10 real-typing flows on Mac: type rows, Tab/Shift-Tab, Return to split, Delete to join, Cmd-Return to complete, Cmd-Z.

**Acceptance criteria:**
- [ ] About 10 flows, each named with the ID(s) of the L1/L2 behaviors it confirms.
- [ ] Uses the same isolated app state as Task 4.

**Verification:** passes 3 runs in a row; report includes L3 (Mac only)
**Dependencies:** Checkpoint G · **Needs you:** target creation
**Files:** `ZavalaUITests/SmokeFlows.swift`, `tools/behavior-report.sh`
**Scope:** S

### Task 20: P1 completion audit

**Acceptance criteria:**
- [ ] No `uncovered` P1 rows remain.
- [ ] Mutations for 10 randomly chosen IDs all fail their tests (script picks them).
- [ ] Full L1+L2 run on both destinations is under 5 minutes.

**Verification:** audit output pasted into plan.md
**Dependencies:** Task 19
**Scope:** XS

## Checkpoint H: P1 done (you)

---

## Phase 5

- [ ] Task 21: P2 inventory (see the P2 list in BEHAVIORS.md). Then plan coverage tasks the same way as Phase 4, after your review.
- [ ] Task 22: Sync/CloudKit (P3) inventory only, no tests.
