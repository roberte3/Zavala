# Handoff: where the behavior suite stands (updated 2026-12-01; last full suite work 2026-10-15)

Read this first when resuming. Then `SPEC.md` (rules), `tasks/plan.md` (task status), `planning/behaviors/BEHAVIORS.md`
(per-behavior status), and `planning/behaviors/HARNESS-NOTES.md` (harness lessons). The next steps, folded in from the
old `next-steps-plan.md` (Nov 11), are under "Next steps" below.

## Where things stand (2026-12-01)
- **`behavior-suite` is at `9c245c0b`**, a merge of `behavior-suite-export` (`7026b482`). Export is now fully contained
  in `behavior-suite`, so it is a superseded copy. The merge had no conflicts. It was committed on a **red iPad report**,
  on the user's explicit go-ahead.
- **Dec 1 report** (`tools/behavior-report.sh`, L1 and L2, Mac and iPad, on the merge's content): **Mac all green.**
  **iPad: 10 failing tests**, all already recorded as open: ED-252, the six upstream `TypingUndoTests` ("Typing then …"),
  PS-050, PS-051 and PS-052 (all ten fixed 2026-12-04, below). ST-004 and ST-012 pass on iPad. The merge added no new failures.
  (The commit message says "11". That is a miscount: the report lists 10 failing tests.)
- **Resolved 2026-12-04: PS-050, PS-051 and PS-052 on iPad.** They failed only in the full run, never alone, because earlier tests left their file presenters registered: 368 at the moment PS-050 started (124 `RowsFile`, 124 `ImagesFile`, 120 `AccountFile`), and the iPad simulator stops delivering "this file changed" notices to a new presenter somewhere between about 120 and 450 (the Mac coped with 614). Not parallelism: a serial run failed too. `deleteLocalAccount()` removes the account's folder but never suspends its account file or its outlines' files, so every test leaked about three. `VOKTestCase.deleteAccountManager` now removes the presenters under that test's own folder first. iPad L1 passes in full, in about 25 seconds instead of 65, and the three mutations are still killed. **The iPad baseline is now zero failures: the full report is all green on Mac and iPad.** The same gap was in the app: `AccountManager.deleteLocalAccount()` and `deleteCloudKitAccount()` never suspended the account file or its open outlines' files. **Fixed 2026-12-05** (9 lines in `AccountManager.swift`, a production change; PS-060, red before and green after, mutation killed; written up as **ZB-031**, fixed in the fork only). Also written up as **ZB-030**: `updateSharedDatabaseChangeToken(nil)` does nothing (harmless; SY-006).
- **Resolved 2026-12-04: the iPad typing-undo failures were a harness artifact, not an app regression.** ED-252 and the six `TypingUndoTests` pass on iPad now, and the iPad baseline is **PS-050, PS-051 and PS-052 only**. Cause: the editor's undo manager was still grouping by event during the harness's simulated key presses (the setting `open` turns off does not stay off), so the harness's own group sat on top of an implicit one. That implicit group appeared on every press on iPad and only on some on the Mac, leaving the editor one level deeper than upstream's fix (`saveTextAsSeparateUndoStep`, which closes one level) expects. `EditorHarness.event` now turns it off for each press and restores it afterwards (turning it off for good crashed LK-004: "must begin a group before registering undo"). With the upstream fix removed, all seven tests fail on both platforms, so they still test it. Not checked: a real iPad or a real event loop (L3 is Mac-only); the simulated press is the only evidence the app behaves on iPad.
- **Pushed to the fork on 2026-12-01:** `main` (fast-forward to `8573d2ad`; the fork had been 19 commits behind upstream),
  `behavior-suite` (`003fa5a9..9c245c0b`), and new branches `behavior-suite-export` and `first-attempt`. No PRs opened.
- **Pushed to the fork on 2026-12-04 (asked for):** `behavior-suite` (`08d8cad9..e640ae09`, 14 commits: print, share, numbering, search, settings, PS-043, sync, the container seam, the harness and presenter fixes) and a new branch `bug-reports-found-by-suite` (`b8930df8`, one commit: `planning/bug-reports/bugs-found-by-suite/`, one file per bug with its status). Nothing went to `origin` (upstream), `main` was not touched, and no PRs were opened. The earlier "Uncommitted" entries below are now all committed; only `tasks/todo.md` is not.
- **Uncommitted (2026-12-04, group A):** `PrintBehaviors.swift`, `OutputAvailabilityBehaviors.swift`, five mutation patches (PR-001..003, SH-002, EX-010), their BEHAVIORS rows, and a fix to `tools/behavior-common.sh` (`run_tests` maps the SF Symbol status marks Xcode 27.2 prints for Mac Catalyst back to ✔ ✘ ━ ◇ ↳; before it, `mutate.sh` and the report's parsing could not read Mac logs). New tests pass on Mac and iPad and all five mutations are KILLED; the full report was **not** re-run.
- **2026-12-04, group F: sync** (committed): receive and merge rows (`18db00cc`), then, on a branch that was fast-forwarded into `behavior-suite` (`0fda90f9`), **two small production changes**: `CloudKitManager.containerProvider` (a static hook; default builds the same container as before; a test returns nil so a manager can exist with no `CKContainer`, which traps in a host without an iCloud entitlement; with nil the work task never starts and the functions that need the container return early; `2f794df2`) and `loadDocumentsAndStageModifications` made `internal` (`64f31a03`). Together about 20 lines in `CloudKitManager.swift` and `CloudKitOutlineZone.swift`. They are the only production changes in `behavior-suite` besides the earlier lock and Spotlight seams. A fork that replaces CloudKit can drop them with the sync tests. **ZB-028** (the three-way text merge scrambles text) and **ZB-029** (tied row order differs between devices) are written up in `planning/bug-reports/zb-writeups/`, unfiled. The branch they were built on (`option1-container-seam`) and its worktree were removed after the fast-forward; nothing was lost. Mac L1 272 / L2 136 green; iPad shows only the ten known failures. One iPad report once flagged LK-006 as started but never finished: it had passed, and stray output had split its "started" line, so the report's name matching missed it; a re-run was clean.
- **2026-12-04, group E** (PS-043; uncommitted until asked): `PersistenceDamageBehaviors/ps043()`, mutation patch PS-043 (KILLED; it makes a failed encryption write the plain rows, which the test's control catches). Asserts ZB-014 (updated: now "Affects PS-042, PS-043", and its write-up no longer says the second path can't be tested).
- **2026-12-04, group D** (settings; uncommitted until asked): ST-019, ST-020, ST-025, three mutation patches (KILLED), new row ST-026 (uncovered), **ZB-027** (scrolling to a search result ignores Disable Animations; known bug, write-up in `planning/bug-reports/zb-writeups/`, unfiled). ST-020 uses `RecordingMenuBuilder`, a fake `UIMenuBuilder` in `SettingsWindowBehaviors.swift` that must list every requirement of the SDK's protocol (the iOS 26 ones included), so an SDK update that adds one breaks the build of `ZavalaTests` until it gets a stub.
- **2026-12-04, groups B and C** (numbering, then search and lock): NM-002/003/005 (`NumberingEditorBehaviors.swift`) and SR-011/015 (`SearchEditorBehaviors.swift`), five mutation patches, all KILLED. SR-011 and SR-015 each found a real bug, asserted correctly inside `withKnownIssue`: **ZB-025** (Find is offered, and counts matches, while a locked outline shows its locked screen) and **ZB-026** (match highlights stay after the search ends). Both are in the Known bugs table and written up in `planning/bug-reports/zb-writeups/`, unfiled.
- **Uncommitted:** `Zavala/tasks/todo.md` (now including the closed Open Quickly shortcut item).
  It was stashed for the merge and restored.
- The 2026-10-15 sections below still hold for the test history, seams, and harness lessons. Their numbers are from
  that date.

## What happened on 2026-10-15 (this session)
- **Lock (LC) is finished**: LC-001, 002, 003, 005, 006 and 009 were added to the four already covered. Four of their
  sentences were wrong and are corrected; see the Lock section.
- **Two production seams were added**, both named below: `DocumentIndexer.searchableIndex` (`68ad74f1`) and
  `LockSessionManager.now` (`3b6c8ecb`). The first also stopped the whole suite writing into the user's real
  Spotlight index, which it had been doing all along.
- **OQ-003** covered, leaving Open Quickly at 3 of 4 (OQ-004 stays blocked).
- **A private iPad simulator** now exists for this session's runs, and the keyboard poisoning recurred once and was
  investigated but not solved. Both are written up below; read them before trusting or distrusting an iPad run.
- Next: print (PR) and share (SH).

## What this is
A behavior test suite for Zavala (upstream `vincode-io/Zavala`), to act as a safety net for the user's
Embark-on-Mac fork. Work is on local branches in `/Users/roberte3/Developer/Zavala-opensource/Zavala`. `behavior-suite` is the base. The export work (EX, SR, TG, NM, ZM) was merged into `behavior-suite` on 2026-12-01 (`9c245c0b`); HS, LK, BL, IM, the iPad settings fixes, all of lock (LC) and OQ-003 were on the export branch before that.
`/Users/roberte3/Developer/Zavala-opensource/export-worktree` is a worktree on `behavior-suite-export`.
The upstream maintainer asked the user to fork and send pull requests.

## Standing rules (from the user)
- **Push to GitHub only when asked.** The user asked on 2026-12-01 for the pushes listed under "Where things stand".
  `behavior-suite` has no upstream tracking branch; its fork copy is `roberte3/Zavala`.
- **Do not file issues or open PRs** unless asked. Bugs ZB-013..027 are written up but unfiled.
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
| PS (persistence, P1b) | **30 of 30 covered.** PS-043 needed no seam after all: a key of the wrong size (`SymmetricKey(data: 3 bytes)`) makes AES-GCM throw, so the test locks an outline and swaps in the bad key. It shares known bug ZB-014 with PS-042 |
| ST (settings, P2) | 23 of 26 covered (ST-010 and ST-023 are L3 flows; ST-019, ST-020 L2 in `SettingsWindowBehaviors.swift`; ST-025 in `SettingsEditorEffectBehaviors.swift`, known bug ZB-027). Open: ST-021 (L3, blocked: needs a seam) and ST-026 (new: title and row-note resizing, and row insert/delete/move, are not animated with Disable Animations on; not yet observable) |
| EX (export) | 11 of 14 covered (EX-001..007, 010..013; EX-010 L2 in `OutputAvailabilityBehaviors.swift`). Open: EX-008, EX-009, EX-014 (all blocked on system dialogs) |
| SR (search/replace) | **17 of 17 covered** (SR-016, SR-017 are L3 flows; SR-011, SR-015 L2 in `SearchEditorBehaviors.swift`, both with a known bug: ZB-025, ZB-026) |
| TG (tags) | 14 of 14 covered (TG-011, TG-014 are L3 flows) |
| NM (numbering) | **9 of 9 covered** (NM-001, 004, 006..009 L1; NM-002, 003, 005 L2 in `NumberingEditorBehaviors.swift`, which reads each row cell's number label) |
| ZM (text zoom) | 4 of 4 covered (L2) |
| HS (history) | 7 of 7 covered (L2 in `HistoryBehaviors.swift`, each test builds its own main window with `MainWindowHarness`, in `ZavalaTests/Support/`, which the lock tests share). HS-006 hands the window's saved state (`stateRestorationActivity.userInfo`, round-tripped through a property list) to a second window via `handle(_:)`; that macOS returns it at relaunch is not tested (the test host clears its settings) |
| LK (links) | 8 of 9 covered (LK-001, 002, 004, 009 L2 in `LinkEditorBehaviors.swift`; LK-005, 006, 007 L1 in `LinkBehaviors.swift`; LK-008 L3). LK-003 blocked (zavala:// clicks go to the installed app) |
| BL (backlinks) | 4 of 5 covered (BL-001, 004, 005 L1 in `LinkBehaviors.swift`; BL-002 L2). BL-003 blocked like LK-003. BL-002's row said "under its tags"; the section is below the rows, row corrected |
| IM (images) | 8 of 8 covered (IM-005, 007, 008 L1 in `ImageBehaviors.swift`; IM-001..004 L2 in `ImageEditorBehaviors.swift`; IM-006 L3). IM-001 starts where the system picker's result does; IM-004 undoes through the editor's undo manager, not the Cmd-Z key |
| OQ (Open Quickly) | 3 of 4 covered: OQ-001/002 (L3 flows) and OQ-003 (L2, `OpenQuicklyBehaviors.swift`). OQ-004 blocked (the Mac shortcut always opens the one-field sheet) |
| LC (lock) | **10 of 10 covered**, all L2 in `LockBehaviors.swift` |
| PR (print) | 3 of 4 covered (PR-001, 002 L1 in `PrintBehaviors.swift`; PR-003 L2). PR-004 blocked (print panel) |
| SH (share) | 1 of 4 covered (SH-002 L2). SH-001, 003, 004 blocked (system share sheet) |
| Still uncovered | ST-026 and the blocked sync rows. Print, share, EX-010, numbering, search and settings (group D) are done (2026-12-04) |
| SY (sync, P3) | **22 of 46 covered**: SY-060 is L2 (`SyncEditorBehaviors.swift`, an iCloud-type account in its own `AccountManager`, so the test host's accounts are untouched; `EditorHarness.open(_:in:)` takes the account); the rest L1: receive (`SyncReceiveBehaviors.swift`: SY-030..035, 037, 038), merge (`SyncMergeBehaviors.swift`: SY-040..045), send (`SyncSendBehaviors.swift`: SY-005, 006, 020, 022..024, 027). Two ways to build an iCloud account in a test: no manager (`makeCloudKitOutline`, hand-built CKRecords through `CloudKitOutlineZoneDelegate`) and with a manager (`makeManagedCloudKitOutline`, which sets `CloudKitManager.containerProvider = { nil }`, so edits queue to disk and nothing is sent). Known bugs ZB-028, ZB-029. Uncovered: SY-021 (a batch isn't observable), SY-026 and SY-039 (need the network), SY-036 (a test can't forge a change tag), and every row that really sends or fetches (SY-001..004, 007, 010..016, 025, 050..056) |

Runs from 2026-10-15 (after OQ-003, on `behavior-suite-export` @ fa7057e3; the Dec 1 run is under "Where things stand"). L3 was **not** re-run (it needs the Mac to itself); the last L3 run was green. The iPad numbers below are from the private simulator, which measured the same as the shared one.
- **Mac L1**: 248 tests, all pass, 18 known issues. **Mac L2**: 125 tests, all pass, 2 known issues.
- **iPad L1**: 248 tests, 22 issues (18 of them known) — PS-050, PS-051 and PS-052, the documented timeouts. Which of the three trip varies by run, and they pass when run alone.
- **iPad L2**: 125 tests, 15 issues (2 known) — ED-252 and upstream's six `TypingUndoTests` (the iPad-only undo problem under Bugs).
- **ST-005** flaked in one of the day's six runs and passed in the other five — as expected of a flake (see below).
- The first attempt at the report couldn't run anything on iPad at all, because the user had just upgraded macOS and installed a new Xcode beta: the CoreSimulator service still running was the old Xcode's (`Framework version (1174.20) does not match existing job version (1166)`), and one later run died on `xcrun: error: unable to find utility "simctl"`. Any `xcrun simctl` call replaces the stale job and repairs it. After an Xcode or OS upgrade, run one `xcrun simctl list devices` before the suite. A "build failed or tests didn't run" line from `behavior-report.sh` is worth reading the log for before believing the suite is broken.
- **The iPad keyboard poisoning came back once on 2026-10-15, and is still unexplained.** One full report had iPad L2
  at 93 issues instead of the usual 15; Mac was clean. The failures were the documented kind (`focusedTextView`,
  "No row text has keyboard focus") and **started at IM-001, immediately after the History suite** — the suite whose
  HS-004 caused this before (HARNESS-NOTES section on the iPad L2 trap; the `goBackward(_, to: 9)` fix made it rarer,
  not impossible). It did not reproduce: the identical run straight afterwards gave 15 issues, and so did the same run
  with the new Open Quickly suite skipped, which is how OQ-003 was cleared of causing it. Four other full reports the
  same day were at 15–16. **If a run comes back with dozens of iPad L2 focus failures, repeat the run before believing
  it**, and look at which suite ran just before the first failure. The other candidate is contention with another
  session over the shared simulator, which is why a private one now exists — see "Sharing the Mac with other
  sessions" below for how to tell the two apart next time.
- **ST-005 is a pre-existing iPad flake (spotted 2026-10-14), not caused by this work.** It failed 2 of 3 runs of its own suite with today's file *and* 2 of 3 with the file as it was before the ST-004 fix (checked out from `2022481f^` for the comparison), so the rewrite didn't cause it. The failing assertion is `on.moved && on.animated`: with animations on, the centering scroll is expected to animate, and the 600 ms watch on `collectionView.layer.animationKeys()` often sees nothing on iPad. It probably needs the same keyboard-aware treatment ST-004 got. Not fixed; nothing is wrapped in `withKnownIssue` for it, because it is a test-timing problem, not a Zavala bug.

### The iPad ST-004 and ST-012 fixes (2026-10-14)
Both were wrong expectations in the tests; **upstream's code is correct on both platforms.** Measured, not inferred: with the cursor walked down the outline by arrow key, Typewriter puts the typing line at exactly the middle of the uncovered editor on every step (iPad: on-screen midY 158.0 of 316, offsets 84.5 → 170 → 255.5 → 341 → 426.5 → 512 → 597.5).
- ST-012 hardcoded the Mac font sizes (its comment said the tests only ran on the Mac). `OutlineFontDefaults.defaults` ships smaller sizes on Mac than on iOS, so the test now reads the expectation from the same `#if targetEnvironment(macCatalyst) || canImport(AppKit)`.
- ST-004 assumed there is no software keyboard. On iPad one appears when a row takes focus (384 pt of a 700 pt editor), so the rows the test called "low but visible" were under it and Normal was right to scroll, and the editor centers the typing line in the uncovered part while the test measured against the whole view (~190 pt out against a 30 pt tolerance). The test now tracks the keyboard height and measures against `visibleSize.height - keyboardHeight`, asserts Normal leaves the offset unchanged rather than at 0, and no longer sets `contentOffset` by hand (on iPad that fought the keyboard's own scrolling). It also now checks the cursor is actually visible in the Normal case. Mutation checks still say KILLED for both rows; both pass on Mac and iPad. Lessons are in HARNESS-NOTES.md section 10.

### Lock (LC), 2026-10-14 and 10-15 — complete
Read the lock code first, as agreed. It is `Zavala/LockSessionManager.swift` (session state and `authenticate()`),
`Zavala/LockKeyManager.swift` (one AES key per outline in the **iCloud** keychain, `kSecAttrSynchronizable: true`),
and the `addLock`/`removeLock`/`lockNow` commands in `MainCoordinator.swift:385-455`. `Outline.isLocked` is a plain
persisted flag; encryption hangs off `Outline.encryptionService`.

**Probed from the test host** (read-only; `evaluatePolicy` was never called, since it would have put a real Touch ID
prompt on the user's screen):

| | Mac Catalyst | iPad simulator |
|---|---|---|
| keychain read | works (`-25300`, item not found) | **fails: `-34018`, missing entitlement** |
| `canEvaluatePolicy(.deviceOwnerAuthentication)` | `true` (biometry 1) | `true` (biometry 2) |

So authentication always reaches a real system dialog, and the keychain is either unreachable (iPad) or would write
real synchronizable items into the developer's iCloud keychain (Mac). Hence the two seams in `1813cb1d`
(`LockSessionManager.authenticator`, `LockKeyManager.keyStore`), both defaulting to the real thing and to a safe
implementation under `TestHost.isActive`. No seam was needed for encryption: `Outline.encryptionServiceProvider`
already exists and L1's `TestLockKeys` already uses it.

**Covered** (`86019cfa`, `fd37f58d`, `6a2ee943`, `8a5b3c37`, `ebee56a0`): all ten rows. Four row sentences turned out
to be wrong and three rows were mis-layered or mis-split. Every correction is in BEHAVIORS.md, with the mismatches
under quirks:
- **LC-001** said a locked outline's content is hidden until unlocked. Add Lock ends with `markUnlocked`, so it opens
  the lock session it just created: what it locks stays readable until something closes that session.
- **LC-003** said opening a locked outline asks for authentication. It doesn't — it puts `EditorLockedOutlineView` in
  place of the rows, and that screen's Unlock button is what asks. The test proves it by installing an allowing
  authenticator *before* opening and finding the prompt count still zero.
- **LC-004** read as "lock everything now", but Lock Now passes `selectedOutlines`, so it re-locks only the selected
  outlines. The automatic paths (device lock, background timeout) do close every session.
- **LC-006** said Share is unavailable while locked. Manage Sharing is; Share is validated on the editor alone, so an
  outline that was just locked is still offered for sharing, although Add Lock refuses one that is already shared.
- **LC-008**: the main window and a separate editor window disagree. `MainSplitViewController` offers Remove Lock for
  any locked outline; `EditorContainerViewController` also requires the lock session to be open. Both authenticate
  afterwards, so nothing unsafe follows. Both are asserted.
- **LC-002** was listed as L1, but indexing lives in `DocumentIndexer` in the app target, not VinOutlineKit. Now L2,
  and its **(?)** is gone: the code does what the sentence says in both directions.
- **LC-007** was listed as L1, but the filtering lives in the app's AppIntents. Now L2.
- **LC-005** was split: the device-lock half became **LC-010**. LC-005 keeps the background timeout, and took the
  clock seam described below.

**Techniques worth keeping:**
- The Unlock button can't be pressed from a unit test (`EditorLockedOutlineView.authenticate()` is private SwiftUI
  state), so LC-003 calls `LockSessionManager.unlockOutline`, which is the only thing that button does, and LC-009
  asserts a refused unlock on the thrown error rather than on the message the view shows. Add Lock and Remove Lock
  failures are read from the real `UIAlertController` on `split.presentedViewController`.
- Two "locked" screens are easy to confuse: `showLockedView` (the SwiftUI screen with the Unlock button) and
  `showLockedContentScreen` (the privacy overlay for backgrounding). Content-hiding rows read `isShowingLockedView`.
- `isCollaborating` is only `cloudKitShareRecord != nil`, and that property is public and settable: a `CKShare`
  built in the test makes an outline count as shared, so LC-006 needed no CloudKit and no seam.

**LC-005 needed a clock seam** (`3b6c8ecb`, a production change): `LockSessionManager.now`, what the background timeout is measured
against, so a test moves the clock instead of waiting the real 8 minutes (3 on iPad). In the same file,
`backgroundTimeoutInterval` and the two notification handlers stop being private — the test reads the interval rather
than repeating it (the ST-012 mistake) and calls the handlers directly, because posting the real `UIApplication`
background notifications would also reach `AppDelegate`, which suspends the account manager and so every account file
and open document.
`LockFixture` now answers a prompt three ways: `allowAuthentication()`, `refuseAuthentication()` (a failed match,
`LockError.authenticationFailed`) and `cancelAuthentication()` (the Cancel button, `LAError(.userCancel)`); each
returns the `ScriptedAuthenticator` so a test can count prompts. A refusing one is still the test host's default.
`MainWindowHarness.lockBadge(_:)` reads the lock symbol the documents list draws beside a title.

**Fixed 2026-10-15 (`68ad74f1`, a production change):** `DocumentIndexer.updateIndex`/`removeIndex` used to write to
the real `CSSearchableIndex.default()` under the test host as well. `TestHost`'s comment says indexing is skipped, but
only the notification-driven `DocumentIndexer` instance was, so the whole suite had been leaving items in the user's
Spotlight index for documents it then deleted. `DocumentIndexer.searchableIndex` is now a seam defaulting to the real
index, with `InMemorySearchableIndex` installed by `AppDelegate` under `TestHost.isActive` — not at the property like
the other seams, because `Shared/DocumentIndexer.swift` is compiled into the Spotlight and Share extensions and
`TestHost` is app-only. LC-002 reads that in-memory index.

## L3 (UI tests, `ZavalaUITests`)
`UIFlows.swift` (10 tests) and `Support/SmokeApp+Screens.swift` are new: ST-010, ST-023, LK-008, OQ-001, OQ-002, TG-011, TG-014, IM-006, SR-016, SR-017. Each has a mutation patch (killed 2026-10-14; second halves checked for ST-010, ST-023, LK-008, OQ-002, TG-011, TG-014, IM-006).
**12 L3 rows are blocked** (reason is in the Test column of each row): ST-021 and HS-006 (the test app clears its settings at every launch, so a relaunch can't show saved state: needs a seam in `TestHost`); LK-003 and BL-003 (**a link click goes through macOS, which hands `zavala://` links to `/Applications/Zavala.app`, not the test build, so these must not be tried without a seam; probing them sent a few random test URLs to the user's installed Zavala**); OQ-004 (a different Mac window); PR-004, EX-008, EX-009, EX-014, SH-001, SH-003, SH-004 (system print, file, and share dialogs).
Finding from L3: Restore Defaults is enabled on a fresh install (ZB-015) in the real app too. Replace in the find bar replaces the second match first (UIKit moves the current match when focus leaves the find field), so SR-016 doesn't assert the order.
How the UI is reached: Settings is a SwiftUI form; scroll `settings.collectionViews.firstMatch` with `scroll(byDeltaX:deltaY:)` (the rest is only in the tree while visible). Alerts are `sheets` with buttons found by `title`. A sidebar tag expands with a click at the left end of its row. Open Quickly on Mac is a one-field sheet (`textFields["Open Quickly"]`). The find bar's fields are `find.searchField` and `find.replaceField`.

## Recommended next order (agreed in conversation)
Done: export, search/replace, tags, numbering, zoom, history (HS), backlinks (BL), links (LK), images (IM), lock (LC, complete).
Next: print (PR) and share (SH), mostly UI-level. Of those, PR-004, SH-001, SH-003 and SH-004 are already blocked on
system dialogs, so what is left is PR-001..003 and SH-002. Sync merge rules (SY-040s) last. For each area: read the code first, say which rows need a production change, then write tests.

## Next steps (folded from `next-steps-plan.md`, updated 2026-12-01)

**Done since the Nov 11 plan**
- Shift-Cmd-O checked by hand: it fails in the release build on this Mac too, so the cause is probably this machine.
  Still to do: run OQ-001 and OQ-002 on the laptop.
- The export-branch merge is done and pushed (`9c245c0b`). The unpushed-work check is done.
- ST-004 and ST-012 are fixed on iPad and pass in the Dec 1 run.
- LC (lock) is complete.

**Now, in order**
1. ~~Decide the iPad typing-undo failures~~ Resolved 2026-12-04: a harness artifact (see "Where things stand"). Optional: confirm on a real event loop with a UI test on the iPad simulator.
2. **Run OQ-001 and OQ-002 on the laptop** (see above).
3. ~~Fix PS-050, PS-051, PS-052 on iPad~~ Resolved 2026-12-04: leaked file presenters (see "Where things stand").
4. **Decide on filing ZB-013 to ZB-027.** Unfiled. ZB-018 (Replace All corrupts a row with two matches; a shorter
   replacement ends the app) is the most serious. Ask before filing.
5. **Commit or drop `Zavala/tasks/todo.md`** on `behavior-suite`.

**Next coverage**
- (PR-001..003, SH-002 and EX-010 done 2026-12-04; the rest of print, share and export are blocked on system dialogs.) NM-002/003/005, SR-011/015 and ST-019/020/025 done 2026-12-04. Next:
  ST-026 (needs a way to observe the non-animation first). PS-043 done 2026-12-04, no seam needed.
- SY (sync, 45 rows): inventory only, last. It needs a seam around `CKContainer` first.

**Later (not blocking)**
- ED-210 on iPad: no cursor after Group Rows from row-selection mode. Could be real iPad behavior or a harness artifact.
  The four steps are in `tasks/plan.md`, "Outstanding".
- ST-005 on iPad: an animation-timing flake. Not fixed; see the note above.
- The blocked L3 rows (LK-003, BL-003, ST-021, HS-006, OQ-004, and the system dialogs). Don't try them without a seam.

**Rules**
- L3 types real keys. Leave the Mac alone while it runs, and get a go-ahead for each run.
- Never run two test jobs at once on the same Mac, and don't run the report while another run uses the same derived data.
- Don't push, file bugs, or open PRs without asking. (The Dec 1 pushes were asked for.)
- Commit only your own paths. Never commit on a red report, unless the user explicitly says to, as on Dec 1.

**Commands**
```sh
cd /Users/roberte3/Developer/Zavala-opensource/Zavala
export DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer
tools/behavior-report.sh                    # L1 and L2, Mac and iPad
tools/behavior-report.sh --mac --with-l3    # adds L3 (Mac only, types real keys: Mac must be left alone)
```

## Commits on `behavior-suite-export` (oldest first)
e7b97a91 export (EX-001..007, 011..013, NM-004; ZB-017) · d3c3bba4 search and replace (SR-001..010, 012..014; ZB-018..021) · f785051b tags (TG-001..010, 012, 013; ZB-022) ·
d6cbe8d9 numbering (NM-001, 006..009) · 6ec46ffd text zoom (ZM-001..004) · the L3 flows · 8c1d0cd5 unwrap ZB-001..012 · 3db755c1 history (HS-001..005, 007) ·
58d26ef8 HS-006 · e19bdb66 links, backlinks and images (LK, BL, IM) · 2022481f the iPad fixes for ST-004 and ST-012 ·
d4ed7f1b the catalog/handoff/notes for those · 1813cb1d **the two lock seams (a production change)** · 86019cfa lock tests (LC-004, 007, 008, 010) ·
922972b7 the handoff and HARNESS-NOTES section 11 ·
603a85ee a handoff correction · fd37f58d lock tests (LC-001, 003, 009) · 20730004, e3e5d8b9 handoffs ·
68ad74f1 **the Spotlight index seam (a production change)** · 6a2ee943 LC-002 · 6b8d8567 a handoff ·
8a5b3c37 LC-006 · 2174862b a handoff · 3b6c8ecb **the clock seam (a production change)** · ebee56a0 LC-005 · 2e32844a a handoff ·
fa7057e3 OQ-003 · b7f7cbd8 a handoff · 845c90ba the private simulator · this handoff.
Of these, 1813cb1d, 68ad74f1 and 3b6c8ecb changed production code; everything else is tests and planning. Earlier commits are on `behavior-suite`; see `git log`.

## GitHub state
- Fork: `roberte3/Zavala`. PR #336 (test infrastructure) merged upstream 2026-10-12.
- Pushed to the fork on 2026-12-01: `main`, `behavior-suite`, `behavior-suite-export`, `first-attempt` (see "Where things stand").
- Pushed to the fork earlier, **PRs not opened**: `tests-2-model-behaviors` (L1), `tests-3-editor-behaviors` (L2), `tests-4-catalog-and-tools` (catalog, mutation patches, scripts).
  They were cut before the persistence and settings work. Opening them is the user's call; each lands after the previous merges. `../pr-worktree` is a worktree on `tests-4-catalog-and-tools`.
- A future PR must carry the SPEC persistence update and the persistence/settings tests, including the production seam in `Zavala/AppDefaults.swift`
  (`syncedStore`: iCloud-synced settings go through a protocol that the test host points at throwaway defaults; app behavior unchanged),
  and now four more, app behavior unchanged throughout: `LockSessionManager.authenticator`,
  `LockKeyManager.keyStore`, `DocumentIndexer.searchableIndex` and `LockSessionManager.now`. **Five seams in all.**
  `LockSessionManager` also has three things that stop being private for the tests (`backgroundTimeoutInterval` and
  the two background notification handlers), each with a comment saying why.
- Upstream `main` was `894d169c` when ZB-013..016 were checked (2026-10-13).

## Bugs
**Status 2026-10-14: ZB-001..012 are all fixed upstream** (issues #329–#335, #337–#341 closed 2026-10-13/14; fixing commits are in the Known bugs table in BEHAVIORS.md).
`origin/main` was merged into `behavior-suite` (d8b74c37) and `behavior-suite-export`. The `withKnownIssue` wrappers for ZB-001..012 were then removed
(including ED-074/ZB-007 and the two L3 smoke-flow steps for ZB-012), so those tests assert the correct behavior. Full run afterwards (2026-10-14): **Mac L1, L2 and L3 all green.**
(Resolved 2026-12-04, see "Where things stand".) iPad was not: ED-252 and six of upstream's new `ZavalaTests/Editor/TypingUndoTests.swift` tests failed on iPad only (after Undo the typed text is missing, e.g. expected "Bravo!" got "Bravo";
upstream's fix for #341 is not platform-specific, so either the iPad text view's undo manager behaves differently from `saveTextAsSeparateUndoStep`'s assumption or the harness's simulated typing differs; not investigated).
Also failing on iPad: PS-050/051/052 (time out in the full run, pass alone). ST-004 and ST-012 (Mac-only expectations) were fixed 2026-10-14 and now pass on both platforms. ED-074 was green in one run only; it was intermittent before the fix.
Merge notes: SPEC.md, EditorHarness.swift and Package.resolved conflicted with the older copies upstream merged in PR #336; ours were kept. Upstream's new
`ZavalaTests/Editor/JoinRowTests.swift` and `TypingUndoTests.swift` needed `EditorHarness.displayedTopics`, which was added.
Earlier note: ZB-001..012 were filed as (#329–#335, #337–#341). Written up, **not filed**: ZB-013 (unreadable file loads empty and is overwritten), ZB-014 (a failed save forgets the edit),
ZB-015 (fresh install's fonts differ from defaults, so Restore Defaults is enabled), ZB-016 (two font fields share a display order).
Write-ups are in `planning/bug-reports/zb-writeups/` (snapshot; the working copies are in `../zb-writeups/`). New since the last note, all unfiled (none searched upstream for duplicates): ZB-017 (title not escaped in the Markdown/HTML heading), ZB-018 (Replace All corrupts a row with two matches; a shorter
replacement ends the app, high severity), ZB-019 (search text is a regular expression), ZB-020 (match positions ignore leading spaces), ZB-021 (accented query finds nothing without Ignore Case),
ZB-022 (a tag name empty after trimming is accepted), ZB-023 and ZB-024 (write-ups added in `7042a5cb` on `behavior-suite`; read them in `zb-writeups/`). One quirk, PS-051 (last writer wins when another device changes the file), and the
Code-formatting font question (#328) are open design questions for the maintainer.

## How to run things
```
export DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer
xcodebuild test -project Zavala.xcodeproj -scheme VinOutlineKitTests|ZavalaTests \
  -destination 'platform=macOS,variant=Mac Catalyst' -derivedDataPath /private/tmp/claude-501/main-dd CODE_SIGNING_ALLOWED=NO [-only-testing:ZavalaTests/<Suite>]
tools/mutate.sh ST-004 …          # KILLED is good; SURVIVED = weak test; BROKEN = patch or row mapping wrong
tools/behavior-report.sh          # default layers on Mac and iPad; --with-l3 adds the UI tests
export IPAD_DESTINATION='platform=iOS Simulator,name=Zavala-iPad-a6'   # a private iPad; see "Sharing the Mac" below
```
Never `swift test` (it fails compiling a dependency); use xcodebuild with the project scheme. `-only-testing:` takes a suite name; a wrong one runs zero tests and still says "passed".

## Sharing the Mac with other sessions, and the private iPad simulator

Every session on this Mac uses the same Xcode, the same Mac, and — until 2026-10-15 — the same booted
`iPad Pro 11-inch (M5)` simulator. That has already cost a run once: on 2026-10-09 another session's tests killed this
one's test host (recorded in `tasks/plan.md`). Five Claude sessions were running on 2026-10-15, one of them a second
session on this same project.

**A private iPad simulator now exists for that reason:**

| | |
|---|---|
| Name | `Zavala-iPad-a6` (named for the session that made it, `zavala-opensource-a6`) |
| UDID | `1D2EC4FB-AA3E-47D6-AA07-B6A414308AC8` |
| Made from | `com.apple.CoreSimulator.SimDeviceType.iPad-Pro-11-inch-M5-12GB`, runtime `com.apple.CoreSimulator.SimRuntime.iOS-26-1` — the same device type and runtime as the shared one, so results stay comparable |
| How to use it | `export IPAD_DESTINATION='platform=iOS Simulator,name=Zavala-iPad-a6'` before `tools/behavior-report.sh` or `tools/mutate.sh`. `IPAD_DESTINATION` is an overridable default in `tools/behavior-common.sh` |
| Remove it | `xcrun simctl delete Zavala-iPad-a6`. Making another is three lines; see the device type and runtime above |

**Its baseline, measured 2026-10-15 at `fa7057e3` right after it was made**, identical to the shared device's on the
same commit, which is what makes it a fair substitute:
- **iPad L1**: 248 tests, 22 issues (18 of them known) — PS-050, PS-051, PS-052.
- **iPad L2**: 125 tests, 15 issues (2 known) — ED-252 and upstream's six `TypingUndoTests`.

**This is the reference point for the keyboard poisoning.** If iPad L2 comes back with dozens of `focusedTextView` or
"No row text has keyboard focus" failures **while running on `Zavala-iPad-a6`, with no other session using that
device**, then cross-session contention is ruled out and the cause is inside the app or the tests — go straight to the
suite that ran immediately before the first failure (History, both times it has happened). If it only ever happens on
the shared `iPad Pro 11-inch (M5)`, contention is the better explanation. Either way, record which device the run used:
without that, the two causes are indistinguishable, which is exactly why 2026-10-15's occurrence could not be settled.

Note that a private device takes this session out of the shared pool; it does nothing about other sessions colliding
with each other, and nothing about the single Mac, which L3 and the Mac layers still share.

## Technique notes worth remembering
- L1 link tests change row text through `TextChangedCommand` (`updateRowStrings` is private); a row that holds a picture has U+FFFC in its topic, so `row(titled:)` no longer finds it: keep the `Row` and look it up by id. LK-006 serves a page from an in-process `NWListener` (`TitleServer`, 127.0.0.1) so the title fetch is real without the internet.
- iPad L2 trap: too much editor focus churn in one test poisons the simulator's keyboard for every later test (everything after reports "No row text has keyboard focus"). HS-004 going Back ten times did it; it now jumps with `goBackward(_, to: 9)`. If a new test makes later suites fail on iPad only, bisect with `-skip-testing:` on a full run (partial runs did not reproduce it).
- History tests (L2): build `MainSplitViewController` + `CollectionsViewController` + `DocumentsViewController` + `EditorViewController` in a new window as `SceneDelegate` does, then call `split.startUp()` (it creates the collections data source; without it the app crashes on a nil data source). Open documents with `documentsList.openDocument(doc, animated: true)` like a click: with `animated: false` the split view clears its last pin, which changes how duplicate clicks are handled. Back/Forward are read through `canPerformAction(.goBackwardOne…)` and `editorViewControllerGoBackwardStack`; the recent list through `UIApplication.shared.shortcutItems` (reversed).
- L1 helpers: `reopen`, `dropFromMemory`, `savedContents(of:)`, `restart(accountManager)`, lock/external-change helpers in `VinOutlineKitTests/Support/VOKTestCase+*.swift`.
- L2: `EditorHarness.open(dsl)`, `rowCell(_:)`, `resizeWindow(width:)`, `waitUntil`; alerts are tapped by running the `UIAlertAction` handler via KVC (`SettingsEditorEffectBehaviors.tap`).
  `SettingsFixture.freshInstall()` resets settings between tests.
- Mutation patches must change a path the test actually reaches; check both halves of a multi-part test (ST-018 was checked by hand for the indent half).
- Mutation checks for multi-part tests: one patch per row, plus alternate patches for the other halves (done by hand with a swap of `mutations/<ID>.patch`). A known-bug test needs an assertion outside `withKnownIssue` so a patch can fail it. A weak assertion was found this way (TG-008 read `outline.tags`, which hides dangling tag IDs).
- `mutate.sh` doesn't accept a layer like `L1 / L3`; the Layer cell of a row with a test must be a single layer.
- `mutate.sh` runs one test per row; give each test its own ID (NM-001 was split into NM-001, 008, 009 for this).
- A test that runs several commands without a run-loop turn gets one undo group; don't undo in the middle of such a test (NM-006).
- Settings that sync through iCloud's key-value store don't work in an unsigned test build and would touch real settings in a signed one; that is why `syncedStore` exists.
