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
    func accountCreation() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        #expect(account.id != nil)
        #expect(account.name == "Local Account")
    }
    
    @Test("Account deletion")
    func accountDeletion() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Test account deletion
        try await account.delete()
        
        #expect(accountManager.accounts.count == 0)
    }
    
    @Test("Account synchronization")
    func accountSynchronization() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Test account synchronization
        try await account.sync()
        
        #expect(account.lastSynced != nil)
    }
    
    @Test("Account properties")
    func accountProperties() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Test account properties
        #expect(account.name == "Local Account")
        #expect(account.isLocal == true)
        #expect(account.isSynced == false)
    }
    
    @Test("Account documents")
    func accountDocuments() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Test account documents
        #expect(account.documents != nil)
    }
    
    @Test("Account validation")
    func accountValidation() async throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Test account validation
        #expect(account.isValid == true)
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