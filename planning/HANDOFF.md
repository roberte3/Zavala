# Handoff: where the behavior suite stands (2026-10-14, after the export, search, tags, numbering, and zoom work)

Read this first when resuming. Then `SPEC.md` (rules), `tasks/plan.md` (task status), `planning/behaviors/BEHAVIORS.md`
(per-behavior status), and `planning/behaviors/HARNESS-NOTES.md` (harness lessons).

## What this is
A behavior test suite for Zavala (upstream `vincode-io/Zavala`), to act as a safety net for the user's
Embark-on-Mac fork. Work is on local branches in `/Users/roberte3/Developer/Zavala-opensource/Zavala`. `behavior-suite` is the base. The newest work (EX, SR, TG, NM, ZM)
is on `behavior-suite-export`, in the worktree `/Users/roberte3/Developer/Zavala-opensource/export-worktree` (5 commits on top of `behavior-suite` @ 5e9f8128; not merged back, not pushed).
The upstream maintainer asked the user to fork and send pull requests.

## Standing rules (from the user)
- **Do not push to GitHub** unless asked. `behavior-suite` has no upstream; nothing from the persistence or settings
  work has been pushed.
- **Do not file issues or open PRs** unless asked. Bugs ZB-013..016 and ZB-017..022 are written up but unfiled.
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
| ST (settings, P2) | 23 of 24 covered. Open: ST-010 (L3) |
| EX (export) | 10 of 14 covered (EX-001..007, 011..013). Open: EX-008, EX-009, EX-010, EX-014 |
| SR (search/replace) | 13 of 16 covered. Open: SR-011, SR-015, SR-016 |
| TG (tags) | 12 of 14 covered. Open: TG-011, TG-014 |
| NM (numbering) | 6 of 9 covered (NM-001, 004, 006..009). Open: NM-002, NM-003, NM-005 (L2) |
| ZM (text zoom) | 4 of 4 covered (L2) |
| LK, BL, IM, HS, OQ, LC, PR, SH (P2) | inventory drafted, **all uncovered**. Next in the agreed order: HS, then BL/LK/IM, then LC/OQ/PR/SH |
| SY (sync, P3) | 45 rows, inventory only; low priority |

Latest full runs (2026-10-14, Mac Catalyst, `behavior-suite-export` @ 6ec46ffd): L1 223 tests pass with 24 known issues; L2 88 tests pass with 11 known issues
(ED-074 / ZB-007 is intermittent by design). iPad and L3 have not been run since the settings work; the new EX/SR/TG/NM tests have only run on Mac.

## Recommended next order (agreed in conversation)
Done: export, search/replace, tags, numbering, zoom. Next: history (HS, 7 rows), then backlinks (BL), links (LK), images (IM), then lock (LC), Open Quickly (OQ), print (PR), share (SH),
mostly UI-level. Sync merge rules (SY-040s) last. For each area: read the code first, say which rows need a production change, then write tests.

## Commits on `behavior-suite-export` (oldest first)
e7b97a91 export (EX-001..007, 011..013, NM-004; ZB-017) · d3c3bba4 search and replace (SR-001..010, 012..014; ZB-018..021) · f785051b tags (TG-001..010, 012, 013; ZB-022) ·
d6cbe8d9 numbering (NM-001, 006..009) · 6ec46ffd text zoom (ZM-001..004). None needed a production change. Earlier commits on `behavior-suite` are listed below.

## GitHub state
- Fork: `roberte3/Zavala`. PR #336 (test infrastructure) merged upstream 2026-10-12.
- Pushed to the fork, **PRs not opened**: `tests-2-model-behaviors` (L1), `tests-3-editor-behaviors` (L2), `tests-4-catalog-and-tools` (catalog, mutation patches, scripts).
  They were cut before the persistence and settings work. Opening them is the user's call; each lands after the previous merges. `../pr-worktree` is a worktree on `tests-4-catalog-and-tools`.
- A future PR must carry the SPEC persistence update and the persistence/settings tests, including the production seam in `Zavala/AppDefaults.swift`
  (`syncedStore`: iCloud-synced settings go through a protocol that the test host points at throwaway defaults; app behavior unchanged).
- Upstream `main` was `894d169c` when ZB-013..016 were checked (2026-10-13).

## Bugs
Filed: ZB-001..012 (#329–#335, #337–#341). Written up, **not filed**: ZB-013 (unreadable file loads empty and is overwritten), ZB-014 (a failed save forgets the edit),
ZB-015 (fresh install's fonts differ from defaults, so Restore Defaults is enabled), ZB-016 (two font fields share a display order).
Write-ups are in `planning/bug-reports/zb-writeups/` (snapshot; the working copies are in `../zb-writeups/`). New since the last note, all unfiled (none searched upstream for duplicates): ZB-017 (title not escaped in the Markdown/HTML heading), ZB-018 (Replace All corrupts a row with two matches; a shorter
replacement ends the app, high severity), ZB-019 (search text is a regular expression), ZB-020 (match positions ignore leading spaces), ZB-021 (accented query finds nothing without Ignore Case),
ZB-022 (a tag name empty after trimming is accepted). One quirk, PS-051 (last writer wins when another device changes the file), and the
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
- Mutation checks for multi-part tests: one patch per row, plus alternate patches for the other halves (done by hand with a swap of `mutations/<ID>.patch`). A known-bug test needs an assertion outside `withKnownIssue` so a patch can fail it. A weak assertion was found this way (TG-008 read `outline.tags`, which hides dangling tag IDs).
- `mutate.sh` doesn't accept a layer like `L1 / L3`; the Layer cell of a row with a test must be a single layer.
- `mutate.sh` runs one test per row; give each test its own ID (NM-001 was split into NM-001, 008, 009 for this).
- A test that runs several commands without a run-loop turn gets one undo group; don't undo in the middle of such a test (NM-006).
- Settings that sync through iCloud's key-value store don't work in an unsigned test build and would touch real settings in a signed one; that is why `syncedStore` exists.
