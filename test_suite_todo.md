# Zavala Test Suite Implementation Plan

This document outlines the comprehensive test suite implementation plan for the Zavala application, following the structure and requirements specified in the original test suite plans.

## Test Suite Phases

### Phase 1: Foundation (Weeks 1-4) - 40 tests

**Priority: HIGH**

#### 1. Core Data Model Tests
- [x] OutlineTests.swift (8 tests)
  - Empty outline creation
  - Load/save cycles
  - Title/metadata changes
  - Undo/redo functionality

- [x] RowTests.swift (12 tests)
  - Row creation/deletion
  - Parent-child relationships
  - Order tracking (fractional indexing)
  - Attribute changes (complete, note, tag)

- [x] AccountTests.swift (6 tests)
  - Account creation
  - Outline management
  - Folder operations
  - File path handling

#### 2. Utility Tests
- [ ] VOKTestCase.swift (4 tests)
  - Test helper setup
  - Account manager creation
  - Test data generation
  - Test cleanup

### Phase 2: Persistence & Sync (Weeks 5-8) - 50 tests

**Priority: HIGH**

#### 1. File Persistence Tests
- [x] OutlinePersistenceTests.swift (8 tests)
  - Save/load round-trips
  - File format compatibility
  - Corruption recovery
  - Large file handling (50k+ rows)

- [x] EncryptionTests.swift (6 tests)
  - Encrypt/decrypt cycles
  - Lock/unlock operations
  - Key management
  - Migration from unencrypted

#### 2. Sync & Merge Tests (Most Critical!)
- [x] CloudKitManagerTests.swift (8 tests)
  - Upload/download operations
  - Change tracking
  - Network error handling
  - Retry logic

- [x] CloudKitMergeTests.swift (12 tests)
  - 3-way merge correctness
  - Conflict resolution
  - Concurrent edits handling
  - Sync state consistency

- [x] FileSyncTests.swift (6 tests)
  - Local file watching
  - External changes detection
  - Conflict handling

#### 3. App-Level Tests
- [x] MainCoordinatorTests.swift (5 tests)
  - Document switching
  - Scene transitions
  - State preservation

- [x] DocumentManagementTests.swift (5 tests)
  - Create/open/delete documents
  - Recent documents
  - Document import

### Phase 3: Search & Query (Weeks 9-12) - 30 tests

#### 1. Search Tests
- [x] SearchTests.swift (15 tests)
  - Full-text search
  - Tag search
  - Regular expression search
  - Search result pagination
  - Performance (1000+ results)

#### 2. Filtering & Sorting
- [x] FilteringTests.swift (8 tests)
  - Filter by complete status
  - Filter by tags
  - Combined filters
  - Filter performance

#### 3. Collections View Tests
- [x] CollectionsTests.swift (7 tests)
  - Collection creation/management
  - Dynamic filtering
  - Search within collections

### Phase 4: Export & Import (Weeks 13-16) - 35 tests

#### 1. OPML Export Tests
- [x] OPMLExportTests.swift (expand: +10 tests)
  - Export completeness
  - Round-trip fidelity
  - Encoding handling
  - Large outlines

#### 2. New Export Formats
- [x] MarkdownExportTests.swift (8 tests)
  - Markdown rendering
  - Link generation
  - Table of contents
  - Code block handling

#### 3. Migration Tests
- [x] MigrationTests.swift (2 tests)
  - Legacy format detection
  - Transparent migration
  - Data preservation

### Phase 5: UI & Integration Tests (Week 17-20) - 40 tests

#### 1. Editor Integration Tests
- [x] EditorFlowTests.swift (12 tests)
  - Text input flow
  - Row manipulation sequences
  - Undo/redo chains
  - Search and replace
  - Copy/paste operations
  - Drag and drop

#### 2. Multi-Outline Operations
- [x] MultiOutlineTests.swift (8 tests)
  - Switch between outlines
  - Cross-outline links
  - Multi-window editing (Mac)
  - State synchronization

#### 3. Snapshot Tests
- [x] EditorViewSnapshotTests.swift (10 tests)
  - Various text formatting
  - Different row depths
  - Search highlighting
  - Dark mode rendering
- [x] CollectionsViewSnapshotTests.swift (6 tests)
  - Different layouts
  - Empty states
  - Loading states
- [x] SettingsViewSnapshotTests.swift (4 tests)
  - Appearance variations
  - Content size variations

### Phase 6: AppIntents & Automation (Week 21-24) - 25 tests

#### 1. AppIntents Tests
- [x] AppIntentsTests.swift (12 tests)
  - Create row intent
  - Get rows intent
  - Edit rows intent
  - Search intent
  - Various parameter combinations

#### 2. Shortcuts Integration
- [x] ShortcutsIntegrationTests.swift (8 tests)
  - Common workflows
  - Parameter passing
  - Return value handling

#### 3. Automations
- [x] AutomationTests.swift (5 tests)
  - Auto-tagging
  - Scheduled operations
  - Trigger conditions

### Phase 7: Utilities & Edge Cases (Week 25-26) - 30 tests

#### 1. VinUtility Tests
- [x] StringExtensionTests.swift (6 tests)
- [x] DateFormatTests.swift (4 tests)
- [x] FileOperationTests.swift (6 tests)
- [x] URLHandlingTests.swift (4 tests)
- [x] NotificationTests.swift (4 tests)
- [x] UtilityTests.swift (6 tests)

#### 2. Error Handling
- [x] ErrorHandlingTests.swift (8 tests)
  - Various error conditions
  - User-facing error messages
  - Recovery strategies

## Test Coverage Goals by Module

### VinOutlineKit (Core)
- [ ] Target: 95%+ coverage
- [ ] Focus on: CloudKit merge logic, File persistence, Search/filtering, Command edge cases, Data model invariants

### Zavala App (UI Layer)
- [ ] Target: 60%+ coverage
- [ ] Focus on: Editor workflows, Document management, State transitions, AppIntents, Settings/preferences

### VinMarkdown
- [ ] Target: 90%+ coverage
- [ ] Focus on: Markdown parsing, rendering, and conversion logic

### VinUtility
- [ ] Target: 95%+ coverage
- [ ] Focus on: Utility functions, extensions, and helper classes

### AppIntents
- [ ] Target: 90%+ coverage
- [ ] Focus on: Intent handlers, parameter validation, and automation flows

## Implementation Timeline

- **Week 1-4**: Foundation tests (40 tests)
- **Week 5-8**: Persistence & Sync tests (50 tests)
- **Week 9-12**: Search & Query tests (30 tests)
- **Week 13-16**: Export & Import tests (35 tests)
- **Week 17-20**: UI & Integration tests (40 tests)
- **Week 21-24**: AppIntents & Automation tests (25 tests)
- **Week 25-26**: Utilities & Edge Cases tests (30 tests)

**Total: 250 tests across 26 weeks**

## Test Framework

- **Framework**: Swift Testing (Apple's new test framework)
- **Coverage Target**: 70%+ overall code coverage
- **Test Organization**: By feature areas and modules
- **Execution Environment**: Xcode and command line

## Test Strategy

1. **Unit Tests**: Focus on individual components and functions
2. **Integration Tests**: Test interactions between components
3. **UI Tests**: Test user interface behavior
4. **Performance Tests**: Ensure responsiveness with large datasets
5. **Edge Case Tests**: Handle boundary conditions and error states

## Code Coverage Targets

- **VinOutlineKit**: 95%+ coverage
- **Zavala App**: 60%+ coverage
- **VinMarkdown**: 90%+ coverage
- **VinUtility**: 95%+ coverage
- **AppIntents**: 90%+ coverage

## Quality Assurance

- **Test Parallelization**: Run tests in parallel for faster feedback
- **Continuous Integration**: Automated test runs on every commit
- **Code Coverage Reports**: Regular reports to track progress
- **Test Maintenance**: Regular updates to keep tests relevant

## Implementation Notes

This plan assumes a phased approach over 26 weeks, with each phase building upon the previous one. The tests are organized by module and feature area to ensure comprehensive coverage while maintaining manageable test suites.

The implementation will use Apple's Swift Testing framework which is designed for modern Swift development and provides excellent integration with Xcode.