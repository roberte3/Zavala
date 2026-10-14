//
//  SettingsEditorEffectBehaviors.swift
//  ZavalaTests
//
//  ST-004, ST-005, ST-017, ST-018, ST-022, ST-024: what an open editor does when a setting changes. Each test opens an outline,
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

	// MARK: Dialogs and scrolling

	/// Taps a button in an alert the way a click does, by running the action's handler.
	private func tap(_ title: String, in alert: UIAlertController?, sourceLocation: SourceLocation = #_sourceLocation) throws {
		let action = try #require(alert?.actions.first { $0.title == title }, "No \"\(title)\" button", sourceLocation: sourceLocation)
		typealias Handler = @convention(block) (UIAlertAction) -> Void
		// A button with no handler (Cancel) does nothing when tapped.
		guard let block = action.value(forKey: "handler") else { return }
		unsafeBitCast(block as AnyObject, to: Handler.self)(action)
	}

	private let completedOutline = """
		- Alpha
		- [x] Bravo
		- Charlie
		- [x] Delta
		"""

	@Test("ST-022 Delete Completed Rows asks first when confirmation is on: Cancel deletes nothing, Delete once deletes and keeps asking, Always delete deletes and stops asking")
	func st022() async throws {
		SettingsFixture.freshInstall()
		defer { SettingsFixture.freshInstall() }

		func ask(_ harness: EditorHarness) async throws -> UIAlertController? {
			try await harness.placeCursor(in: "Alpha", at: 0)
			harness.editor.deleteCompletedRows(nil)
			try await harness.waitUntil("the question is on screen") { harness.editor.presentedViewController is UIAlertController }
			return harness.editor.presentedViewController as? UIAlertController
		}

		// Cancel
		var harness = try await EditorHarness.open(completedOutline)
		var alert = try await ask(harness)
		#expect(alert?.title == String.deleteCompletedRowsTitle)
		try tap(String.cancelControlLabel, in: alert)
		harness.editor.dismiss(animated: false)
		expectOutline(harness.outline, completedOutline)
		#expect(AppDefaults.shared.confirmDeleteCompletedRows)
		await harness.close()

		// Delete once
		harness = try await EditorHarness.open(completedOutline)
		alert = try await ask(harness)
		try tap(String.deleteOnceControlLabel, in: alert)
		harness.editor.dismiss(animated: false)
		expectOutline(harness.outline, """
			- Alpha
			- Charlie
			""")
		#expect(AppDefaults.shared.confirmDeleteCompletedRows, "Delete once must keep asking")
		await harness.close()

		// Always delete
		harness = try await EditorHarness.open(completedOutline)
		alert = try await ask(harness)
		try tap(String.deleteAlwaysControlLabel, in: alert)
		harness.editor.dismiss(animated: false)
		expectOutline(harness.outline, """
			- Alpha
			- Charlie
			""")
		#expect(!AppDefaults.shared.confirmDeleteCompletedRows)
		await harness.close()

		// With confirmation off, the next time deletes without asking.
		harness = try await EditorHarness.open(completedOutline)
		try await harness.placeCursor(in: "Alpha", at: 0)
		harness.editor.deleteCompletedRows(nil)
		await harness.settle()
		#expect(harness.editor.presentedViewController == nil)
		expectOutline(harness.outline, """
			- Alpha
			- Charlie
			""")
		await harness.close()
	}

	private var longOutline: String {
		(1...40).map { "- Row \($0)" }.joined(separator: "\n")
	}

	/// How far the cursor's line is from the middle of the visible editor, in points.
	private func distanceFromCenter(_ harness: EditorHarness) throws -> CGFloat {
		let editor = harness.editor
		let collectionView = try #require(editor.collectionView)
		let cursor = try #require(harness.cursor)
		let row = try #require(harness.outline.findRow(id: cursor.rowID))
		let cell = try harness.rowCell(row.topic?.string ?? "")
		let view = try #require(cell.topicTextView)
		let rect = try #require(view.cursorRect)
		let midY = view.convert(rect, to: collectionView).midY - collectionView.contentOffset.y
		return midY - collectionView.visibleSize.height / 2
	}

	@Test("ST-004 Scroll mode Typewriter keeps the typing line vertically centered as the cursor moves; Normal only scrolls enough to keep it visible")
	func st004() async throws {
		SettingsFixture.freshInstall()
		defer { SettingsFixture.freshInstall() }
		AppDefaults.shared.disableEditorAnimations = true
		let harness = try await EditorHarness.open(longOutline)
		let collectionView = try #require(harness.editor.collectionView)

		// The editor asks to scroll whenever the typing line moves. Sending that request here stands in for typing.
		// The rows used are low on the screen but visible, so Normal has no reason to scroll and Typewriter does.
		func scrollForCursor(in title: String) async throws {
			try await harness.placeCursor(in: title, at: 0)
			collectionView.contentOffset = .zero
			harness.editor.editorRowScrollIfNecessary()
			try await Task.sleep(for: .milliseconds(400)) // the scroll runs a moment after the request
			await harness.settle()
		}

		AppDefaults.shared.scrollMode = .normal
		try await scrollForCursor(in: "Row 18")
		#expect(collectionView.contentOffset.y == 0, "Normal: the editor scrolled although the cursor was visible")
		#expect(abs(try distanceFromCenter(harness)) > 100, "Normal: the cursor was moved to the middle")

		AppDefaults.shared.scrollMode = .typewriterCenter
		try await scrollForCursor(in: "Row 18")
		#expect(collectionView.contentOffset.y > 0, "Typewriter: the editor didn't scroll")
		#expect(abs(try distanceFromCenter(harness)) < 30, "Typewriter: the cursor isn't in the middle")
		try await scrollForCursor(in: "Row 20")
		#expect(abs(try distanceFromCenter(harness)) < 30, "Typewriter: the cursor isn't in the middle after it moved")
		await harness.close()
	}

	@Test("ST-005 With animations disabled, centering the typing line happens instantly; with them on, it animates")
	func st005() async throws {
		SettingsFixture.freshInstall()
		defer { SettingsFixture.freshInstall() }
		AppDefaults.shared.scrollMode = .typewriterCenter
		let harness = try await EditorHarness.open(longOutline)
		let collectionView = try #require(harness.editor.collectionView)

		// Row 15 is already on screen, so the only scrolling is the centering. Watch the scroll view while it happens.
		func centeringAnimates(disabled: Bool) async throws -> (animated: Bool, moved: Bool) {
			AppDefaults.shared.disableEditorAnimations = disabled
			try await harness.placeCursor(in: "Row 15", at: 0)
			collectionView.contentOffset = .zero
			await harness.settle()
			collectionView.layer.removeAllAnimations()
			harness.editor.editorRowScrollIfNecessary()
			var animated = false
			for _ in 0..<150 {
				if !(collectionView.layer.animationKeys() ?? []).isEmpty { animated = true }
				try await Task.sleep(for: .milliseconds(4))
			}
			return (animated, collectionView.contentOffset.y > 0)
		}
		let off = try await centeringAnimates(disabled: true)
		#expect(off.moved && !off.animated, "animations disabled: it should jump (moved \(off.moved), animated \(off.animated))")
		let on = try await centeringAnimates(disabled: false)
		#expect(on.moved && on.animated, "animations on: it should animate (moved \(on.moved), animated \(on.animated))")
		await harness.close()
	}

}
