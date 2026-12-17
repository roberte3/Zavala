# Test suite speed-up

Measured 2026-12-17 on branch `tree-view-129`, Mac Catalyst destination, using the derived data in `build/behavior-dd`.
Command per layer (see `tools/behavior-common.sh`):

```
DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer \
xcodebuild test -project Zavala.xcodeproj -scheme <VinOutlineKitTests|ZavalaTests> \
  -destination 'platform=macOS,variant=Mac Catalyst' -derivedDataPath build/behavior-dd CODE_SIGNING_ALLOWED=NO
```

## Baseline

| Layer | Tests | Test time | Wall time (incl. build) |
|---|---|---|---|
| L1 VinOutlineKitTests | 282 in 71 suites | 20.9s | 34s |
| L2 ZavalaTests | 149 in 35 suites | 129s | 137s |
| L3 ZavalaUITests | not measured | | needs signed builds |

The per-test times in the log sum to about 258s for L2 against 129s wall, so suites overlap a little, but everything
touching UIKit runs on the main actor, so more parallelism will not help.

## L2: where the time goes

Slowest suites: Settings effect on an open editor 14.4s, Links 9.8s, Title and tags 9.4s, Creating rows 8.5s,
Keyboard navigation 7.9s, Deleting rows 7.3s, Split and join 7.2s, Typing undo 6.3s, Text zoom 5.7s.
No single test dominates; the cost is spread across per-test setup and `settle()`.

- `EditorHarness.open` makes a real `EditorViewController` in a new window for every test, then waits for cells to
  exist. `close()` tears it down. This per-test cost is the main thing to attack.
- `settle()` (`ZavalaTests/Support/EditorHarness.swift`, duplicated in `MainWindowHarness.swift`) runs 3 iterations of
  layout + yield + 10ms sleep, so at least 30ms per call, and it runs after every key press / `event` / `type`.
- Experiment: sleep 10ms -> 2ms in both copies. L2 went 129s -> 119s, all tests passed, same 10 known issues. Only
  about 8%, and shorter sleeps raise flake risk, so it was reverted. Not worth doing alone.
- Fixed sleeps in `ZavalaTests/Behaviors/SettingsEditorEffectBehaviors.swift`: ST-004 sleeps 500ms + 400ms per scroll
  (lines ~252, 256); ST-005 polls 150 x 4ms (~600ms) per case. Fonts/window suites have smaller 20-50ms sleeps.

## L1: where the time goes

Real-time waits, not CPU:

- PS-023 waits for the real 5s autosave (10.7s wall under contention). PS-024 similar (9s).
- PS-051 and PS-052 `sleep(2)` to show that nothing happens (6-8s wall).
- PS-022 / PS-027 spend 7s wall, mostly queued behind other tests.
- SY-045 waits 1.5s+ for the 2s key-retry interval (`SyncMergeBehaviors.swift` ~239).
- LK-006 sleeps 500ms and 1000ms (`LinkBehaviors.swift` ~188, 195).
- `VOKTestCase+Sync.swift` `settledQueue` polls at 60ms.
- The Lock suite already avoids waiting by moving the clock (`LockFixture.setClock`); a good model.

Wall times of 10-17s on SY-020/SY-043 are contention with the sleeping tests, not their own work.

## Options, ranked

1. **Inject the autosave delay and key-retry interval in L1** (test-only seam in VinOutlineKit). Largest fixed waits;
   expected to cut L1 by roughly 10s of its 21s. Needs a small production-code change, so check with the maintainer.
2. **Replace fixed sleeps in `SettingsEditorEffectBehaviors`** with waits on `contentOffset` / animation keys. A few
   seconds off L2.
3. **Reduce per-test editor setup cost in L2.** Options: reuse one window/editor across tests in suites that do not
   mutate shared state, or trim what `open()` waits for (`waitUntil` checks up to 10 cells). Biggest potential win,
   but it conflicts with the harness's isolation design. Profile `open()`/`close()` first (Instruments or
   `ContinuousClock` around each phase) before choosing.
4. **Make `settle()` adaptive**: loop until layout and pending work are idle instead of a fixed 3 x 10ms. Worth more
   than just shrinking the sleep, and dedupe the two copies.
5. **Shrink the PS-051/PS-052 two-second negative waits** by forcing the file-watcher notification instead of waiting.

## Not done

No test or harness code was changed. L3 UI tests were not measured. Nothing was run more than once, so flake rate at
shorter sleeps is unknown.
