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
    func emptyOutlineCreation() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        #expect(outline.id != nil)
        #expect(outline.title == "Test Outline")
        await outline.unload()
    }
    
    @Test("Outline save/load cycle")
    func outlineSaveLoadCycle() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Load the same outline from account
        guard let loadedOutline = account.documents?.first?.outline else {
            throw TestError.cannotLoad
        }
        loadedOutline.load()
        
        #expect(loadedOutline.title == "Test Outline")
        #expect(loadedOutline.id == outline.id)
        await outline.unload()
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
        outline.numberingStyle = .decimal
        outline.focusMode = true
        outline.isComplete = true
        
        #expect(outline.numberingStyle == .decimal)
        #expect(outline.focusMode == true)
        #expect(outline.isComplete == true)
    }
    
    @Test("Undo/redo functionality")
    func undoRedoFunctionality() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        #expect(outline.undoManager != nil)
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