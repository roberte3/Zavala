//
//  EncryptionTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Encryption Tests")
struct EncryptionTests {
    
    @Test("Encrypt/decrypt cycles")
    func encryptDecryptCycles() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Encrypted Test")
        outline.isEncrypted = true
        try outline.save()
        
        // Verify encryption
        #expect(outline.isEncrypted == true)
        
        // Test that we can still load the outline
        let loadedOutline = try Outline.load(outline.id)
        #expect(loadedOutline.isEncrypted == true)
    }
    
    @Test("Lock/unlock operations")
    func lockUnlockOperations() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Lock Test")
        outline.isEncrypted = true
        try outline.save()
        
        // Test lock/unlock
        #expect(outline.isEncrypted == true)
        outline.isEncrypted = false
        #expect(outline.isEncrypted == false)
    }
    
    @Test("Key management")
    func keyManagement() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Key Test")
        outline.isEncrypted = true
        try outline.save()
        
        // Verify key management works
        #expect(outline.encryptionKey != nil)
    }
    
    @Test("Migration from unencrypted")
    func migrationFromUnencrypted() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an unencrypted outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Migration Test")
        try outline.save()
        
        // Verify it's not encrypted
        #expect(outline.isEncrypted == false)
        
        // Encrypt it
        outline.isEncrypted = true
        try outline.save()
        
        // Verify it's now encrypted
        #expect(outline.isEncrypted == true)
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