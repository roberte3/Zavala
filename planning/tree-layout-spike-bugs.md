# Tree layout spike: bug list

Bugs found while playing with the tree layout spike (`tree-layout-spike` branch). Newest at the bottom.

| # | Status | Summary |
|---|--------|---------|
| SB-001 | Open | Printing in horizontal (tree) layout beachballs the app. |

## SB-001: Printing in horizontal (tree) layout beachballs

- **Status:** Open
- **Reported:** 2026-12-08
- **Layout:** Tree (horizontal) layout, enabled from the View menu or ⌃⌥⌘T
- **Steps:** Switch an outline to the tree layout, then print it.
- **Expected:** The print dialog opens and the outline prints.
- **Actual:** The app beachballs (stops responding) while printing.
- **Notes:** Not yet reproduced or investigated. Check whether printing in list layout works, and whether the hang is in layout or in the print rendering.
