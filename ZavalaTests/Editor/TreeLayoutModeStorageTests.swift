//
//  TreeLayoutModeStorageTests.swift
//  ZavalaTests
//
//  The view mode (list or tree) is a property of the outline, saved by OutlineCoder with the other view state on this
//  device. It is not synced and not in OPML.
//

import Foundation
import Testing
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Tree layout mode storage", .serialized)
struct TreeLayoutModeStorageTests {

	@Test("The view mode survives being saved and read back")
	func survivesEncoding() async throws {
		let editor = try await EditorHarness.open("- Alpha")
		editor.outline.isTreeLayout = true

		let data = try PropertyListEncoder().encode(editor.outline.toCoder())
		let coder = try PropertyListDecoder().decode(OutlineCoder.self, from: data)
		#expect(Outline(account: nil, coder: coder).isTreeLayout == true)

		await editor.close()
	}

	@Test("A duplicated outline keeps the view mode")
	func duplicateKeepsTheMode() async throws {
		let editor = try await EditorHarness.open("- Alpha")
		let account = try #require(appDelegate.accountManager.localAccount)
		editor.outline.isTreeLayout = true

		#expect(editor.outline.duplicate(account: account).isTreeLayout == true)

		await editor.close()
	}

	@Test("The view mode is not exported to OPML")
	func isNotInOPML() async throws {
		let editor = try await EditorHarness.open("- Alpha")
		let before = editor.outline.opml()
		editor.outline.isTreeLayout = true

		#expect(editor.outline.opml() == before)

		await editor.close()
	}

}
