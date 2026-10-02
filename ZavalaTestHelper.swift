//
//  ZavalaTestHelper.swift
//  ZavalaTests
//
//  Created for Zavala test suite
//

import Foundation
import Testing
import VinOutlineKit
@testable import Zavala

/// Test helper that provides common utilities for Zavala app tests
/// This is separate from VOKTestHelper which is used for VinOutlineKit tests
struct ZavalaTestHelper {
	
	/// Error handler implementation for testing
	class TestErrorHandler: ErrorHandler {
		var errors: [(error: Error, title: String)] = []
		
		func presentError(_ error: any Error, title: String) {
			errors.append((error: error, title: title))
			print("!!!!!!!!!! Test Error: \(title)")
			print("!!!!!!!!!! \(error.localizedDescription)")
		}
		
		func clearErrors() {
			errors.removeAll()
		}
	}
	
	/// Creates a test account manager with a temporary directory
	static func buildAccountManager() -> AccountManager {
		let tempDirectory = FileManager.default.temporaryDirectory
		let tempAccountDirectory = tempDirectory.appendingPathComponent("ZavalaTests-\(UUID().uuidString)")
		let errorHandler = TestErrorHandler()
		return AccountManager(accountsFolderPath: tempAccountDirectory.path(), errorHandler: errorHandler)
	}
	
	/// Cleans up test account manager and its files
	static func deleteAccountManager(_ accountManager: AccountManager) {
		accountManager.deleteLocalAccount()
	}
	
	/// Loads a test outline from resources
	static func loadOutline(_ name: String = "StarterOutline", accountManager: AccountManager) async throws -> Outline {
		guard let opmlLocation = testBundle.url(forResource: "Resources/\(name)", withExtension: "opml"),
			  let outline = try await accountManager.localAccount?.importOPML(opmlLocation, tags: nil).outline else {
			throw TestError.resourceNotFound(name)
		}
		
		outline.load()
		outline.prepareForViewing()
		outline.incrementBeingViewedCount()
		
		return outline
	}
	
	/// Creates a simple test outline programmatically
	static func createSimpleOutline(title: String = "Test Outline", accountManager: AccountManager) throws -> Outline {
		guard let account = accountManager.localAccount else {
			throw TestError.noLocalAccount
		}
		
		let outline = Outline(parentID: .account(account.id.accountID), title: title)
		try outline.save()
		outline.load()
		
		return outline
	}
	
	/// The bundle containing test resources
	private static var testBundle: Bundle {
		// For app tests, use the test bundle directly
		return Bundle(for: TestErrorHandler.self)
	}
	
	enum TestError: Error, CustomStringConvertible {
		case resourceNotFound(String)
		case noLocalAccount
		
		var description: String {
			switch self {
			case .resourceNotFound(let name):
				return "Test resource '\(name)' not found"
			case .noLocalAccount:
				return "No local account available"
			}
		}
	}
}

/// Extension to provide async test setup and teardown patterns
extension ZavalaTestHelper {
	
	/// Runs a test with a fresh account manager that gets cleaned up afterwards
	static func withAccountManager<T>(_ test: (AccountManager) async throws -> T) async throws -> T {
		let accountManager = buildAccountManager()
		defer {
			deleteAccountManager(accountManager)
		}
		return try await test(accountManager)
	}
	
	/// Runs a test with a fresh outline that gets cleaned up afterwards
	static func withOutline<T>(
		title: String = "Test Outline",
		_ test: (Outline, AccountManager) async throws -> T
	) async throws -> T {
		try await withAccountManager { accountManager in
			let outline = try createSimpleOutline(title: title, accountManager: accountManager)
			return try await test(outline, accountManager)
		}
	}
}
