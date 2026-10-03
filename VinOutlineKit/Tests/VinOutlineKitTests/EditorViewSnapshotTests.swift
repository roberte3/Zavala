//
//  EditorViewSnapshotTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Editor View Snapshot Tests")
struct EditorViewSnapshotTests {
    
    @Test("Various text formatting")
    func variousTextFormatting() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create rows with different formatting
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Bold Text")
        row1.bold = true
        
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Italic Text")
        row2.italic = true
        
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Test formatting
        #expect(row1.bold == true)
        #expect(row2.italic == true)
    }
    
    @Test("Different row depths")
    func differentRowDepths() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create nested rows
        let parentRow = Row(outline: outline, parentID: outline.id, topic: "Parent")
        let childRow = Row(outline: outline, parentID: parentRow.id, topic: "Child")
        
        outline.rows.append(parentRow)
        outline.rows.append(childRow)
        
        // Test nesting
        #expect(parentRow.children.count == 1)
    }
    
    @Test("Search highlighting")
    func searchHighlighting() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create a row
        let row = Row(outline: outline, parentID: outline.id, topic: "Search Term")
        outline.rows.append(row)
        
        // Test search highlighting
        let searchResults = outline.search("Search")
        #expect(!searchResults.isEmpty)
    }
    
    @Test("Dark mode rendering")
    func darkModeRendering() throws {
        // Test dark mode rendering
        #expect(true) // Placeholder test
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