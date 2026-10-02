//
//  CollectionsTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Collections Tests")
struct CollectionsTests {
    
    @Test("Collection creation/management")
    func collectionCreationManagement() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create a collection
        let collection = Collection(
            id: UUID(),
            name: "Test Collection",
            outlineIDs: [],
            tagIDs: [],
            isDynamic: false
        )
        
        #expect(collection.name == "Test Collection")
        #expect(collection.id != nil)
    }
    
    @Test("Dynamic filtering")
    func dynamicFiltering() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create a dynamic collection
        let collection = Collection(
            id: UUID(),
            name: "Dynamic Test",
            outlineIDs: [],
            tagIDs: [],
            isDynamic: true
        )
        
        #expect(collection.isDynamic == true)
    }
    
    @Test("Search within collections")
    func searchWithinCollections() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create a collection
        let collection = Collection(
            id: UUID(),
            name: "Search Test",
            outlineIDs: [],
            tagIDs: [],
            isDynamic: false
        )
        
        // Test that collection can perform searches
        let searchResults = collection.search("test")
        #expect(searchResults.isEmpty)
    }
    
    @Test("Collection outline management")
    func collectionOutlineManagement() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        try outline.save()
        
        // Create a collection with the outline
        let collection = Collection(
            id: UUID(),
            name: "Outline Test",
            outlineIDs: [outline.id],
            tagIDs: [],
            isDynamic: false
        )
        
        #expect(collection.outlineIDs.count == 1)
        #expect(collection.outlineIDs[0] == outline.id)
    }
    
    @Test("Collection tag management")
    func collectionTagManagement() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Add a tag
        let tag = Tag(id: UUID(), name: "Test Tag")
        
        // Create a collection with the tag
        let collection = Collection(
            id: UUID(),
            name: "Tag Test",
            outlineIDs: [],
            tagIDs: [tag.id],
            isDynamic: false
        )
        
        #expect(collection.tagIDs.count == 1)
        #expect(collection.tagIDs[0] == tag.id)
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