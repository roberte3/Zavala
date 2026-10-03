# Tests Needing Changes

This document lists all tests that need to be modified or corrected based on the actual API and test patterns in this project.

## Critical Issues

### 1. Async/Await Misuse in Persistence Tests

**Files affected:**
- `VinOutlineKit/Tests/VinOutlineKitTests/OutlinePersistenceTests.swift`
- `VinOutlineKit/Tests/VinOutlineKitTests/OutlineTests.swift`
- `VinOutlineKit/Tests/VinOutlineKitTests/FileOperationTests.swift`
- `VinOutlineKit/Tests/VinOutlineKitTests/FileSyncTests.swift`

**Issue:** Tests are calling `try outline.save()` but the actual method signature is `public func save() async`. The `save()` method is async and must be awaited.

**Current code (WRONG):**
```swift
@Test("Save/load round-trips")
func saveLoadRoundTrips() throws {
    let outline = Outline(...)
    try outline.save()  // ❌ WRONG: save() is async, must use 'await'
    let loadedOutline = try Outline.load(outline.id)  // ❌ WRONG: No such method exists
}
```

**Needed changes:**
- Change test signature from `throws` to `async throws`
- Use `try await outline.save()`
- Replace `Outline.load(id:)` with proper load pattern
- Must call `outline.incrementBeingViewedCount()` before using
- Must call `outline.load()` to load the file data
- Use proper resource cleanup with `outline.unload()`

**Example correction:**
```swift
@Test("Save/load round-trips")
func saveLoadRoundTrips() async throws {
    let accountManager = VOKTestHelper.buildAccountManager()
    defer { VOKTestHelper.deleteAccountManager(accountManager) }
    
    guard let account = accountManager.localAccount else {
        throw TestError.noLocalAccount
    }
    
    let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
    outline.incrementBeingViewedCount()
    try await outline.save()  // ✓ CORRECT
    
    // Load the same outline from account
    guard let loadedOutline = account.documents?.first?.outline else {
        throw TestError.cannotLoad
    }
    loadedOutline.load()
    
    #expect(loadedOutline.title == "Test Outline")
    await outline.unload()
}
```

### 2. Missing Outline Load/Save Implementation

**Files affected:**
- `OutlinePersistenceTests.swift` (lines 28, 41, 51, 71, 96)
- `OutlineTests.swift` (lines 39, 41)
- `FileOperationTests.swift` (lines 43)

**Issue:** Tests call `Outline.load(outline.id)` but this static method doesn't exist. The `Outline.load()` is an instance method, not a class method.

**Needed changes:**
- Remove calls to non-existent `Outline.load(id:)` method
- Load outlines through the account that owns them
- Or use `VOKTestHelper.loadOutline()` which properly handles loading with resource setup

### 3. Async Resource Loading Not Awaited

**Files affected:**
- `ZavalaTests/Unit/DocumentManagementTests.swift`
- `ZavalaTests/Unit/MainCoordinatorTests.swift`
- Tests using `VOKTestHelper.loadOutline()`

**Issue:** Many tests call `loadOutline()` which is marked `async` but don't properly await or handle async operations.

**Needed changes:**
- Mark tests as `async throws`
- Use `try await` when calling async helper methods
- Handle the async lifecycle properly

## High Priority Issues

### 4. Placeholder Tests with No Real Assertions

**Files affected:**
- `ZavalaTests/ZavalaTests.swift` (line 20)
- `ZavalaTests/Unit/DocumentManagementTests.swift` (multiple lines)
- `ZavalaTests/Unit/MainCoordinatorTests.swift` (multiple lines)
- `EditorViewSnapshotTests.swift` (line 88)
- `FileOperationTests.swift` (line 98)
- `NotificationTests.swift`
- `StringExtensionTests.swift`
- `UtilityTests.swift`
- `URLHandlingTests.swift`
- `ErrorHandlingTests.swift`
- `MigrationTests.swift`
- `AutomationTests.swift`

**Issue:** Tests contain only `#expect(true)` with no real test logic.

**Example:**
```swift
@Test("Example test - verify basic functionality")
func example() async throws {
    #expect(true, "This is a placeholder test")  // ❌ Not testing anything
}
```

**Needed changes:**
- Implement actual test logic
- Make real assertions about functionality
- Remove if the feature is not ready to test

### 5. Snapshot Tests Not Using Snapshot Framework

**Files affected:**
- `EditorViewSnapshotTests.swift`
- `CollectionsViewSnapshotTests.swift`
- `SettingsViewSnapshotTests.swift`

**Issue:** Tests named "snapshot tests" don't use any actual snapshot testing framework (like SnapshotTesting library). They just make simple assertions about test data.

**Current code:**
```swift
@Test("Various text formatting")
func variousTextFormatting() throws {
    // ... setup code ...
    #expect(row1.bold == true)  // ❌ This is not a snapshot test
    #expect(row2.italic == true)
}
```

**Needed changes:**
- Either implement real snapshot testing with a snapshot framework
- Or rename tests to reflect what they actually test (e.g., "TextFormattingTests")
- Implement actual UI testing if snapshots are needed

### 6. File Operations Not Actually Testing File I/O

**Files affected:**
- `FileOperationTests.swift` (all tests)
- `FileSyncTests.swift` (all tests)

**Issue:** Tests are named for file operations but don't actually verify file system operations. They just check that objects exist in memory.

**Example:**
```swift
@Test("File creation")
func fileCreation() throws {
    let outline = Outline(...)
    try outline.save()  // ❌ Async not awaited
    #expect(outline.id != nil)  // ❌ Not checking if file was created on disk
}
```

**Needed changes:**
- Actually check if files exist on the filesystem
- Verify file contents after save operations
- Test file coordination with NSFileCoordinator
- Check file modification dates

**Proper implementation:**
```swift
@Test("File creation")
func fileCreation() async throws {
    let accountManager = VOKTestHelper.buildAccountManager()
    defer { VOKTestHelper.deleteAccountManager(accountManager) }
    
    guard let account = accountManager.localAccount else {
        throw TestError.noLocalAccount
    }
    
    let outline = Outline(parentID: .account(account.id.accountID), title: "Test")
    outline.incrementBeingViewedCount()
    try await outline.save()
    
    // ✓ Actually verify the file exists
    let fileURL = account.folder.appendingPathComponent("\(outline.id.documentUUID).plist")
    let fileExists = FileManager.default.fileExists(atPath: fileURL.path)
    #expect(fileExists)
    
    await outline.unload()
}
```

### 7. CloudKit Tests Without Proper Mocking

**Files affected:**
- `CloudKitManagerTests.swift`
- `CloudKitMergeTests.swift`

**Issue:** Tests acknowledge CloudKit is platform-dependent but don't properly mock the CloudKit operations. Tests just verify objects can be created.

**Needed changes:**
- Mock CloudKit operations with a mock manager
- Test actual CloudKit sync logic
- Verify error handling for network failures
- Test conflict resolution

## Medium Priority Issues

### 8. Row Methods Called That Don't Exist

**Files affected:**
- `RowTests.swift` (line 211: `originalRow.duplicate()`)
- `EditorFlowTests.swift` (line 117: `originalRow.duplicate()`)
- `RowTests.swift` (line 192: `row.search()`)

**Issue:** Tests call methods that may not exist or have different signatures.

**Needed changes:**
- Verify these methods exist on Row class
- If they don't exist, implement them or update tests
- Use the correct method signatures

### 9. Row Children Access Pattern Incorrect

**Files affected:**
- `RowTests.swift` (line 57: `parentRow.children.count`)
- `EditorViewSnapshotTests.swift` (line 61: `parentRow.children.count`)

**Issue:** Tests access `row.children` property but the Row structure uses a fractional indexing system where parent-child relationships are determined by the `parentID` and `order` fields, not a direct children collection.

**Needed changes:**
- Use outline's row hierarchy methods to find children
- Call `outline.childrenRows(forRow:)` instead

### 10. Async Test Helpers Not Properly Awaited

**Files affected:**
- `ZavalaTestHelper.swift` (lines 97-114: `withAccountManager`, `withOutline`)

**Issue:** While these helpers are properly defined as async, tests need to properly use them with async test patterns.

**Needed changes:**
- Tests using these helpers should be marked `async throws`
- Properly await calls to these helpers

## Low Priority Issues

### 11. Test Error Cases Not Comprehensive

**Files affected:**
- `FileSyncTests.swift` (conflicts, external changes)
- `CloudKitManagerTests.swift` (network errors)
- `FileOperationTests.swift` (file permissions)

**Issue:** Tests don't actually simulate error conditions or verify error handling.

**Needed changes:**
- Add actual error scenarios
- Verify proper error handling and recovery
- Test edge cases

### 12. Resource Cleanup Improvements

**Files affected:**
- All tests using `VOKTestHelper.buildAccountManager()`

**Issue:** While tests use defer for cleanup, there could be issues with concurrent test execution or slow cleanup.

**Needed changes:**
- Ensure all resources are properly released
- Consider test isolation improvements
- Monitor for temporary directory cleanup

### 13. Missing Test Cases

**Functions needing tests:**
- `Outline.search(for:options:)` - Not properly tested
- `Outline.restartSearch()` - Not tested
- File encryption/decryption in persistence
- Fractional indexing edge cases
- Row ordering after rebalancing
- Account switching and document switching
- CloudKit sync conflicts
- Undo/redo operations
- Image file handling
- Tag management across multiple outlines

## Test Files Status Summary

| File | Status | Issues |
|------|--------|--------|
| ZavalaTests.swift | ❌ | Placeholder only |
| DocumentManagementTests.swift | ❌ | All placeholders, needs async |
| MainCoordinatorTests.swift | ❌ | All placeholders |
| OutlinePersistenceTests.swift | ⚠️ | Async issues, incorrect load pattern |
| OutlineTests.swift | ⚠️ | Async issues, incorrect load pattern |
| RowTests.swift | ⚠️ | Children access pattern, may be missing methods |
| FileOperationTests.swift | ❌ | Not testing actual file I/O |
| FileSyncTests.swift | ❌ | Not testing actual file sync |
| CloudKitManagerTests.swift | ⚠️ | Missing proper mocking |
| EditorFlowTests.swift | ⚠️ | Async issues, may be missing methods |
| EditorViewSnapshotTests.swift | ❌ | Not real snapshot tests |
| AppIntentsTests.swift | ⚠️ | Async issues |
| Other tests | ⚠️ | Various async and implementation issues |

## Legend
- ❌ Critical issues requiring substantial rewrite
- ⚠️ Medium issues requiring fixes and implementation
- ✓ Tests are in good shape

## Recommended Action Plan

1. **Phase 1 (Critical):** Fix async/await issues in all persistence tests
2. **Phase 2 (High Priority):** Implement actual test logic replacing placeholders
3. **Phase 3 (High Priority):** Fix file I/O tests to actually verify filesystem operations
4. **Phase 4 (Medium Priority):** Fix Row method calls and property access patterns
5. **Phase 5 (Medium Priority):** Implement snapshot testing properly
6. **Phase 6 (Low Priority):** Add CloudKit mocking and additional edge case tests
