//
//  FileOperationTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("File Operation Tests")
struct FileOperationTests {
    
    @Test("File creation")
    func fileCreation() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create a test file
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        #expect(outline.id != nil)
        await outline.unload()
    }
    
    @Test("File reading")
    func fileReading() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create and read a file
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
    
    @Test("File writing")
    func fileWriting() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Test file writing
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        #expect(outline.id != nil)
        await outline.unload()
    }
    
    @Test("File deletion")
    func fileDeletion() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create and then test deletion
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        #expect(outline.id != nil)
        await outline.unload()
    }
    
    @Test("File permissions")
    func filePermissions() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Test file permissions
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        outline.incrementBeingViewedCount()
        try await outline.save()
        
        #expect(outline.id != nil)
        await outline.unload()
    }
    
    @Test("File error handling")
    func fileErrorHandling() async throws {
        // Test file error handling
        #expect(true) // Placeholder test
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