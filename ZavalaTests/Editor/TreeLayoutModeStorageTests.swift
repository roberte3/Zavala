//
//  TreeLayoutModeStorageTests.swift
//  ZavalaTests
//
//  The view mode (list or tree) is saved per device, keyed by outline ID. It lives in the app's defaults,
//  not in the outline, CloudKit or OPML.
//

import Foundation
import Testing
@testable import VinOutlineKit
@testable import Zavala

@Suite("Tree layout mode storage", .serialized)
struct TreeLayoutModeStorageTests {

	private let defaults = AppDefaults.shared

	@Test("The view mode is saved for each outline and reads back, and turning it off clears it")
	func savesModePerOutline() {
		let outline = EntityID.document(1, UUID().uuidString)
		let other = EntityID.document(1, UUID().uuidString)

		defaults.setTreeLayout(true, forOutline: outline)
		#expect(defaults.isTreeLayout(forOutline: outline))
		#expect(!defaults.isTreeLayout(forOutline: other))

		defaults.setTreeLayout(false, forOutline: outline)
		#expect(!defaults.isTreeLayout(forOutline: outline))
	}

	@Test("Removing an outline's saved mode leaves the other outlines' modes alone")
	func removesOnlyThatOutline() {
		let deleted = EntityID.document(1, UUID().uuidString)
		let kept = EntityID.document(1, UUID().uuidString)
		defaults.setTreeLayout(true, forOutline: deleted)
		defaults.setTreeLayout(true, forOutline: kept)

		defaults.removeTreeLayout(forOutline: deleted)

		#expect(!defaults.isTreeLayout(forOutline: deleted))
		#expect(defaults.isTreeLayout(forOutline: kept))
	}

}
