# Bug Filing Status (was: Unreported Bugs Analysis)

Comparing zb-writeups (ZB-001 to ZB-024) against GitHub issues (as of 2026-10-11; ZB-013 to ZB-024 checked 2026-10-15).

## Summary
**Update 2026-10-14: ZB-001..012 (#329–#335, #337–#341) are all closed upstream as fixed.** ZB-013..024 are still unfiled.

**Update 2026-10-15: eight new writeups (ZB-017 to ZB-024) added to the table below.** Upstream `main` is at `7d787d2f` (checked with `git ls-remote`). ZB-023 and ZB-024 were checked against that commit. ZB-017 to ZB-022 were checked against `behavior-suite` @ 5e9f8128 and need a re-check on `main`. ZB-013 to ZB-016 were checked at `894d169c`, which is no longer `main`, so they also need a re-check.

**Status:** ALL 12 bugs are now filed on GitHub (7 on 2026-10-11, 5 more by 2026-10-13)
- ZB-001 → GitHub #333 ✓
- ZB-002 → GitHub #334 ✓
- ZB-003 → GitHub #329 ✓
- ZB-004 → GitHub #330 ✓
- ZB-005 → GitHub #331 ✓
- ZB-006 → GitHub #335 ✓
- ZB-009 → GitHub #332 ✓

**Remaining unreported: ZB-013 to ZB-024** (ZB-013/014: persistence bugs found 2026-10-13 by the PS tests; ZB-015/016: low-severity font-settings bugs found the same day by the ST tests; ZB-017 to ZB-022: search, export and tag bugs from the 2026-10-14 test runs; ZB-023/024: cursor bugs found while prototyping inline chips. Writeups are in `zb-writeups/`). Filed since the first pass: ZB-007 → #337, ZB-008 → #338, ZB-010 → #339, ZB-011 → #340, ZB-012 → #341.

Test-suite PR #336 (infrastructure) is open; see `BUG_VERIFICATION_CHECKLIST.md` for the rest of the series.

---

## Detailed Comparison

### ✅ ZB-008: Collapse All drops the cursor (filed as #338)
- **GitHub search:** #26 "Undo should remember cursor position" (closed) is about scrolling to the cursor after undo, not Collapse All. Not a duplicate.
- **Status:** FILED as #338

---

### ✅ ZB-001: Undo doesn't reverse automatic completion changes made by indent (filed as #333)
- **GitHub search:** No matching issues found
- **Closest matches:** 
  - #313 "Code Inline and Highlight undo formatting broken" (undo-related)
  - #49 "Mixing and matching Completed can end up with new Rows showing as completed" (completion logic)
- **Status:** FILED as #333

---

### ✅ ZB-002: Return in emptied last child creates row instead of outdenting (filed as #334)
- **GitHub search:** No exact match
- **Closest matches:**
  - #298 "Setting to change how Return works when used on a row with children"
  - #266 "Return button bug: Details for replicating"
  - #62 "Shift-Return should add a row before it"
- **Status:** FILED as #334

---

### ✅ ZB-003: Undo after Delete on row with children duplicates the row (filed as #329)
- **GitHub search:** No matching issues found
- **Status:** FILED as #329

---

### ✅ ZB-004: Joining rows drops the lower row's note (filed as #330)
- **GitHub search:** No matching issues found
- **Status:** FILED as #330

---

### ✅ ZB-005: Undo of deleting collapsed row flattens its children to top (filed as #331)
- **GitHub search:** No matching issues found
- **Closest matches:**
  - #58 "Multiple Outdent doesn't work correctly"
  - #107 "Collapse from subelements"
- **Status:** FILED as #331

---

### ✅ ZB-006: Undo of delete changes parents' completion (filed as #335)
- **GitHub search:** No matching issues found
- **Closest matches:**
  - #49 "Mixing and matching Completed can end up with new Rows showing as completed"
- **Status:** FILED as #335

---

### ✅ ZB-007: Selection after multi-row delete varies between runs (filed as #337)
- **GitHub search:** No matching issues found
- **Status:** FILED as #337

---

### ✅ ZB-009: Undo of Complete marks already-complete rows incomplete (filed as #332)
- **GitHub search:** No matching issues found
- **Closest matches:**
  - #313 "Code Inline and Highlight undo formatting broken"
  - #49 "Mixing and matching Completed can end up with new Rows showing as completed"
- **Status:** FILED as #332

---

### ✅ ZB-010: Redo of Duplicate Rows puts copies after first row, not last (filed as #339)
- **GitHub search:** No matching issues found
- **Status:** FILED as #339

---

### ✅ ZB-011: Undo of Cut misplaces row whose visible row above was cut child (filed as #340)
- **GitHub search:** No matching issues found
- **Closest matches:**
  - #61 "Undeleting item deleted from the first row, moves it to the end"
- **Status:** FILED as #340

---

### ✅ ZB-012: Typing before Tab or Return gets no undo step of its own (filed as #341)
- **GitHub search:** No matching issues found. #313, #295 and #26 are different bugs.
- **Status:** FILED as #341

---

### ⬜ ZB-013: Unreadable rows file loads empty, and the next save replaces it (unfiled)
- **Writeup:** `zb-writeups/ZB-013.md` (final, 2026-10-13). Affects PS-040, PS-041, PS-032.
- **GitHub search:** No match. #224, #196, #110 are different (closed).
- **Re-check needed:** checked at `894d169c`, not `main` @ `7d787d2f`.

### ⬜ ZB-014: Failed save leaves the edit unwritten (unfiled)
- **Writeup:** `zb-writeups/ZB-014.md`. Affects PS-042. Code is in VinUtility `ManagedResourceFile.swift`.
- **GitHub search:** No match. #196 is a different cause. Discussion #285 may or may not involve this path.
- **Re-check needed:** checked at `894d169c`, not `main` @ `7d787d2f`.

### ⬜ ZB-015: Restore Defaults enabled on a fresh install (unfiled, low)
- **Writeup:** `zb-writeups/ZB-015.md`. Affects ST-012.
- **GitHub search:** No match. #175 and #169 are different.
- **Re-check needed:** checked at `894d169c`.

### ⬜ ZB-016: Two Fonts fields share a display order (unfiled, low)
- **Writeup:** `zb-writeups/ZB-016.md`. Affects ST-013.
- **GitHub search:** No match. #175 is different.
- **Re-check needed:** checked at `894d169c`.

### ⬜ ZB-017: Outline title with `<` or `>` lost from HTML export (unfiled)
- **Writeup:** `zb-writeups/ZB-017.md`. Affects EX-007. Checked at `behavior-suite` @ 5e9f8128.
- **GitHub search:** Not a match. #326 "When exporting HTML, support row links" is a feature request, not escaping.
- **Re-check needed:** `main`.

### ⬜ ZB-018: Replace All garbles or crashes a row with two matches (unfiled)
- **Writeup:** `zb-writeups/ZB-018.md`. Affects SR-012. Checked at `behavior-suite` @ 5e9f8128.
- **GitHub search:** No match for "find replace". #183 (formatting crash, closed) is unrelated.
- **Re-check needed:** `main`.

### ⬜ ZB-019: Search text is treated as a regular expression (unfiled)
- **Writeup:** `zb-writeups/ZB-019.md`. Affects SR-013. Checked at `behavior-suite` @ 5e9f8128.
- **GitHub search:** No match. #64 "List Search is too basic" (open) is related context, not the same bug. Re-read before filing.
- **Re-check needed:** `main`.

### ⬜ ZB-020: Search match positions off by a row's leading spaces (unfiled)
- **Writeup:** `zb-writeups/ZB-020.md`. Affects SR-014. Checked at `behavior-suite` @ 5e9f8128.
- **GitHub search:** No keyword match.
- **Re-check needed:** `main`.

### ⬜ ZB-021: Ignore Case off, "café" doesn't find "café" (unfiled)
- **Writeup:** `zb-writeups/ZB-021.md`. Affects SR-010. Checked at `behavior-suite` @ 5e9f8128.
- **GitHub search:** No keyword match.
- **Re-check needed:** `main`.

### ⬜ ZB-022: Blank or "/" tag name creates or renames to an empty tag (unfiled)
- **Writeup:** `zb-writeups/ZB-022.md`. Affects TG-013. Checked at `behavior-suite` @ 5e9f8128.
- **GitHub search:** No match. #290 "Tags" (open) and #270 (open) are feature-level, not this bug.
- **Re-check needed:** `main`.

### ⬜ ZB-023: Stale cell configuration blanks the row and moves the caret to the end (unfiled)
- **Writeup:** `zb-writeups/ZB-023.md`. Checked at `main` @ `7d787d2f` (current upstream). Found while prototyping inline chips, so no behavior ID.
- **Verification:** Traced from logging in two runs (iPad simulator, iOS 27 beta). The caret-jump probe controls were negative. The double configuration application is read from the log, not from a standalone regression test.
- **GitHub search:** No match. #338 (Collapse All drops cursor) and #341 are different bugs.
- **Open question:** The writeup did not find what schedules the update about 4.2 s after the save.

### ⬜ ZB-024: `restoreCursor` sends the caret to the end when the offset no longer fits (unfiled)
- **Writeup:** `zb-writeups/ZB-024.md`. Checked at `main` @ `7d787d2f`. Found while prototyping inline chips.
- **Verification:** One traced run, and the instrumented `else` branch identified it. No standalone regression test yet.
- **GitHub search:** Not run with a specific query. #26 "Undo should remember cursor position" is closed and is the one to re-read before filing, because this is also an undo-plus-cursor report.

**Duplicate searches on 2026-10-15 were keyword-based (`gh search issues`).** Read the closest matches before filing. Items marked "No match" have not been checked by hand.

## Recommendations

1. File ZB-013 and ZB-014 first. Both are written up and ready. Re-check each against `main` @ `7d787d2f` first. Both relate to discussion #285.
2. Re-check ZB-015 to ZB-022 on `main`. They were checked on older commits.
3. Before filing ZB-023 and ZB-024, decide whether to file them separately or as one issue. They share a symptom but are separate defects (see `zb-writeups/ZB-023.md`, "Test coverage").
4. Watch #329–#335 and #337–#341 for replies from the maintainer. Open test-suite PRs 2–4 after #336 merges (see `BUG_VERIFICATION_CHECKLIST.md`).

`BUG_VERIFICATION_CHECKLIST.md` only covers ZB-001 to ZB-016. It has not been updated for ZB-017 to ZB-024.
