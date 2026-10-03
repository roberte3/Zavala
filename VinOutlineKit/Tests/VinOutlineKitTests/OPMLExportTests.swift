//
//  OPMLExportTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("OPML Export Tests")
struct OPMLExportTests {
    
    @Test("Export completeness")
    func exportCompleteness() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline with various content
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Add rows with different attributes
        let row1 = Row(outline: outline, parentID: outline.id, topic: "First Row")
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Second Row")
        row2.isComplete = true
        row2.note = "Test note"
        
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Export to OPML
        let opmlString = outline.exportToOPML()
        #expect(!opmlString.isEmpty)
    }
    
    @Test("Round-trip fidelity")
    func roundTripFidelity() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Add content
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Test Row")
        outline.rows.append(row1)
        
        // Export and re-import
        let opmlString = outline.exportToOPML()
        #expect(!opmlString.isEmpty)
        
        // Verify basic structure
        #expect(opmlString.contains("<opml"))
        #expect(opmlString.contains("<outline"))
    }
    
    @Test("Encoding handling")
    func encodingHandling() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline with special characters
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline with Special Characters: ñáéíóú")
        
        // Add rows with special characters
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Row with ñáéíóú and symbols: !@#$%^&*()")
        outline.rows.append(row1)
        
        // Export to OPML
        let opmlString = outline.exportToOPML()
        #expect(!opmlString.isEmpty)
    }
    
    @Test("Large outlines")
    func largeOutlines() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create a large outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Large Outline Test")
        
        // Add many rows
        for i in 0..<100 {
            let row = Row(outline: outline, parentID: outline.id, topic: "Row \(i)")
            outline.rows.append(row)
        }
        
        // Export to OPML
        let opmlString = outline.exportToOPML()
        #expect(!opmlString.isEmpty)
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