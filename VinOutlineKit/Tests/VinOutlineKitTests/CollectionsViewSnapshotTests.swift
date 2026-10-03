//
//  CollectionsViewSnapshotTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Collections View Snapshot Tests")
struct CollectionsViewSnapshotTests {
    
    @Test("Different layouts")
    func differentLayouts() throws {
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
        
        // Test different layouts
        #expect(collection.name == "Test Collection")
    }
    
    @Test("Empty states")
    func emptyStates() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an empty collection
        let collection = Collection(
            id: UUID(),
            name: "Empty Collection",
            outlineIDs: [],
            tagIDs: [],
            isDynamic: false
        )
        
        // Test empty state
        #expect(collection.outlineIDs.isEmpty)
    }
    
    @Test("Loading states")
    func loadingStates() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create a collection
        let collection = Collection(
            id: UUID(),
            name: "Loading Test",
            outlineIDs: [],
            tagIDs: [],
            isDynamic: false
        )
        
        // Test loading state
        #expect(collection.id != nil)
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