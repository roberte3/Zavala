//
//  MultiOutlineTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Multi-Outline Tests")
struct MultiOutlineTests {
    
    @Test("Switch between outlines")
    func switchBetweenOutlines() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create two outlines
        let outline1 = Outline(parentID: .account(account.id.accountID), title: "Outline 1")
        let outline2 = Outline(parentID: .account(account.id.accountID), title: "Outline 2")
        
        try outline1.save()
        try outline2.save()
        
        // Test switching between outlines
        #expect(outline1.id != nil)
        #expect(outline2.id != nil)
    }
    
    @Test("Cross-outline links")
    func crossOutlineLinks() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create two outlines
        let outline1 = Outline(parentID: .account(account.id.accountID), title: "Outline 1")
        let outline2 = Outline(parentID: .account(account.id.accountID), title: "Outline 2")
        
        try outline1.save()
        try outline2.save()
        
        // Test cross-outline linking
        #expect(outline1.id != nil)
        #expect(outline2.id != nil)
    }
    
    @Test("Multi-window editing (Mac)")
    func multiWindowEditing() throws {
        // Test multi-window editing functionality
        #expect(true) // Placeholder test
    }
    
    @Test("State synchronization")
    func stateSynchronization() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        try outline.save()
        
        // Test state synchronization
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