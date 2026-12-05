# Bugs found by the behavior suite

One file per bug, with its status on the first line. **Closed** means fixed upstream: the issue is closed and the suite's test now asserts the correct behavior. **Closed (fork)** means fixed in this fork only. **Open** means the bug is still in Zavala and has not been filed; its test asserts the correct behavior inside `withKnownIssue`, except ZB-023 and ZB-024, which were found while prototyping and have no suite test yet, and ZB-030, which is harmless and has no test of its own.

18 open, 12 closed upstream, 1 closed in the fork only (31 in all).

| Bug | Title | Status | Issue / commit | Behaviors |
|---|---|---|---|---|
| [ZB-001](ZB-001.md) | Undo doesn't reverse automatic completion changes made by indent | **Closed** | #333, `10010d22` | ED-019, ED-020 |
| [ZB-002](ZB-002.md) | Return in an emptied last child creates a row above instead of outdenting | **Closed** | #334, `73fee85d` | ED-035 |
| [ZB-003](ZB-003.md) | Undo after Delete at the start of a row with children duplicates the row | **Closed** | #329, `3f5bd6a6` | ED-056 |
| [ZB-004](ZB-004.md) | Joining rows drops the lower row's note | **Closed** | #330, `25475eef` | ED-059 |
| [ZB-005](ZB-005.md) | Undo of deleting a collapsed row flattens its hidden children to the top of the outline | **Closed** | #331, `fdd66fb9` | ED-076 |
| [ZB-006](ZB-006.md) | Undo of a delete changes the completion of the restored rows' parents | **Closed** | #335, `65d1494b` | ED-075 |
| [ZB-007](ZB-007.md) | After deleting several rows, the selection lands in a different place from run to run | **Closed** | #337, `4e87448f` | ED-074 |
| [ZB-008](ZB-008.md) | Collapse All drops the cursor when it hides the cursor's row | **Closed** | #338, `55dbddda` | ED-117 |
| [ZB-009](ZB-009.md) | Undo of Complete marks every selected row incomplete, even rows that were already complete | **Closed** | #332, `3093dec7` | ED-134 |
| [ZB-010](ZB-010.md) | Redo of Duplicate Rows puts the copies after the first duplicated row instead of the last | **Closed** | #339, `79a644ab` | ED-174 |
| [ZB-011](ZB-011.md) | Undo of Cut puts a row back at the end of its level when the row above it was another row's child | **Closed** | #340, `fdd66fb9` | ED-171 |
| [ZB-012](ZB-012.md) | Typing before Tab or Return gets no undo step of its own | **Closed** | #341, `7d787d2f` | ED-252 |
| [ZB-013](ZB-013.md) | An outline file that can't be read loads as an empty outline with no message, and the next save replaces it | **Open** | not filed | PS-040, PS-041, PS-032 |
| [ZB-014](ZB-014.md) | After a save fails, the edit is never written | **Open** | not filed | PS-042, PS-043 |
| [ZB-015](ZB-015.md) | On a fresh install, Restore Defaults in the Fonts settings is already enabled | **Open** | not filed | ST-012 |
| [ZB-016](ZB-016.md) | Two font fields share a display order, so the Fonts list order isn't fixed | **Open** | not filed | ST-013 |
| [ZB-017](ZB-017.md) | An outline title containing `<` or `>` is lost from the HTML export (and unescaped in Markdown) | **Open** | not filed | EX-007 |
| [ZB-018](ZB-018.md) | Replace All corrupts a row with two matches, and a shorter replacement ends the app | **Open** | not filed | SR-012 |
| [ZB-019](ZB-019.md) | The search text is treated as a regular expression | **Open** | not filed | SR-013 |
| [ZB-020](ZB-020.md) | Search match positions are off by the row's leading spaces | **Open** | not filed | SR-014 |
| [ZB-021](ZB-021.md) | Without Ignore Case, searching for an accented word finds nothing | **Open** | not filed | SR-010 |
| [ZB-022](ZB-022.md) | A tag name that is empty after trimming creates a tag with an empty name | **Open** | not filed | TG-013 |
| [ZB-023](ZB-023.md) | A cell configuration update while a row is being edited blanks the row's text and drops the cursor to the end | **Open** | not filed | none yet |
| [ZB-024](ZB-024.md) | restoreCursor sends the caret to the end of the row when the saved offset no longer fits | **Open** | not filed | none yet |
| [ZB-025](ZB-025.md) | Find stays available, and counts matches, while a locked outline shows its locked screen | **Open** | not filed | SR-011 |
| [ZB-026](ZB-026.md) | Search match highlights stay on screen after the search ends | **Open** | not filed | SR-015 |
| [ZB-027](ZB-027.md) | Scrolling to a search result ignores "Disable animations" | **Open** | not filed | ST-025 |
| [ZB-028](ZB-028.md) | The three-way text merge scrambles the text when one device inserted several characters and the other edited later in it | **Open** | not filed | SY-042 |
| [ZB-029](ZB-029.md) | Rows with the same order value can be shown in a different order on two devices | **Open** | not filed | SY-043 |
| [ZB-030](ZB-030.md) | Removing the iCloud account doesn't clear the stored shared-database change token | **Open** | not filed | SY-006 |
| [ZB-031](ZB-031.md) | Deleting an account leaves its file presenters registered | **Closed (fork)** | `24114e59`, fork only | PS-060 |
