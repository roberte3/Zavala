# Bug Filing Status (was: Unreported Bugs Analysis)

Comparing zb-writeups (ZB-001 to ZB-012) against GitHub issues (as of 2026-10-11).

## Summary
**Update 2026-10-14: ZB-001..012 (#329–#335, #337–#341) are all closed upstream as fixed.** ZB-013..016 are still unfiled.

**Status:** ALL 12 bugs are now filed on GitHub (7 on 2026-10-11, 5 more by 2026-10-13)
- ZB-001 → GitHub #333 ✓
- ZB-002 → GitHub #334 ✓
- ZB-003 → GitHub #329 ✓
- ZB-004 → GitHub #330 ✓
- ZB-005 → GitHub #331 ✓
- ZB-006 → GitHub #335 ✓
- ZB-009 → GitHub #332 ✓

**Remaining unreported: ZB-013, ZB-014, ZB-015, ZB-016** (ZB-013/014: persistence bugs found 2026-10-13 by the PS tests; ZB-015/016: low-severity font-settings bugs found the same day by the ST tests; writeups in `zb-writeups/`, checked against upstream main @ 894d169c, no duplicates). Filed since the first pass: ZB-007 → #337, ZB-008 → #338, ZB-010 → #339, ZB-011 → #340, ZB-012 → #341.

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

## Recommendations

ZB-013 (unreadable file replaced without a message, finalized 2026-10-13) and ZB-014 (failed save forgets the edit) are written up and ready to file; both relate to discussion #285. Then: watch #329–#335 and #337–#341 for replies from the maintainer, and open test-suite PRs 2–4 after #336 merges (see `BUG_VERIFICATION_CHECKLIST.md`).
