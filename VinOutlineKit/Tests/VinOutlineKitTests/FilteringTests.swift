//
//  FilteringTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Filtering Tests")
struct FilteringTests {
    
    @Test("Filter by complete status")
    func filterByCompleteStatus() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create rows with different completion statuses
        let incompleteRow = Row(outline: outline, parentID: outline.id, topic: "Incomplete Row")
        let completeRow = Row(outline: outline, parentID: outline.id, topic: "Complete Row")
        completeRow.isComplete = true
        
        outline.rows.append(incompleteRow)
        outline.rows.append(completeRow)
        
        // Test filtering by complete status
        let completeResults = outline.filter(by: .complete)
        #expect(completeResults.count == 1)
        #expect(completeResults[0].isComplete == true)
        
        let incompleteResults = outline.filter(by: .incomplete)
        #expect(incompleteResults.count == 1)
        #expect(incompleteResults[0].isComplete == false)
    }
    
    @Test("Filter by tags")
    func filterByTags() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Add a tag
        let tag = Tag(id: UUID(), name: "Important")
        outline.tags = [tag]
        
        // Create rows with tags
        let taggedRow = Row(outline: outline, parentID: outline.id, topic: "Tagged Row")
        let untaggedRow = Row(outline: outline, parentID: outline.id, topic: "Untagged Row")
        
        // Add tag to the first row
        taggedRow.tags = [tag]
        
        outline.rows.append(taggedRow)
        outline.rows.append(untaggedRow)
        
        // Test filtering by tag
        let taggedResults = outline.filter(by: tag)
        #expect(taggedResults.count == 1)
        #expect(taggedResults[0].tags.contains(tag))
    }
    
    @Test("Combined filters")
    func combinedFilters() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Add a tag
        let tag = Tag(id: UUID(), name: "Important")
        outline.tags = [tag]
        
        // Create rows
        let completeTaggedRow = Row(outline: outline, parentID: outline.id, topic: "Complete Tagged Row")
        completeTaggedRow.isComplete = true
        completeTaggedRow.tags = [tag]
        
        let incompleteRow = Row(outline: outline, parentID: outline.id, topic: "Incomplete Row")
        
        outline.rows.append(completeTaggedRow)
        outline.rows.append(incompleteRow)
        
        // Test combined filter
        let results = outline.filter(by: .complete, and: tag)
        #expect(results.count == 1)
        #expect(results[0].isComplete == true)
        #expect(results[0].tags.contains(tag))
    }
    
    @Test("Filter performance")
    func filterPerformance() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Create many rows
        for i in 0..<100 {
            let row = Row(outline: outline, parentID: outline.id, topic: "Performance Row \(i)")
            if i % 2 == 0 {
                row.isComplete = true
            }
            outline.rows.append(row)
        }
        
        // Test filter performance
        let completeResults = outline.filter(by: .complete)
        #expect(completeResults.count == 50)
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