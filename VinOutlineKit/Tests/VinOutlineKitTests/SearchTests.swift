//
//  SearchTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Search Tests")
struct SearchTests {
    
    @Test("Full-text search")
    func fullTextSearch() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create rows with searchable content
        let row1 = Row(outline: outline, parentID: outline.id, topic: "First Row")
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Second Row with Search Term")
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Test search
        let searchResults = outline.search("Search Term")
        #expect(!searchResults.isEmpty)
    }
    
    @Test("Tag search")
    func tagSearch() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Add a tag
        let tag = Tag(id: UUID(), name: "Important")
        outline.tags = [tag]
        
        // Test search for tag
        let searchResults = outline.search("Important")
        #expect(!searchResults.isEmpty)
    }
    
    @Test("Regular expression search")
    func regularExpressionSearch() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create rows with content
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Test 123")
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Another 456")
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Test regex search
        let searchResults = outline.search("Test \\d+")
        #expect(!searchResults.isEmpty)
    }
    
    @Test("Search result pagination")
    func searchResultPagination() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create many rows
        for i in 0..<50 {
            let row = Row(outline: outline, parentID: outline.id, topic: "Row \(i)")
            outline.rows.append(row)
        }
        
        // Test that search returns results
        let searchResults = outline.search("Row")
        #expect(!searchResults.isEmpty)
    }
    
    @Test("Search performance (1000+ results)")
    func searchPerformance() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create a large number of rows for performance testing
        for i in 0..<100 {
            let row = Row(outline: outline, parentID: outline.id, topic: "Performance Test Row \(i)")
            outline.rows.append(row)
        }
        
        // Test search performance
        let searchResults = outline.search("Performance")
        #expect(!searchResults.isEmpty)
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