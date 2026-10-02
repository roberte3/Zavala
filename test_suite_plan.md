# Zavala: Comprehensive Test Suite Plan

**Date**: 2026-09-29  
**Status**: Planning Phase  
**Estimated Effort**: 200-300 hours (phased implementation over 2-3 quarters)

---

## Executive Summary

Zavala currently has **39 unit tests** covering only the VinOutlineKit library. The main Zavala app and related frameworks have **zero tests**. This plan outlines a phased approach to build a comprehensive test suite reaching **70%+ code coverage** within 6 months.

### Current State
```
✅ VinOutlineKit Tests: 39 tests (mostly command tests)
✅ VinMarkdown Tests: Available but limited
❌ Zavala App: 0 tests
❌ VinUtility: 0 tests
❌ AppIntents: 0 tests
❌ UI/Integration Tests: 0 tests
```

### Target State (6 months)
```
✅ VinOutlineKit Tests: 100+ tests (95%+ coverage)
✅ VinMarkdown Tests: Enhanced (80%+ coverage)
✅ Zavala App: 50+ unit/integration tests (60%+ coverage)
✅ VinUtility Tests: 40+ tests (75%+ coverage)
✅ AppIntents Tests: 20+ tests (60%+ coverage)
✅ UI Tests: 30+ snapshot/integration tests
📊 Overall Coverage: 70%+
```

---

## Current Test Architecture Analysis

### Existing Test Framework
- **Framework**: Swift Testing (Apple's new test framework, not XCTest)
- **Base Class**: `VOKTestCase` - provides AccountManager, Outline loading, OPML fixtures
- **Fixtures**: Sample OPML files in `Resources/` directory
- **Test Organization**: One test file per class/feature

### Test Categories (Current)

#### VinOutlineKit Tests (39 total)

**Command Tests (30 tests)**
```
✅ CreateRowAfterCommand
✅ CreateRowBeforeCommand
✅ CreateRowInsideCommand
✅ CreateRowOutsideCommand
✅ CreateNoteCommand
✅ CreateTagCommand
✅ DeleteRowCommand
✅ DeleteNoteCommand
✅ DeleteTagCommand
✅ CompleteCommand
✅ UncompleteCommand
✅ DuplicateRowCommand
✅ ExpandCommand
✅ CollapseCommand
✅ ExpandAllCommand
✅ CollapseAllCommand
✅ MoveRowUpCommand
✅ MoveRowDownCommand
✅ MoveRowLeftCommand
✅ MoveRowRightCommand
✅ SplitRowCommand
✅ JoinRowCommand
✅ GroupRowsCommand
✅ SortRowsCommand
✅ LocalDropRowCommand
✅ RemoteDropRowCommand
✅ PasteRowCommand
✅ CutRowCommand
✅ TextChangedCommand
```

**Feature Tests (9 tests)**
```
✅ FractionalIndexing
✅ OPMLExport
✅ OPMLImport
✅ MarkdownParser
✅ MarkdownDocExport
✅ WebPageParser
✅ Tags
```

---

## Proposed Test Structure

### Folder Organization

```
Zavala.xcodeproj/
├── Zavala/
│   ├── Tests/                          [NEW]
│   │   ├── Unit/
│   │   │   ├── AppDelegateTests.swift
│   │   │   ├── MainCoordinatorTests.swift
│   │   │   ├── ActivityManagerTests.swift
│   │   │   ├── LockSessionManagerTests.swift
│   │   │   ├── AppIntentsTests.swift
│   │   │   └── Utility/
│   │   │       ├── OutlineTextDropDelegateTests.swift
│   │   │       └── SearchTextFieldTests.swift
│   │   ├── Integration/              [NEW]
│   │   │   ├── EditorFlowTests.swift
│   │   │   ├── DocumentManagementTests.swift
│   │   │   ├── CloudKitSyncTests.swift
│   │   │   └── MultiOutlineTests.swift
│   │   └── Snapshot/                 [NEW]
│   │       ├── EditorViewSnapshotTests.swift
│   │       ├── CollectionsViewSnapshotTests.swift
│   │       └── SettingsViewSnapshotTests.swift
│
├── VinOutlineKit/
│   └── Tests/
│       ├── VinOutlineKitTests/
│       │   ├── Commands/              [EXPAND: +20 tests]
│       │   │   ├── MoreCommandTests...
│       │   │   └── CommandUndoRedoTests.swift [NEW]
│       │   ├── Persistence/           [NEW]
│       │   │   ├── OutlinePersistenceTests.swift
│       │   │   ├── FileSyncTests.swift
│       │   │   ├── EncryptionTests.swift
│       │   │   └── MergeTests.swift
│       │   ├── Data Model/            [NEW]
│       │   │   ├── OutlineTests.swift
│       │   │   ├── RowTests.swift
│       │   │   ├── AccountTests.swift
│       │   │   └── TagTests.swift [EXPAND]
│       │   ├── Search/                [NEW]
│       │   │   └── SearchTests.swift
│       │   ├── CloudKit/              [NEW]
│       │   │   ├── CloudKitManagerTests.swift
│       │   │   ├── CloudKitMergeTests.swift
│       │   │   └── CloudKitSyncTests.swift
│       │   └── Import-Export/         [EXPAND]
│       │       ├── OPMLImportTests.swift [EXPAND]
│       │       ├── OPMLExportTests.swift [EXPAND]
│       │       └── MarkdownExportTests.swift [EXPAND]
│
├── VinMarkdown/
│   └── Tests/
│       └── VinMarkdownTests/          [EXPAND]
│           ├── MarkdownParserTests.swift [EXPAND]
│           ├── AttributeTests.swift [NEW]
│           └── RenderingTests.swift [NEW]
│
├── VinUtility/
│   └── Tests/                         [NEW]
│       └── VinUtilityTests/
│           ├── DateFormatTests.swift
│           ├── StringExtensionTests.swift
│           ├── FileOperationTests.swift
│           └── UtilityTests.swift
```

---

## Phased Implementation Plan

### Phase 1: Foundation (Weeks 1-4) - 40 tests

**Priority: CRITICAL**

#### 1.1 Data Model Tests (VinOutlineKit)
- **OutlineTests.swift** (8 tests)
  - Empty outline creation
  - Load/save cycles
  - Title/metadata changes
  - Undo/redo functionality

- **RowTests.swift** (12 tests)
  - Row creation/deletion
  - Parent-child relationships
  - Order tracking (fractional indexing)
  - Attribute changes (complete, note, tag)

- **AccountTests.swift** (6 tests)
  - Account creation
  - Outline management
  - Folder operations
  - File path handling

#### 1.2 Expand Existing Command Tests (8 tests)
- Add edge case coverage for each command
- Add integration tests between commands
- Add undo/redo verification for all commands

#### 1.3 Foundation Tests (Zavala App)
- **AppDelegateTests.swift** (3 tests)
  - App lifecycle
  - Scene management
  - Window coordination

#### 1.4 CI/CD Setup
- Configure code coverage tracking
- Set up test running in CI pipeline
- Add test badges to README

**Estimated Effort**: 60 hours

---

### Phase 2: Persistence & Sync (Weeks 5-8) - 50 tests

**Priority: HIGH**

#### 2.1 File Persistence Tests
- **OutlinePersistenceTests.swift** (8 tests)
  - Save/load round-trips
  - File format compatibility
  - Corruption recovery
  - Large file handling (50k+ rows)

- **EncryptionTests.swift** (6 tests)
  - Encrypt/decrypt cycles
  - Lock/unlock operations
  - Key management
  - Migration from unencrypted

#### 2.2 Sync & Merge Tests (Most Critical!)
- **CloudKitManagerTests.swift** (8 tests)
  - Upload/download operations
  - Change tracking
  - Network error handling
  - Retry logic

- **CloudKitMergeTests.swift** (12 tests)
  - 3-way merge correctness
  - Conflict resolution
  - Concurrent edits handling
  - Sync state consistency

- **FileSyncTests.swift** (6 tests)
  - Local file watching
  - External changes detection
  - Conflict handling

#### 2.3 App-Level Tests
- **MainCoordinatorTests.swift** (5 tests)
  - Document switching
  - Scene transitions
  - State preservation

- **DocumentManagementTests.swift** (5 tests)
  - Create/open/delete documents
  - Recent documents
  - Document import

**Estimated Effort**: 80 hours

---

### Phase 3: Search & Query (Weeks 9-12) - 30 tests

**Priority: HIGH**

#### 3.1 Search Tests
- **SearchTests.swift** (15 tests)
  - Full-text search
  - Tag search
  - Regular expression search
  - Search result pagination
  - Performance (1000+ results)

#### 3.2 Filtering & Sorting
- **FilteringTests.swift** (8 tests)
  - Filter by complete status
  - Filter by tags
  - Combined filters
  - Filter performance

#### 3.3 Collections View Tests
- **CollectionsTests.swift** (7 tests)
  - Collection creation/management
  - Dynamic filtering
  - Search within collections

**Estimated Effort**: 50 hours

---

### Phase 4: Import/Export & Data Migration (Weeks 13-16) - 35 tests

**Priority: MEDIUM**

#### 4.1 Expand Existing Tests
- **OPMLImportTests.swift** (Expand: +10 tests)
  - Malformed OPML handling
  - Large files (500k+ nodes)
  - Special characters/encoding
  - Nested structures
  - Import with existing documents

- **OPMLExportTests.swift** (Expand: +10 tests)
  - Export completeness
  - Round-trip fidelity
  - Encoding handling
  - Large outlines

#### 4.2 New Export Formats
- **MarkdownExportTests.swift** (8 tests)
  - Markdown rendering
  - Link generation
  - Table of contents
  - Code block handling

- **OutlineMLExportTests.swift** (5 tests)
  - Plain text export
  - HTML export with styling

#### 4.3 Migration Tests
- **MigrationTests.swift** (2 tests)
  - Legacy format detection
  - Transparent migration
  - Data preservation

**Estimated Effort**: 55 hours

---

### Phase 5: UI & Integration Tests (Weeks 17-20) - 40 tests

**Priority: MEDIUM-HIGH**

#### 5.1 Editor Integration Tests
- **EditorFlowTests.swift** (12 tests)
  - Text input flow
  - Row manipulation sequences
  - Undo/redo chains
  - Search and replace
  - Copy/paste operations
  - Drag and drop

#### 5.2 Multi-Outline Operations
- **MultiOutlineTests.swift** (8 tests)
  - Switch between outlines
  - Cross-outline links
  - Multi-window editing (Mac)
  - State synchronization

#### 5.3 Snapshot Tests
- **EditorViewSnapshotTests.swift** (10 tests)
  - Various text formatting
  - Different row depths
  - Search highlighting
  - Dark mode rendering

- **CollectionsViewSnapshotTests.swift** (6 tests)
  - Different layouts
  - Empty states
  - Loading states

- **SettingsViewSnapshotTests.swift** (4 tests)
  - Appearance variations
  - Content size variations

**Estimated Effort**: 65 hours

---

### Phase 6: AppIntents & Automation (Weeks 21-24) - 25 tests

**Priority: LOW-MEDIUM**

#### 6.1 AppIntents Tests
- **AppIntentsTests.swift** (12 tests)
  - Create row intent
  - Get rows intent
  - Edit rows intent
  - Search intent
  - Various parameter combinations

#### 6.2 Shortcuts Integration
- **ShortcutsIntegrationTests.swift** (8 tests)
  - Common workflows
  - Parameter passing
  - Return value handling

#### 6.3 Automations
- **AutomationTests.swift** (5 tests)
  - Auto-tagging
  - Scheduled operations
  - Trigger conditions

**Estimated Effort**: 40 hours

---

### Phase 7: Utilities & Edge Cases (Weeks 25-26) - 30 tests

**Priority: MEDIUM**

#### 7.1 VinUtility Tests
- **StringExtensionTests.swift** (6 tests)
- **DateFormatTests.swift** (4 tests)
- **FileOperationTests.swift** (6 tests)
- **URLHandlingTests.swift** (4 tests)
- **NotificationTests.swift** (4 tests)
- **UtilityTests.swift** (6 tests)

#### 7.2 Error Handling
- **ErrorHandlingTests.swift** (8 tests)
  - Various error conditions
  - User-facing error messages
  - Recovery strategies

**Estimated Effort**: 40 hours

---

## Test Coverage Goals by Module

### VinOutlineKit (Core)
```
Current:  ~25% coverage
Target:   95%+ coverage
Gap:      All persistence, sync, search, advanced features
Tests:    150+

Priority Areas:
1. CloudKit merge logic (most critical!)
2. File persistence
3. Search/filtering
4. Command edge cases
5. Data model invariants
```

### Zavala App (UI Layer)
```
Current:  0% coverage
Target:   60%+ coverage
Gap:      All UI and integration
Tests:    50+

Priority Areas:
1. Editor workflows
2. Document management
3. State transitions
4. AppIntents
5. Settings/preferences
```

### VinMarkdown
```
Current:  ~40% coverage
Target:   80%+ coverage
Gap:      Parser edge cases, rendering
Tests:    20+
```

### VinUtility
```
Current:  0% coverage
Target:   75%+ coverage
Gap:      All utility functions
Tests:    40+
```

---

## Testing Best Practices

### 1. Test Organization
- **One file per class** or feature area
- **Group related tests** with MARK comments
- **Use descriptive test names** with @ annotation
- **Keep setup minimal** - use factory methods in base class

### 2. Use Swift Testing Framework
```swift
@Test("Describes what is being tested")
func testSomething() async throws {
    // Given
    let setup = prepareTest()
    
    // When
    let result = try await setup.doSomething()
    
    // Then
    #expect(result == expected)
}
```

### 3. Fixtures & Test Data
- Store OPML fixtures in `Resources/` folder
- Create builder/factory methods for complex objects
- Use deterministic UUIDs for reproducibility
- Create `TestDataBuilder` class for common scenarios

### 4. Async Testing
- Use `async throws` for async operations
- Use `#require()` to assert non-nil values
- Set reasonable timeouts for network operations
- Use `@MainActor` where needed

### 5. Snapshot Testing
```swift
@Test("Editor renders correctly")
func editorSnapshot() throws {
    let vc = EditorViewController(outline: testOutline)
    assertSnapshot(matching: vc, as: .image)
}
```

### 6. Performance Testing
```swift
@Test("Handles large outlines", arguments: [1000, 10000, 50000])
func largeOutlinePerformance(rowCount: Int) throws {
    measure {
        let outline = createOutlineWithRows(rowCount)
        // measure time
    }
}
```

---

## Tools & Dependencies

### Core Testing
- **Swift Testing** (built-in, already using)
- **XCTest** (for UI tests only)

### Supporting Libraries
```swift
// In Package.swift
.testTarget(
    name: "ZavalaTests",
    dependencies: [
        "Zavala",
        "SnapshotTesting",  // For UI snapshot tests
        "Nimble",           // Better assertions (optional)
    ]
)
```

### Code Coverage
- **Xcode built-in coverage** (via .xctestplan)
- **Codecov.io integration** (CI)
- Target: 70%+ overall, 90%+ for critical paths

---

## CI/CD Integration

### GitHub Actions Workflow
```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v2
      - name: Run Tests
        run: |
          xcodebuild test \
            -project Zavala.xcodeproj \
            -testPlan Zavala \
            -destination 'platform=iOS Simulator,name=iPhone 15'
      - name: Upload Coverage
        uses: codecov/codecov-action@v2
        with:
          files: ./coverage.xml
```

### Test Requirements
- **All tests must pass** before merge to main
- **Code coverage must not decrease**
- **New code must have 80%+ coverage**
- **Critical paths must have 95%+ coverage**

---

## Estimated Timeline & Resources

### Schedule
```
Phase 1 (Foundation):      Weeks 1-4    (40 tests)    60 hours
Phase 2 (Persistence):     Weeks 5-8    (50 tests)    80 hours
Phase 3 (Search):          Weeks 9-12   (30 tests)    50 hours
Phase 4 (Import/Export):   Weeks 13-16  (35 tests)    55 hours
Phase 5 (UI/Integration):  Weeks 17-20  (40 tests)    65 hours
Phase 6 (AppIntents):      Weeks 21-24  (25 tests)    40 hours
Phase 7 (Utilities):       Weeks 25-26  (30 tests)    40 hours

Total: 6 months, 250 tests, ~390 hours
```

### Resource Allocation
- **1 FTE Junior Developer** (phases 1-7, learning oriented)
- **0.5 FTE Senior Developer** (architecture, critical tests, review)
- **0.25 FTE QA** (test planning, manual validation)

### Realistic Timeline
- With 1 developer: 6-8 months
- With 2 developers: 3-4 months
- Focus on Phase 1 + Phase 2 first (most critical)

---

## Success Metrics

### Quantitative
- ✅ 250+ automated tests
- ✅ 70%+ overall code coverage
- ✅ 95%+ coverage for critical paths (sync, persistence, commands)
- ✅ 0 test flakiness (100% reliability)
- ✅ CI/CD integration with gating

### Qualitative
- ✅ Developer confidence in refactoring
- ✅ Faster bug fix turnaround
- ✅ Clearer API contracts
- ✅ Better documentation (tests are examples)

### Regression Prevention
- ✅ No critical sync bugs for 6 months
- ✅ No file corruption incidents
- ✅ No data loss in merges

---

## Risk Mitigation

### Risk: Test Maintenance Burden
**Mitigation:**
- Avoid over-testing implementation details
- Use snapshot tests sparingly (UI only)
- Keep tests focused and independent
- Regular test refactoring

### Risk: Slow Test Suite
**Mitigation:**
- Profile tests, aim for < 10s total run time
- Parallelize independent test execution
- Use mocks for slow operations (network, disk)
- Separate unit vs. integration tests

### Risk: Difficult to Test Code
**Mitigation:**
- Refactor untestable code early
- Dependency injection for all external dependencies
- Small, focused classes and functions
- Identify "test debt" and prioritize fixes

---

## Getting Started: Week 1 Checklist

- [ ] **Set up test target** in Xcode
- [ ] **Create base test case** extending VOKTestCase
- [ ] **Create first OutlineTests.swift** (8 tests)
- [ ] **Create RowTests.swift** (12 tests)
- [ ] **Configure code coverage** in .xctestplan
- [ ] **Set up CI workflow** (GitHub Actions)
- [ ] **Document test patterns** in TESTING.md
- [ ] **Run baseline** - establish current coverage %
- [ ] **Team training** - review Swift Testing framework
- [ ] **Create test matrix** - by feature/priority

---

## File Structure Template

### Test Base Class
Create: `Zavala/Tests/Unit/ZavalaTestCase.swift`

```swift
import Foundation
import Testing
@testable import Zavala
@testable import VinOutlineKit

class ZavalaTestCase {
    func buildMockAppDelegate() -> AppDelegate {
        // Setup mock
    }
    
    func buildMockMainCoordinator() -> MainCoordinator {
        // Setup mock
    }
    
    func waitForExpectation(_ duration: TimeInterval = 1.0) {
        // Helper for async operations
    }
}
```

### Sample Test File Structure

```swift
import Testing
@testable import Zavala

final class SampleTests: ZavalaTestCase {
    
    @Test("Happy path scenario")
    func testHappyPath() async throws {
        // Given
        let input = prepareInput()
        
        // When
        let result = try await doSomething(input)
        
        // Then
        #expect(result == expected)
    }
    
    @Test("Edge case")
    func testEdgeCase() throws {
        // Test edge case
    }
    
    @Test("Error handling")
    func testErrorHandling() {
        #expect(throws: SomeError.self) {
            try problematicOperation()
        }
    }
}
```

---

## Appendix: Test Categories Checklist

### Unit Tests
- [ ] Data model creation/mutation
- [ ] Command execution/undo
- [ ] Persistence (save/load)
- [ ] Search/filter logic
- [ ] String/formatting utilities
- [ ] Encryption/decryption

### Integration Tests
- [ ] Multi-command workflows
- [ ] File I/O + sync
- [ ] CloudKit operations
- [ ] Import/export round-trips
- [ ] Cross-outline operations

### Snapshot Tests
- [ ] Editor rendering (various states)
- [ ] Collection views
- [ ] Settings/preferences
- [ ] Dark/light mode

### Performance Tests
- [ ] Large outline handling (50k rows)
- [ ] Search performance (1000+ results)
- [ ] Import/export large files
- [ ] Sync with many changes

### Security Tests
- [ ] Encryption/decryption
- [ ] Lock/unlock operations
- [ ] Credential handling
- [ ] File permission checks

---

## Conclusion

This comprehensive test plan will transform Zavala from an untested codebase to a well-tested, maintainable application. Prioritizing the critical sync and persistence logic (Phase 2) will provide the highest value immediately, while subsequent phases build comprehensive coverage.

**Start with Phase 1 & 2 (90 tests in ~8 weeks) to establish the testing culture and catch the highest-impact bugs.**
