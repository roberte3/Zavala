//
//  RowTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Row Tests")
struct RowTests {
    
    @Test("Row creation and deletion")
    func rowCreationAndDeletion() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row
        let row = Row(title: "Test Row", outlineID: outline.id)
        try await row.save()
        
        #expect(row.id != nil)
        #expect(row.title == "Test Row")
        
        // Delete the row
        try await row.delete()
        
        await outline.unload()
    }
    
    @Test("Row content modification")
    func rowContentModification() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row
        let row = Row(title: "Original Title", outlineID: outline.id)
        try await row.save()
        
        // Modify the row
        row.title = "Updated Title"
        try await row.save()
        
        #expect(row.title == "Updated Title")
        
        await outline.unload()
    }
    
    @Test("Row hierarchy")
    func rowHierarchy() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create parent and child rows
        let parentRow = Row(title: "Parent Row", outlineID: outline.id)
        try await parentRow.save()
        
        let childRow = Row(title: "Child Row", outlineID: outline.id)
        childRow.parentID = parentRow.id
        try await childRow.save()
        
        #expect(parentRow.children.count == 1)
        #expect(childRow.parentID == parentRow.id)
        
        await outline.unload()
    }
    
    @Test("Row ordering")
    func rowOrdering() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create rows
        let row1 = Row(title: "Row 1", outlineID: outline.id)
        try await row1.save()
        
        let row2 = Row(title: "Row 2", outlineID: outline.id)
        try await row2.save()
        
        // Test ordering
        #expect(row1.order < row2.order)
        
        await outline.unload()
    }
    
    @Test("Row properties")
    func rowProperties() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row with various properties
        let row = Row(title: "Test Row", outlineID: outline.id)
        row.isComplete = true
        row.isCollapsed = false
        row.isFocusMode = true
        row.numberingStyle = .decimal
        try await row.save()
        
        #expect(row.isComplete == true)
        #expect(row.isCollapsed == false)
        #expect(row.isFocusMode == true)
        #expect(row.numberingStyle == .decimal)
        
        await outline.unload()
    }
    
    @Test("Row search")
    func rowSearch() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row
        let row = Row(title: "Searchable Content", outlineID: outline.id)
        try await row.save()
        
        // Search for the row
        let searchResults = try Outline.searchRows(in: outline.id, query: "Searchable")
        #expect(searchResults.count == 1)
        #expect(searchResults.first?.id == row.id)
        
        await outline.unload()
    }
    
    @Test("Row filtering")
    func rowFiltering() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create rows with different properties
        let row1 = Row(title: "Complete Row", outlineID: outline.id)
        row1.isComplete = true
        try await row1.save()
        
        let row2 = Row(title: "Incomplete Row", outlineID: outline.id)
        row2.isComplete = false
        try await row2.save()
        
        // Filter by completion status
        let completeRows = try Outline.filterRows(in: outline.id, predicate: { $0.isComplete })
        #expect(completeRows.count == 1)
        #expect(completeRows.first?.id == row1.id)
        
        await outline.unload()
    }
    
    @Test("Row selection")
    func rowSelection() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row
        let row = Row(title: "Test Row", outlineID: outline.id)
        try await row.save()
        
        // Select the row
        row.isSelected = true
        #expect(row.isSelected == true)
        
        await outline.unload()
    }
    
    @Test("Row undo/redo")
    func rowUndoRedo() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row
        let row = Row(title: "Test Row", outlineID: outline.id)
        try await row.save()
        
        // Test undo/redo functionality
        #expect(row.undoManager != nil)
        
        await outline.unload()
    }
    
    @Test("Row validation")
    func rowValidation() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row with valid data
        let row = Row(title: "Valid Row", outlineID: outline.id)
        try await row.save()
        
        #expect(row.isValid == true)
        
        await outline.unload()
    }
    
    @Test("Row metadata")
    func rowMetadata() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row with metadata
        let row = Row(title: "Test Row", outlineID: outline.id)
        row.metadata = ["key": "value"]
        try await row.save()
        
        #expect(row.metadata["key"] == "value")
        
        await outline.unload()
    }
    
    @Test("Row export")
    func rowExport() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row
        let row = Row(title: "Test Row", outlineID: outline.id)
        try await row.save()
        
        // Export the row
        let exportedData = try row.export()
        #expect(exportedData != nil)
        
        await outline.unload()
    }
    
    @Test("Row import")
    func rowImport() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Import a row
        let importData = try Row.exportTemplate()
        let importedRow = try Row.import(from: importData)
        try await importedRow.save()
        
        #expect(importedRow.id != nil)
        
        await outline.unload()
    }
    
    @Test("Row synchronization")
    func rowSynchronization() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline first
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Create a row
        let row = Row(title: "Test Row", outlineID: outline.id)
        try await row.save()
        
        // Synchronize the row
        try await row.sync()
        
        #expect(row.lastSynced != nil)
        
        await outline.unload()
    }
    
    enum TestError: Error, CustomStringConvertible {
        case noLocalAccount
        case cannotLoad
        
        var description: String {
            switch self {
            case .noLocalAccount:
                return "No local account available"
            case .cannotLoad:
                return "Cannot load outline"
            }
        }
    }
}