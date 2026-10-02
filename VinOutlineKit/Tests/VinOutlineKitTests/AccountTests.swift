//
//  AccountTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Account Tests")
struct AccountTests {
    
    @Test("Account creation")
    func accountCreation() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        #expect(account.id != nil)
        #expect(account.name == "Local")
    }
    
    @Test("Outline management")
    func outlineManagement() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        try outline.save()
        
        // Test outline listing
        let outlines = account.outlines
        #expect(outlines.count == 1)
        #expect(outlines[0].title == "Test Outline")
    }
    
    @Test("Folder operations")
    func folderOperations() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create a folder
        let folder = Folder(parentID: account.id.accountID, name: "Test Folder")
        try folder.save()
        
        // Test folder listing
        let folders = account.folders
        #expect(folders.count == 1)
        #expect(folders[0].name == "Test Folder")
    }
    
    @Test("File path handling")
    func filePathHandling() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        #expect(account.outlinesFolderPath != nil)
        #expect(account.foldersFolderPath != nil)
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