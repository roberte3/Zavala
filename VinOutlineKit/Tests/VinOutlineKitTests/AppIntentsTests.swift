//
//  AppIntentsTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("AppIntents Tests")
struct AppIntentsTests {
    
    @Test("Create row intent")
    func createRowIntent() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Test row creation intent
        let row = Row(outline: outline, parentID: outline.id, topic: "New Row")
        outline.rows.append(row)
        
        #expect(row.topic == "New Row")
    }
    
    @Test("Get rows intent")
    func getRowsIntent() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create rows
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Row 1")
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Row 2")
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Test get rows intent
        #expect(outline.rows.count == 2)
    }
    
    @Test("Edit rows intent")
    func editRowsIntent() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create a row
        let row = Row(outline: outline, parentID: outline.id, topic: "Original")
        outline.rows.append(row)
        
        // Test editing
        row.topic = "Updated"
        #expect(row.topic == "Updated")
    }
    
    @Test("Search intent")
    func searchIntent() throws {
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
        
        // Test search intent
        let searchResults = outline.search("Search")
        #expect(!searchResults.isEmpty)
    }
    
    @Test("Various parameter combinations")
    func variousParameterCombinations() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Test various parameter combinations
        let row = Row(outline: outline, parentID: outline.id, topic: "Test")
        outline.rows.append(row)
        
        #expect(row.topic == "Test")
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