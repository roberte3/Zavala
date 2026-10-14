# Zavala Bug Verification Checklist

Track verification of each known bug before posting to GitHub.

**Source**: `planning/behaviors/BEHAVIORS.md` "Known Zavala bugs"  
**Branch checked**: `behavior-suite` @ d74f32a9  
**Status**: ZB-001 to ZB-012 filed upstream (#329–#335, #337–#341); ZB-013 to ZB-016 found 2026-10-13, written up, not filed  
**Last updated**: 2026-10-13  
**Upstream checked**: `vincode-io/Zavala` `main` @ e930af3e (unchanged since the drafts)

---

## Verification Progress

| Done | Bug | Summary | Affects | Confidence | Verified | Submitted | GitHub |
|---|---|---|---|---|---|---|---|
| [x] | ZB-001 | Undo of indent doesn't reverse automatic completion | ED-019, ED-020 | Medium | ✓ | X | #333 |
| [x] | ZB-002 | Return in emptied last child creates row instead of outdenting | ED-035 | High | ✓ | X | #334 |
| [x] | ZB-003 | Undo after Delete on row with children duplicates the row | ED-056 | High | ✓ | X | #329 |
| [x] | ZB-004 | Joining rows drops the lower row's note | ED-059 | High | ✓ | X | #330 |
| [x] | ZB-005 | Undo of deleting collapsed row flattens its children to top | ED-076 | High | ✓ | X | #331 |
| [x] | ZB-006 | Undo of delete changes parents' completion | ED-075 | Medium | ✓ | X | #335 |
| [x] | ZB-007 | Selection after multi-row delete varies between runs | ED-074 | High | ✓ | X | #337. Reproduced 5 of 7 runs (intermittent); `Set<Row>` in DeleteRowCommand |
| [x] | ZB-008 | Collapse All drops the cursor | ED-117 | High | ✓ | X | #338. Reproduced; `collapse(rows:)` moves cursor, `collapseAll(containers:)` doesn't. #26 is not a match |
| [x] | ZB-009 | Undo of Complete marks already-complete rows incomplete | ED-134 | High | ✓ | X | #332 |
| [x] | ZB-010 | Redo of Duplicate Rows puts copies after first row, not last | ED-174 | High | ✓ | X | #339. Reproduced; redo uses `.first` |
| [x] | ZB-011 | Undo of Cut misplaces row whose visible row above was cut child | ED-171 | High | ✓ | X | #340. Reproduced; CutRow uses `afterRow`, DeleteRow uses `ancestorSibling`. #61 closed, different case |
| [x] | ZB-012 | Typing before Tab/Return gets no undo step of its own | ED-252, ED-022 vs ED-042 | Medium | ✓ | X | #341. Return half reproduced in L2 on upstream; Tab half seen in L3 only, not rerun. Writeup: ZB-012.md |
| [ ] | ZB-013 | Unreadable or cut-short rows file: no message, and the next save replaces it with no copy kept | PS-040, PS-041 | High | ✓ |  | Final writeup ZB-013.md, ready to file. Re-checked 2026-10-13: upstream main still 894d169c, code identical, no duplicate. Locked-outline variant included. Not run by hand on a release build |
| [ ] | ZB-014 | After a failed save the edit is never written (changed flag cleared before the write) | PS-042 | High | ✓ |  | Writeup: ZB-014.md. Test reproduces; code is in VinUtility (identical to its `main`); no duplicate found. Only loses the edit if the user makes no later change |
| [ ] | ZB-015 | Fresh install: fonts differ from defaults (numbering colour), so Restore Defaults is enabled | ST-012 | Low | ✓ |  | Writeup: ZB-015.md. Test reproduces; no duplicate found |
| [ ] | ZB-016 | `rowNumbering(n+1)` and `rowNote(n)` share a display order, so the Fonts list order isn't fixed | ST-013 | Low | ✓ |  | Writeup: ZB-016.md. Tie shown by test; never seen to flip on screen; no duplicate found |

---

## Verification Steps

For each bug:

1. **Check upstream**: Verify the bug still exists on current `main` branch (not just `behavior-suite`)
2. **Reproduce**: Follow the steps in the writeup to reproduce the bug
3. **Confirm existence**: Document that you can reliably trigger the bug
4. **Check for duplicates**: Search existing GitHub issues to ensure this isn't already reported
5. **Mark verified**: Update the checklist when confirmed

---

## Detailed Bug Writeups

See the `zb-writeups/` folder for full details on each bug:
- `ZB-001.md` through `ZB-012.md` — Individual bug analyses with root cause assessment

---

## Before Filing Issues

- [x] ZB-001–006 and ZB-009 verified and filed (#329–#335)
- [x] ZB-007, 008, 010, 011 verified on upstream `main` (e930af3e): test reproduces and root-cause code is unchanged
- [x] ZB-012 verified on upstream `main` (Return half by L2 test; Tab half by the L3 flow, not rerun)
- [x] No duplicates found for ZB-007, 008, 010, 011 (searched issues; #26 and #61 reviewed and are different bugs)
- [x] Duplicate search for ZB-012 (none; #313, #295, #26 are different)
- [x] ZB-012 writeup drafted

## Test-suite pull requests

Upstream: vincode-io/Zavala. Branches are on the fork `roberte3/Zavala` and stacked (each includes the one before).

| # | Branch | Contents | Status |
|---|---|---|---|
| 1 | `tests-1-infrastructure` | Test targets, TestHost, harness, SPEC.md | **Merged 2026-10-12 (PR #336)** |
| 2 | `tests-2-model-behaviors` | L1 model behavior tests (142 tests pass) | Pushed; ready to open (#336 is merged) |
| 3 | `tests-3-editor-behaviors` | L2 editor behavior tests (58 pass) | Pushed; open after #2 merges |
| 4 | `tests-4-catalog-and-tools` | BEHAVIORS.md, mutation patches, report/mutate scripts | Pushed; open after #3 merges |

Left out of the PRs on purpose: the entitlements deletions, the `Package.resolved` change, `tasks/`, `planning/intent/`. The L3 UI smoke flows ship in PR 1 but were not run for the PRs.

