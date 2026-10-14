//
//  SettingsEditorEffectBehaviors.swift
//  ZavalaTests
//
//  ST-017, ST-018, ST-024: what an open editor does when a display setting changes. Each test opens an outline,
//  changes the setting, and measures the on-screen cells without reopening the outline.
//  Sentences live in planning/behaviors/BEHAVIORS.md.
//

import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Settings: effect on an open editor", .serialized)
struct SettingsEditorEffectBehaviors {

	private let outlineText = """
		- Alpha
		  - Alpha one
		    - Alpha deep
		- Bravo
		  > A note on Bravo
		"""

	@Test("ST-017 The editor uses a new editor width without reopening the outline: Normal and Wide are capped, Full Width fills the window")
	func st017() async throws {
		SettingsFixture.freshInstall()
		defer { SettingsFixture.freshInstall() }
		let harness = try await EditorHarness.open(outlineText)
		await harness.resizeWindow(width: 1400)
		let metrics = UIFontMetrics(forTextStyle: .body)

		for (width, expected) in [(EditorMaxWidth.normal, metrics.scaledValue(for: 700)),
								  (.wide, metrics.scaledValue(for: 900))] {
			AppDefaults.shared.editorMaxWidth = width
			try await harness.waitUntil("a row is \(expected) wide for \(width)") {
				(try? harness.rowCell("Alpha").frame.width) == expected
			}
		}

		AppDefaults.shared.editorMaxWidth = .fullWidth
		try await harness.waitUntil("a row fills the window") {
			(try? harness.rowCell("Alpha").frame.width ?? 0) ?? 0 > metrics.scaledValue(for: 900)
		}
		await harness.close()
	}

	@Test("ST-018 Changing Row Indent or Row Spacing re-lays out the open outline: each level steps in by 10, 13, or 16 pt, and the row's text sits higher in its cell for Small spacing than for Medium, and higher for Medium than for Large")
	func st018() async throws {
		SettingsFixture.freshInstall()
		defer { SettingsFixture.freshInstall() }
		let harness = try await EditorHarness.open(outlineText)

		func topicX(_ title: String) throws -> CGFloat {
			let cell = try harness.rowCell(title)
			let view = try #require(cell.topicTextView)
			return view.convert(CGPoint.zero, to: harness.editor.collectionView).x
		}

		for (size, step) in [(DefaultsSize.small, CGFloat(10)), (.medium, 13), (.large, 16)] {
			AppDefaults.shared.rowIndentSize = size
			try await harness.waitUntil("each level steps in by \(step) for \(size)") {
				guard let a = try? topicX("Alpha"), let b = try? topicX("Alpha one"), let c = try? topicX("Alpha deep") else { return false }
				return b - a == step && c - b == step
			}
		}

		// Spacing doesn't change a row's height. It moves the text up inside the row, which is what lets the
		// row's highlight reach further above and below the text.
		func topicOffset() throws -> CGFloat {
			let cell = try harness.rowCell("Alpha")
			let view = try #require(cell.topicTextView)
			return view.convert(CGPoint.zero, to: cell).y
		}
		var offsets = [DefaultsSize: CGFloat]()
		var previous = try topicOffset()
		for size in DefaultsSize.allCases {
			AppDefaults.shared.rowSpacingSize = size
			try await harness.waitUntil("the text moved for \(size) spacing") { (try? topicOffset()) != previous }
			previous = try topicOffset()
			offsets[size] = previous
		}
		let small = try #require(offsets[.small]), medium = try #require(offsets[.medium]), large = try #require(offsets[.large])
		#expect(small < medium && medium < large, "text offsets: small \(small), medium \(medium), large \(large)")
		await harness.close()
	}

	@Test("ST-024 An open outline's text is drawn in a new font setting without reopening it: topic size, note size, and deeper levels")
	func st024() async throws {
		SettingsFixture.freshInstall()
		defer { SettingsFixture.freshInstall() }
		let harness = try await EditorHarness.open(outlineText)

		func topicFont(_ title: String) throws -> UIFont? {
			try harness.rowCell(title).topicTextView?.font
		}
		func noteFont(_ title: String) throws -> UIFont? {
			try harness.rowCell(title).noteTextView?.font
		}
		let before = try #require(try topicFont("Alpha")).pointSize

		var fonts = try #require(AppDefaults.shared.outlineFonts)
		fonts.rowFontConfigs[.rowTopic(1)]?.size = 22
		fonts.rowFontConfigs[.rowNote(1)]?.size = 19
		fonts.rowFontConfigs[.rowTopic(2)] = OutlineFontConfig(name: "Helvetica Neue", size: 17, color: .primaryText)
		AppDefaults.shared.outlineFonts = fonts

		try await harness.waitUntil("the top-level topics are drawn at 22 pt (they were \(before))") {
			(try? topicFont("Alpha")?.pointSize) == 22
		}
		#expect(try topicFont("Bravo")?.pointSize == 22)
		#expect(try noteFont("Bravo")?.pointSize == 19)
		// Level 2 has its own font; level 3 has none, so it uses level 2's.
		#expect(try topicFont("Alpha one")?.pointSize == 17)
		#expect(try topicFont("Alpha deep")?.pointSize == 17)
		await harness.close()
	}

}
