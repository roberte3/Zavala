# Zavala Test Suite Plan

## Overview
This document outlines the comprehensive test suite for the Zavala outlining application. The goal is to establish test coverage before making modifications to the forked project.

## Test Structure

### 1. Core Data Model Tests
**Location**: `VinOutlineKitTests` (Swift Package)

#### Outline Tests
- [ ] Outline creation and initialization
- [ ] Outline title management
- [ ] Outline tag management
- [ ] Outline search functionality
- [ ] Outline numbering styles (none, simple, decimal, legal)
- [ ] Outline focus mode
- [ ] Outline backlinks
- [ ] Outline persistence (save/load)

#### Row Tests
- [ ] Row creation and deletion
- [ ] Row hierarchy (parent/child relationships)
- [ ] Row expansion/collapse state
- [ ] Row completion state
- [ ] Row topic and note management
- [ ] Row text attributes (bold, italic, links)
- [ ] Row ordering (fractional indexing) ✅ **Already exists**
- [ ] Row search within outline
- [ ] Row duplication

#### RowContainer Protocol Tests
- [ ] Adding rows
- [ ] Removing rows
- [ ] Moving rows within same parent
- [ ] Moving rows between parents
- [ ] Row ordering maintenance

### 2. Command Pattern Tests
**Location**: `VinOutlineKitTests`

#### Undo/Redo Support
- [ ] Create row command ✅ **Partially exists**
- [ ] Delete row command
- [ ] Move row command
- [ ] Edit text command
- [ ] Change completion state command
- [ ] Indent/outdent commands
- [ ] Paste row command ✅ **Already exists**
- [ ] Sort rows command ✅ **Already exists**
- [ ] Split row command
- [ ] Complete row command ✅ **Already exists**

### 3. Import/Export Tests
**Location**: `VinOutlineKitTests`

#### OPML Import/Export
- [ ] OPML export ✅ **Already exists**
- [ ] OPML import
- [ ] OPML round-trip (export then import)
- [ ] OPML with attributes
- [ ] OPML with notes

#### Markdown Import/Export
- [ ] Markdown export ✅ **Already exists**
- [ ] Markdown import ✅ **Already exists**
- [ ] Markdown round-trip
- [ ] Markdown with formatting
- [ ] Markdown with links
- [ ] Markdown with code blocks

#### PDF Export
- [ ] PDF generation
- [ ] PDF with different numbering styles
- [ ] PDF with notes
- [ ] PDF pagination

### 4. Account & Sync Tests
**Location**: `VinOutlineKitTests`

#### Account Management
- [ ] Local account creation
- [ ] Account persistence
- [ ] Multiple account support
- [ ] Account switching

#### CloudKit Sync
- [ ] CloudKit initialization
- [ ] Outline sync to cloud
- [ ] Outline sync from cloud
- [ ] Conflict resolution
- [ ] Sync status tracking
- [ ] Network error handling

### 5. Tag System Tests
**Location**: `VinOutlineKitTests`

- [ ] Tag creation ✅ **Already exists**
- [ ] Tag assignment to outlines
- [ ] Tag removal from outlines
- [ ] Tag deletion
- [ ] Tag renaming
- [ ] Tag search/filtering

### 6. Link Management Tests
**Location**: `VinOutlineKitTests`

- [ ] Automatic link creation
- [ ] Manual link insertion
- [ ] Link title updates
- [ ] Backlink tracking
- [ ] Link validation
- [ ] Link resolution

### 7. Text Processing Tests
**Location**: `VinMarkdown` (separate package) ✅ **Already exists**

- [x] Markdown to AttributedString conversion
- [x] AttributedString to Markdown conversion
- [x] Bold text handling
- [x] Italic text handling
- [x] Link formatting
- [x] Code formatting
- [x] Highlight formatting
- [x] Special character escaping

### 8. UI Layer Tests
**Location**: `ZavalaTests` (App target)

#### Document Management UI
- [ ] Document list display
- [ ] Document creation from UI
- [ ] Document deletion from UI
- [ ] Document search in sidebar
- [ ] Document sorting
- [ ] Tag filtering in sidebar

#### Editor UI
- [ ] Row editing (keyboard input)
- [ ] Row selection
- [ ] Multiple row selection
- [ ] Cut/copy/paste
- [ ] Drag and drop
- [ ] Keyboard shortcuts
- [ ] Context menus

#### Platform-Specific UI (iOS)
- [ ] Touch gestures
- [ ] Swipe actions
- [ ] Toolbar functionality
- [ ] Share sheet integration
- [ ] Split view behavior

#### Platform-Specific UI (macOS)
- [ ] Window management
- [ ] Menu bar commands
- [ ] Keyboard navigation
- [ ] Quick Open
- [ ] Preferences UI

#### Platform-Specific UI (visionOS)
- [ ] Spatial layout
- [ ] Window depth
- [ ] Ornament positioning

### 9. Utility Tests
**Location**: `VinOutlineKitTests`

#### Int+VOK Extensions
- [ ] Integer utility methods ✅ **Already exists**

#### String Extensions
- [ ] String manipulation utilities

#### Fractional Indexing
- [ ] Order generation ✅ **Already exists**
- [ ] Order insertion ✅ **Already exists**
- [ ] Order rebalancing ✅ **Already exists**

### 10. Integration Tests
**Location**: `ZavalaTests`

- [ ] Complete workflow: Create outline → Add rows → Format → Export
- [ ] Complete workflow: Import OPML → Edit → Export Markdown
- [ ] Complete workflow: Create rows → Sync → Load on another device
- [ ] Complete workflow: Create links → Verify backlinks → Navigate
- [ ] Complete workflow: Tag outlines → Filter → Search

### 11. Performance Tests
**Location**: `ZavalaTests`

- [ ] Large outline performance (1000+ rows)
- [ ] Search performance with many outlines
- [ ] Sync performance with large datasets
- [ ] Import/export performance with large files
- [ ] Memory usage with multiple outlines

### 12. Error Handling Tests
**Location**: `VinOutlineKitTests` and `ZavalaTests`

- [ ] File system errors (disk full, permissions)
- [ ] Network errors (sync failures)
- [ ] Data corruption recovery
- [ ] Invalid import file handling
- [ ] Concurrent modification handling

## Test Coverage Goals

- **Core Logic (VinOutlineKit)**: 80%+ coverage
- **UI Layer (Zavala App)**: 60%+ coverage
- **Utilities**: 90%+ coverage
- **Critical Paths**: 100% coverage (data persistence, sync, undo/redo)

## Testing Tools

- **Primary Framework**: Swift Testing (modern approach using macros)
- **Legacy Support**: Some tests may use XCTest compatibility where needed
- **UI Testing**: XCUITest for UI automation
- **Performance Testing**: XCTest performance metrics

## Test Execution Strategy

1. **Unit Tests**: Run on every build
2. **Integration Tests**: Run before commits
3. **UI Tests**: Run before releases
4. **Performance Tests**: Run weekly and before releases

## Current Test Status

### Existing Tests (Do Not Modify)
These tests were inherited from the original project:

- `FractionalIndexTests.swift` - Complete fractional indexing tests ✅
- `Int+VOKTests.swift` - Integer extension tests ✅
- `MarkdownDocExportTests.swift` - Markdown document export tests ✅
- `MarkdownParserTests.swift` - Markdown parsing tests ✅
- `VinMarkdownTests.swift` - Rich text/Markdown conversion tests ✅
- `PasteRowCommandTests.swift` - Paste command tests ✅
- `SortRowsCommandTests.swift` - Sort command tests ✅
- Various other command and feature tests in VinOutlineKitTests

### New Tests to Add
All tests marked with `[ ]` above need to be implemented.

## Implementation Priority

### Phase 1: Foundation (Week 1)
1. Complete core Outline tests
2. Complete core Row tests
3. Expand command pattern tests

### Phase 2: Integration (Week 2)
4. Account and sync tests
5. Import/export completeness
6. Tag system tests

### Phase 3: UI (Week 3)
7. Document management UI tests
8. Editor UI tests
9. Platform-specific tests

### Phase 4: Quality (Week 4)
10. Performance tests
11. Error handling tests
12. Integration workflow tests

## Notes

- All new tests should use Swift Testing framework (`@Test`, `#expect`, etc.)
- Tests should be isolated and not depend on external state
- Use `VOKTestHelper` for common test utilities
- Mock external dependencies (CloudKit, file system) where appropriate
- Ensure tests are deterministic and can run in any order
