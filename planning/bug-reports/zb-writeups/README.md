# Zavala known-bug writeups (all 12 filed)

Source: `planning/behaviors/BEHAVIORS.md` "Known Zavala bugs" (ZB-001 to ZB-011).
Repo: vincode-io/Zavala · branch `behavior-suite` @ d74f32a9 (checked against this commit)

| File | Bug | Affects | Root cause confidence |
|---|---|---|---|
| ZB-001.md | Undo of indent doesn't reverse automatic completion | ED-019, ED-020 | Medium: code read, not traced |
| ZB-002.md | Return in emptied last child creates a row instead of outdenting | ED-035 | High: `topic == nil` check |
| ZB-003.md | Undo after Delete on a row with children duplicates the row | ED-056 | High: command registered before guard |
| ZB-004.md | Joining rows drops the lower row's note | ED-059 | High: note never copied |
| ZB-005.md | Undo of deleting a collapsed row flattens its children to top | ED-076 | High: hidden rows have no shadow index |
| ZB-006.md | Undo of delete changes parents' completion | ED-075 | Medium: same family as ZB-001 |
| ZB-007.md | Selection after multi-row delete varies between runs | ED-074 | High: `Set` ordering |
| ZB-008.md | Collapse All drops the cursor | ED-117 | High: no cursor step in `collapseAll` |
| ZB-009.md | Undo of Complete marks already-complete rows incomplete | ED-134 | High: undo ignores prior state |
| ZB-010.md | Redo of Duplicate Rows puts copies after the first row, not the last | ED-174 | High: different anchor on redo |
| ZB-011.md | Undo of Cut misplaces a row whose visible row above was a cut child | ED-171 | High: `afterRow` not `ancestorSibling` |
| ZB-013.md | Unreadable rows file loads as an empty outline with no message; the next save replaces it | PS-040, PS-041 | High: `loadRowFileData` logs and returns |
| ZB-014.md | After a failed save the edit is never written (changed flag cleared first) | PS-042 | High: `ManagedResourceFile.saveIfNecessary` (VinUtility) |
| ZB-012.md | Typing before Tab or Return gets no undo step of its own | ED-252 | Return: High (create command swallows the text). Tab: not traced |

## Changes since the first drafts (c829a315 → d74f32a9)
- No Swift source files changed, so the code line numbers in the drafts still hold.
- ZB-009 is now in the BEHAVIORS.md table, and its test file is committed.
- ZB-010 and ZB-011 are new in BEHAVIORS.md, with known-issue wrappers in the test code. They were added as drafts here.

## Before anything is filed
- **Not run.** These drafts come from reading the source and the `withKnownIssue` assertions. The suite was not run.
- **Check upstream.** Everything was checked on the `behavior-suite` branch. Confirm each bug exists on `main` (or the current upstream branch) before filing.
- **Duplicates.** Search existing GitHub issues for each title first.
- **Filed on 2026-10-11:** ZB-001 #333, ZB-002 #334, ZB-003 #329, ZB-004 #330, ZB-005 #331, ZB-006 #335, ZB-009 #332.
- **Filed by 2026-10-13:** ZB-007 #337, ZB-008 #338, ZB-010 #339, ZB-011 #340, ZB-012 #341.
