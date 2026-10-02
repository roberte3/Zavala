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
    func rowCreationAndDeletion() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create a row
        let row = Row(outline: outline, parentID: outline.id, topic: "Test Row")
        #expect(row.topic == "Test Row")
        #expect(row.id != nil)
        
        // Add to outline
        outline.rows.append(row)
        #expect(outline.rows.count == 1)
        
        // Delete row
        outline.rows.remove(at: 0)
        #expect(outline.rows.count == 0)
    }
    
    @Test("Row parent-child relationships")
    func rowParentChildRelationships() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create parent row
        let parentRow = Row(outline: outline, parentID: outline.id, topic: "Parent Row")
        outline.rows.append(parentRow)
        
        // Create child row
        let childRow = Row(outline: outline, parentID: parentRow.id, topic: "Child Row")
        #expect(childRow.parentID == parentRow.id)
        #expect(parentRow.children.count == 1)
    }
    
    @Test("Row expansion/collapse state")
    func rowExpansionCollapseState() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let row = Row(outline: outline, parentID: outline.id, topic: "Test Row")
        #expect(row.isExpanded == true)
        
        row.isExpanded = false
        #expect(row.isExpanded == false)
        
        row.isExpanded = true
        #expect(row.isExpanded == true)
    }
    
    @Test("Row completion state")
    func rowCompletionState() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let row = Row(outline: outline, parentID: outline.id, topic: "Test Row")
        #expect(row.isComplete == false)
        
        row.isComplete = true
        #expect(row.isComplete == true)
        
        row.isComplete = false
        #expect(row.isComplete == false)
    }
    
    @Test("Row topic and note management")
    func rowTopicAndNoteManagement() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let row = Row(outline: outline, parentID: outline.id, topic: "Test Row")
        
        // Test topic changes
        row.topic = "Updated Topic"
        #expect(row.topic == "Updated Topic")
        
        // Test note management
        row.note = "Test Note"
        #expect(row.note == "Test Note")
        
        row.note = nil
        #expect(row.note == nil)
    }
    
    @Test("Row text attributes")
    func rowTextAttributes() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let row = Row(outline: outline, parentID: outline.id, topic: "Test Row")
        
        // Test text attributes
        row.bold = true
        #expect(row.bold == true)
        
        row.italic = true
        #expect(row.italic == true)
        
        row.link = "https://example.com"
        #expect(row.link == "https://example.com")
    }
    
    @Test("Row ordering with fractional indexing")
    func rowOrderingWithFractionalIndexing() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create rows
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Row 1")
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Row 2")
        let row3 = Row(outline: outline, parentID: outline.id, topic: "Row 3")
        
        outline.rows.append(row1)
        outline.rows.append(row2)
        outline.rows.append(row3)
        
        #expect(outline.rows.count == 3)
        #expect(outline.rows[0].topic == "Row 1")
        #expect(outline.rows[1].topic == "Row 2")
        #expect(outline.rows[2].topic == "Row 3")
    }
    
    @Test("Row search within outline")
    func rowSearchWithinOutline() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let row = Row(outline: outline, parentID: outline.id, topic: "Test Row")
        outline.rows.append(row)
        
        // Test search on row
        let searchResults = row.search("Test")
        #expect(!searchResults.isEmpty)
    }
    
    @Test("Row duplication")
    func rowDuplication() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let originalRow = Row(outline: outline, parentID: outline.id, topic: "Original Row")
        outline.rows.append(originalRow)
        
        // Duplicate the row
        let duplicatedRow = originalRow.duplicate()
        #expect(duplicatedRow.topic == "Original Row")
        #expect(duplicatedRow.id != originalRow.id)
    }
    
    enum TestError: Error, CustomStringConvertible {
        case noLocalAccount
        
        var description: String {
            switch self {
            case .noLocalAccount:
                return "No local account available"
            }
        }
    }
}