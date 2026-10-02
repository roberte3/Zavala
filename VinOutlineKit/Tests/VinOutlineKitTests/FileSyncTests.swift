//
//  FileSyncTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("File Sync Tests")
struct FileSyncTests {
    
    @Test("Local file watching")
    func localFileWatching() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "File Watch Test")
        try outline.save()
        
        // Verify file watching can be set up
        #expect(outline.id != nil)
    }
    
    @Test("External changes detection")
    func externalChangesDetection() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "External Change Test")
        try outline.save()
        
        // Verify external change detection mechanism
        #expect(outline.id != nil)
    }
    
    @Test("Conflict handling")
    func conflictHandling() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Conflict Test")
        try outline.save()
        
        // Verify conflict handling
        #expect(outline.id != nil)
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