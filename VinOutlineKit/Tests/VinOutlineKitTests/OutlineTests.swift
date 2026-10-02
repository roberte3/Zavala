//
//  OutlineTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Outline Tests")
struct OutlineTests {
    
    @Test("Empty outline creation")
    func emptyOutlineCreation() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        #expect(outline.title == "Test Outline")
        #expect(outline.id != nil)
        #expect(outline.rows.count == 0)
    }
    
    @Test("Outline save/load cycle")
    func outlineSaveLoadCycle() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        try outline.save()
        
        let loadedOutline = try Outline.load(outline.id)
        #expect(loadedOutline.title == "Test Outline")
        #expect(loadedOutline.id == outline.id)
    }
    
    @Test("Outline title change")
    func outlineTitleChange() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Original Title")
        outline.title = "Updated Title"
        #expect(outline.title == "Updated Title")
    }
    
    @Test("Outline metadata changes")
    func outlineMetadataChanges() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Test various metadata properties
        outline.numberingStyle = .decimal
        outline.focusMode = true
        outline.backlinks = true
        
        #expect(outline.numberingStyle == .decimal)
        #expect(outline.focusMode == true)
        #expect(outline.backlinks == true)
    }
    
    @Test("Outline tag management")
    func outlineTagManagement() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Add tags
        let tag1 = Tag(id: UUID(), name: "Tag1")
        let tag2 = Tag(id: UUID(), name: "Tag2")
        
        outline.tags = [tag1, tag2]
        #expect(outline.tags.count == 2)
        #expect(outline.tags.contains(tag1))
        #expect(outline.tags.contains(tag2))
        
        // Remove a tag
        outline.tags = [tag1]
        #expect(outline.tags.count == 1)
        #expect(outline.tags.contains(tag1))
    }
    
    @Test("Outline search functionality")
    func outlineSearchFunctionality() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Test that search returns empty results for empty outline
        let searchResults = outline.search("test")
        #expect(searchResults.isEmpty)
    }
    
    @Test("Outline undo/redo functionality")
    func outlineUndoRedoFunctionality() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        #expect(outline.undoManager != nil)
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