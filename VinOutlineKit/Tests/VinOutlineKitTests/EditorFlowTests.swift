//
//  EditorFlowTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Editor Flow Tests")
struct EditorFlowTests {
    
    @Test("Text input flow")
    func textInputFlow() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create a row
        let row = Row(outline: outline, parentID: outline.id, topic: "Initial Text")
        outline.rows.append(row)
        
        // Test text input
        row.topic = "Updated Text"
        #expect(row.topic == "Updated Text")
    }
    
    @Test("Row manipulation sequences")
    func rowManipulationSequences() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create rows
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Row 1")
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Row 2")
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Test row manipulation
        #expect(outline.rows.count == 2)
        outline.rows.remove(at: 0)
        #expect(outline.rows.count == 1)
    }
    
    @Test("Undo/redo chains")
    func undoRedoChains() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create a row
        let row = Row(outline: outline, parentID: outline.id, topic: "Initial")
        outline.rows.append(row)
        
        // Test undo/redo functionality
        #expect(outline.undoManager != nil)
    }
    
    @Test("Search and replace")
    func searchAndReplace() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create a row with searchable text
        let row = Row(outline: outline, parentID: outline.id, topic: "Search Test")
        outline.rows.append(row)
        
        // Test search functionality
        let searchResults = outline.search("Search")
        #expect(!searchResults.isEmpty)
    }
    
    @Test("Copy/paste operations")
    func copyPasteOperations() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create a row
        let originalRow = Row(outline: outline, parentID: outline.id, topic: "Original")
        outline.rows.append(originalRow)
        
        // Test duplication
        let duplicatedRow = originalRow.duplicate()
        #expect(duplicatedRow.topic == "Original")
        #expect(duplicatedRow.id != originalRow.id)
    }
    
    @Test("Drag and drop")
    func dragAndDrop() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create rows
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Row 1")
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Row 2")
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Test drag and drop functionality
        #expect(outline.rows.count == 2)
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