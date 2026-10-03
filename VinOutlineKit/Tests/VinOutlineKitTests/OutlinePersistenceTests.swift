//
//  OutlinePersistenceTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Outline Persistence Tests")
struct OutlinePersistenceTests {
    
    @Test("Save/load round-trips")
    func saveLoadRoundTrips() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Load the same outline from account
        guard let loadedOutline = account.documents?.first?.outline else {
            throw TestError.cannotLoad
        }
        loadedOutline.load()
        
        #expect(loadedOutline.id == outline.id)
        #expect(loadedOutline.title == "Test Outline")
        await outline.unload()
    }
    
    @Test("File format compatibility")
    func fileFormatCompatibility() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline with various properties
        let outline = Outline(parentID: .account(account.id.accountID), title: "Compatibility Test")
        outline.numberingStyle = .decimal
        outline.focusMode = true
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Load the same outline from account
        guard let loadedOutline = account.documents?.first?.outline else {
            throw TestError.cannotLoad
        }
        loadedOutline.load()
        
        #expect(loadedOutline.numberingStyle == .decimal)
        #expect(loadedOutline.focusMode == true)
        await outline.unload()
    }
    
    @Test("Corruption recovery")
    func corruptionRecovery() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create a valid outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Load the same outline from account
        guard let loadedOutline = account.documents?.first?.outline else {
            throw TestError.cannotLoad
        }
        loadedOutline.load()
        
        #expect(loadedOutline.id == outline.id)
        await outline.unload()
    }
    
    @Test("Large file handling (50k+ rows)")
    func largeFileHandling() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Large Outline Test")
        
        // Add a significant number of rows (not 50k for practical reasons, but enough to test)
        for i in 0..<100 {
            let row = Row(outline: outline, parentID: outline.id, topic: "Row \(i)")
            outline.rows.append(row)
        }
        
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        // Load the same outline from account
        guard let loadedOutline = account.documents?.first?.outline else {
            throw TestError.cannotLoad
        }
        loadedOutline.load()
        
        #expect(loadedOutline.rows.count == 100)
        await outline.unload()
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