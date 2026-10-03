//
//  MarkdownExportTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Markdown Export Tests")
struct MarkdownExportTests {
    
    @Test("Markdown rendering")
    func markdownRendering() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        // Add rows
        let row1 = Row(outline: outline, parentID: outline.id, topic: "First Row")
        let row2 = Row(outline: outline, parentID: outline.id, topic: "Second Row")
        row2.isComplete = true
        
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Export to Markdown
        let markdownString = outline.exportToMarkdown()
        #expect(!markdownString.isEmpty)
    }
    
    @Test("Link generation")
    func linkGeneration() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline with links
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Test Row")
        row1.link = "https://example.com"
        outline.rows.append(row1)
        
        // Export to Markdown
        let markdownString = outline.exportToMarkdown()
        #expect(!markdownString.isEmpty)
        #expect(markdownString.contains("https://example.com"))
    }
    
    @Test("Table of contents")
    func tableOfContents() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline with nested rows
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let row1 = Row(outline: outline, parentID: outline.id, topic: "First Level")
        let row2 = Row(outline: outline, parentID: row1.id, topic: "Second Level")
        outline.rows.append(row1)
        outline.rows.append(row2)
        
        // Export to Markdown
        let markdownString = outline.exportToMarkdown()
        #expect(!markdownString.isEmpty)
    }
    
    @Test("Code block handling")
    func codeBlockHandling() throws {
        let accountManager = VOKTestHelper.buildAccountManager()
        defer { VOKTestHelper.deleteAccountManager(accountManager) }
        
        guard let account = accountManager.localAccount else {
            throw TestError.noLocalAccount
        }
        
        // Create an outline with code content
        let outline = Outline(parentID: .account(account.id.accountID), title: "Test Outline")
        
        let row1 = Row(outline: outline, parentID: outline.id, topic: "Code Example")
        row1.topic = "```swift\nprint(\"Hello\")\n```"
        outline.rows.append(row1)
        
        // Export to Markdown
        let markdownString = outline.exportToMarkdown()
        #expect(!markdownString.isEmpty)
        #expect(markdownString.contains("```"))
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