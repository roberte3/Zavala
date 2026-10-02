//
//  Created by Maurice Parker on 3/16/24.
//

import Foundation
import Testing
@testable import VinOutlineKit

/// Test helper that provides common test utilities for VinOutlineKit tests
struct VOKTestHelper {
	
	/// Error handler implementation for testing
	class TestErrorHandler: ErrorHandler {
		func presentError(_ error: any Error, title: String) {
			print("!!!!!!!!!! \(title)")
			print("!!!!!!!!!! \(error.localizedDescription)")
		}
	}
	
	/// Command delegate implementation for testing
	class TestCommandDelegate: OutlineCommandDelegate {
		var currentCoordinates: VinOutlineKit.CursorCoordinates? {
			return nil
		}
		
		func restoreCursorPosition(_: VinOutlineKit.CursorCoordinates) {
		}
	}
	
	static func buildAccountManager() -> AccountManager {
		let tempDirectory = FileManager.default.temporaryDirectory
		let tempAccountDirectory = tempDirectory.appendingPathComponent("Accounts-\(UUID().uuidString)")
		let errorHandler = TestErrorHandler()
		return AccountManager(accountsFolderPath: tempAccountDirectory.path(), errorHandler: errorHandler)
	}
	
	static func deleteAccountManager(_ accountManager: AccountManager) {
		accountManager.deleteLocalAccount()
	}
	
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
	
	static func loadOPML(_ name: String) throws -> String {
		guard let opmlLocation = testBundle.url(forResource: "Resources/\(name)", withExtension: "opml"),
			  let opml = try? String(contentsOf: opmlLocation, encoding: .utf8) else {
			throw TestError.resourceNotFound(name)
		}
		return opml
	}
	
	static func loadMarkdown(_ name: String) throws -> String {
		guard let markdownLocation = testBundle.url(forResource: "Resources/\(name)", withExtension: "md"),
			  let markdown = try? String(contentsOf: markdownLocation, encoding: .utf8) else {
			throw TestError.resourceNotFound(name)
		}
		return markdown
	}
	
	/// The bundle containing test resources
	private static var testBundle: Bundle {
		// Try to find Bundle.module first (Swift Package)
		#if SWIFT_PACKAGE
		return Bundle.module
		#else
		// Fall back to the test bundle
		return Bundle(for: TestErrorHandler.self)
		#endif
	}
	
	enum TestError: Error, CustomStringConvertible {
		case resourceNotFound(String)
		
		var description: String {
			switch self {
			case .resourceNotFound(let name):
				return "Test resource '\(name)' not found"
			}
		}
	}
}

// MARK: - Legacy Compatibility

/// Legacy base class for tests that haven't been migrated yet
/// This is kept for backward compatibility but new tests should use VOKTestHelper directly
class VOKTestCase: VOKTestHelper.TestErrorHandler, OutlineCommandDelegate {
	
	var undoManager: UndoManager!
	
	var currentCoordinates: VinOutlineKit.CursorCoordinates? {
		return nil
	}
	
	func restoreCursorPosition(_: VinOutlineKit.CursorCoordinates) {
	}
	
	func buildAccountManager() -> AccountManager {
		VOKTestHelper.buildAccountManager()
	}
	
	func deleteAccountManager(_ accountManager: AccountManager) {
		VOKTestHelper.deleteAccountManager(accountManager)
	}
	
	func loadOutline(_ name: String = "StarterOutline", accountManager: AccountManager) async throws -> Outline {
		try await VOKTestHelper.loadOutline(name, accountManager: accountManager)
	}
	
	func loadOPML(_ name: String) -> String {
		try! VOKTestHelper.loadOPML(name)
	}
	
	func loadMarkdown(_ name: String) -> String {
		try! VOKTestHelper.loadMarkdown(name)
	}
}
