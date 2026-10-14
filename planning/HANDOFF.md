# Handoff: where the behavior suite stands (2026-10-14)

Read this first when resuming. Then `SPEC.md` (rules), `tasks/plan.md` (task status), `planning/behaviors/BEHAVIORS.md`
(per-behavior status), and `planning/behaviors/HARNESS-NOTES.md` (harness lessons).

## What this is
A behavior test suite for Zavala (upstream `vincode-io/Zavala`), to act as a safety net for the user's
Embark-on-Mac fork. Work is on local branch `behavior-suite` in `/Users/roberte3/Developer/Zavala-opensource/Zavala`.
The upstream maintainer asked the user to fork and send pull requests.

## Standing rules (from the user)
- **Do not push to GitHub** unless asked. `behavior-suite` has no upstream; nothing from the persistence or settings
  work has been pushed.
- **Do not file issues or open PRs** unless asked. Bugs ZB-013..016 are written up but unfiled.
- Other sessions may edit the tree: use a worktree for anything long, commit only your own paths, never commit on a red report.
- L3 (`ZavalaUITests`) types real keys: ask the user to leave the Mac alone first. It is not in the default report.
- Suite rules are in `SPEC.md`: every covered row needs a mutation patch (`planning/behaviors/mutations/<ID>.patch`)
  that makes its test fail (`tools/mutate.sh <ID>` must say KILLED); real Zavala bugs are asserted correctly and wrapped in
  `withKnownIssue("ZB-nnn …")` and listed in the Known bugs table; production seams are minimal and named in the commit message;
  tests never assert the file format. Row IDs are never reused.

## Status by area
| Area | State |
|---|---|
| ED (editing core, P1) | 116 of 116 covered |
| PS (persistence, P1b) | 29 of 30 covered. PS-043 needs a production seam (a way to make a save fail to build its data) |
| ST (settings, P2) | 18 of 24 covered. Open: ST-010 (L3), ST-019 appearance, ST-020 Shortcuts menu, ST-021 (L3), ST-023 (L3), ST-025 animations for scroll-to-row |
| SR, TG, LK, BL, IM, NM, ZM, HS, OQ, LC, PR, EX, SH (P2) | inventory drafted, **all uncovered** (see list below) |
| SY (sync, P3) | 45 rows, inventory only; low priority |

Latest full runs (2026-10-14, Mac Catalyst): L2 84 tests pass with 12 known issues; L1 182 tests pass (last full run after the
persistence work). Known issues are the ZB bugs wrapped in `withKnownIssue`, plus ED-074 (ZB-007), which is intermittent by design.

## Recommended next order (agreed in conversation, not yet started)
1. Export (EX, 12 rows, L1). 2. Search/replace (SR, 11, L1; SR-009/010/011 look like bugs). 3. Tags (TG), numbering (NM), zoom (ZM), history (HS).
4. Backlinks (BL), links (LK), images (IM). 5. Lock (LC), Open Quickly (OQ), print (PR), share (SH), mostly UI-level.
6. Sync merge rules (SY-040s) last. For each area: read the code first, say which rows need a production change, then write tests.

## Commits since the last pushed work (all local, oldest first)
8b8887f4 persistence plan + PS-001..003/020/021/026 · e4fa5336 damaged data (ZB-013, 014) · 54185952 locked outlines · 4c10df4e changes from elsewhere ·
8faebd53 reopening · 33112866 edits kept · cdaeebc8 iCloud wording correction · d36758a5 settings defaults + the `AppDefaults.syncedStore` seam ·
d2c14a69 fonts (ZB-015, 016) · d4313486 editor effects · 4503be60 scroll mode, animations, delete-completed dialog.

## GitHub state
- Fork: `roberte3/Zavala`. PR #336 (test infrastructure) merged upstream 2026-10-12.
- Pushed to the fork, **PRs not opened**: `tests-2-model-behaviors` (L1), `tests-3-editor-behaviors` (L2), `tests-4-catalog-and-tools` (catalog, mutation patches, scripts).
  They were cut before the persistence and settings work. Opening them is the user's call; each lands after the previous merges. `../pr-worktree` is a worktree on `tests-4-catalog-and-tools`.
- A future PR must carry the SPEC persistence update and the persistence/settings tests, including the production seam in `Zavala/AppDefaults.swift`
  (`syncedStore`: iCloud-synced settings go through a protocol that the test host points at throwaway defaults; app behavior unchanged).
- Upstream `main` was `894d169c` when ZB-013..016 were checked (2026-10-13).

## Bugs
**Status 2026-10-14: ZB-001..012 are all fixed upstream** (issues #329–#335, #337–#341 closed 2026-10-13/14; fixing commits are in the Known bugs table in BEHAVIORS.md).
`origin/main` was merged into `behavior-suite` (d8b74c37). After the merge 12 rows fail in Mac L1/L2 with "Known issue was not recorded", because their
`withKnownIssue` blocks now pass: ED-019, 020, 035, 056, 059, 075, 076, 117, 134, 171, 174, 252. (ED-074/ZB-007 is intermittent and didn't show; #337 was closed with a regression
test only, 4e87448f.) The follow-up is to take the `withKnownIssue` wrapper off each of those tests and drop "known bug" from the Test cell. Not done yet. iPad and L3 were not re-run after the merge.
Merge notes: SPEC.md, EditorHarness.swift and Package.resolved conflicted with the older copies upstream merged in PR #336; ours were kept. Upstream's new
`ZavalaTests/Editor/JoinRowTests.swift` and `TypingUndoTests.swift` needed `EditorHarness.displayedTopics`, which was added.
Earlier note: ZB-001..012 were filed as (#329–#335, #337–#341). Written up, **not filed**: ZB-013 (unreadable file loads empty and is overwritten), ZB-014 (a failed save forgets the edit),
ZB-015 (fresh install's fonts differ from defaults, so Restore Defaults is enabled), ZB-016 (two font fields share a display order).
Write-ups are in `planning/bug-reports/zb-writeups/` (snapshot; the working copies are in `../zb-writeups/`). One quirk, PS-051 (last writer wins when another device changes the file), and the
Code-formatting font question (#328) are open design questions for the maintainer.

## How to run things
```
export DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer
xcodebuild test -project Zavala.xcodeproj -scheme VinOutlineKitTests|ZavalaTests \
  -destination 'platform=macOS,variant=Mac Catalyst' -derivedDataPath /private/tmp/claude-501/main-dd CODE_SIGNING_ALLOWED=NO [-only-testing:ZavalaTests/<Suite>]
tools/mutate.sh ST-004 …          # KILLED is good; SURVIVED = weak test; BROKEN = patch or row mapping wrong
tools/behavior-report.sh          # default layers on Mac and iPad; --with-l3 adds the UI tests
```
Never `swift test` (it fails compiling a dependency); use xcodebuild with the project scheme. `-only-testing:` takes a suite name; a wrong one runs zero tests and still says "passed".

## Technique notes worth remembering
- L1 helpers: `reopen`, `dropFromMemory`, `savedContents(of:)`, `restart(accountManager)`, lock/external-change helpers in `VinOutlineKitTests/Support/VOKTestCase+*.swift`.
- L2: `EditorHarness.open(dsl)`, `rowCell(_:)`, `resizeWindow(width:)`, `waitUntil`; alerts are tapped by running the `UIAlertAction` handler via KVC (`SettingsEditorEffectBehaviors.tap`).
  `SettingsFixture.freshInstall()` resets settings between tests.
- Mutation patches must change a path the test actually reaches; check both halves of a multi-part test (ST-018 was checked by hand for the indent half).
- Settings that sync through iCloud's key-value store don't work in an unsigned test build and would touch real settings in a signed one; that is why `syncedStore` exists.
