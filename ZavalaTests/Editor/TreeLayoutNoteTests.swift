import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Notes behind an icon in the tree layout", .serialized)
struct TreeLayoutNoteTests {
	@Test("In the tree layout a note is hidden until its icon is tapped, and the icon reveals it inline")
	func iconRevealsNote() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  > alpha note
			- Bravo
			""")
		#expect(try editor.isNoteIconShown(for: "Alpha"), "a row with a note offers its icon")
		#expect(try !editor.isNoteShown(for: "Alpha"), "the note starts hidden")

		try editor.tapNoteIcon(for: "Alpha")
		try await editor.waitUntil("the note is revealed under its topic") {
			(try? editor.isNoteShown(for: "Alpha")) == true
		}
		await editor.close()
	}

	@Test("A hidden note takes no space in the tree layout, and revealing it moves the rows below it")
	func revealingNoteMovesRowsBelow() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			- Bravo
			  > bravo note
			- Charlie
			""")
		let charlieBefore = try frame(of: "Charlie", in: editor).minY
		#expect(try frame(of: "Bravo", in: editor).height == frame(of: "Charlie", in: editor).height, "a hidden note takes no space")

		try editor.tapNoteIcon(for: "Bravo")
		try await editor.waitUntil("Charlie has moved down to make room for the note") {
			(try? self.frame(of: "Charlie", in: editor).minY) ?? 0 > charlieBefore
		}
		await editor.close()
	}

	@Test("A row's note icon has a size and sits inside the row, at its trailing edge")
	func noteIconIsVisibleInRow() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  > alpha note
			- Bravo
			""")
		let cell = try #require(editor.editor.collectionView.visibleCells.compactMap { $0 as? EditorRowViewCell }.first { $0.topicTextView?.text == "Alpha" })
		cell.layoutIfNeeded()
		let button = try #require(cell.noteIconButton)
		#expect(button.frame.width > 0 && button.frame.height > 0, "the icon has a size after layout")
		#expect(cell.bounds.contains(button.frame), "the icon is inside the row")
		#expect(button.frame.maxX > cell.bounds.midX, "the icon is on the trailing side")
		await editor.close()
	}

	@Test("In the tree layout a long word with no spaces wraps inside its column, and the caret stays in the row")
	func longWordWrapsInColumn() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			- Bravo
			""")
		try await editor.placeCursor(in: "Alpha", at: 5)
		let oneLine = try frame(of: "Alpha", in: editor).height

		try await editor.type(String(repeating: "x", count: 80))
		try await editor.waitUntil("Alpha has grown to wrap the long word") {
			(try? self.frame(of: "Alpha", in: editor).height ?? 0) ?? 0 > oneLine
		}

		let row = try editor.outline.row(titled: "Alpha")
		let index = try #require(row.shadowTableIndex)
		let cell = try #require(editor.editor.collectionView.cellForItem(at: IndexPath(item: index, section: editor.outline.adjustedRowsSection.rawValue)) as? EditorRowViewCell)
		let topic = try #require(cell.topicTextView)
		#expect(topic.frame.maxX <= cell.bounds.maxX, "the topic stays inside the column")
		let caret = topic.caretRect(for: topic.endOfDocument)
		let caretInCell = topic.convert(caret, to: cell.contentView)
		#expect(cell.contentView.bounds.contains(caretInCell), "the caret stays inside the row")
		await editor.close()
	}

	@Test("In the tree layout a long line in a child row wraps inside its column and keeps the caret in the row")
	func longChildLineWrapsInColumn() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  - Child
			- Bravo
			""")
		try await editor.placeCursor(in: "Child", at: 5)
		let oneLine = try frame(of: "Child", in: editor).height
		let offsetBefore = editor.editor.collectionView.contentOffset

		try await editor.type(String(repeating: " wordy", count: 30))
		#expect(editor.editor.collectionView.contentOffset.x == offsetBefore.x, "typing doesn't scroll the outline sideways")
		try await editor.waitUntil("Child has grown to wrap") {
			(try? self.frame(of: "Child", in: editor).height ?? 0) ?? 0 > oneLine
		}

		let row = try editor.outline.row(titled: "Child")
		let index = try #require(row.shadowTableIndex)
		let cell = try #require(editor.editor.collectionView.cellForItem(at: IndexPath(item: index, section: editor.outline.adjustedRowsSection.rawValue)) as? EditorRowViewCell)
		let topic = try #require(cell.topicTextView)
		#expect(topic.frame.maxX <= cell.bounds.maxX, "the topic stays inside the column")
		let caretInCell = topic.convert(topic.caretRect(for: topic.endOfDocument), to: cell.contentView)
		#expect(cell.contentView.bounds.contains(caretInCell), "the caret stays inside the row")
		await editor.close()
	}

	@Test("Revealing a note leaves the saved notes filter unchanged")
	func revealingNoteKeepsFilter() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  > alpha note
			""")
		let filterBefore = editor.outline.isNotesFilterOn

		try editor.tapNoteIcon(for: "Alpha")
		try await editor.waitUntil("the note is revealed") {
			(try? editor.isNoteShown(for: "Alpha")) == true
		}
		#expect(editor.outline.isNotesFilterOn == filterBefore)
		await editor.close()
	}

	@Test("The add or edit note command reveals the note in the tree layout and puts the cursor in it")
	func noteCommandRevealsAndFocuses() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			- Bravo
			""")
		try await editor.placeCursor(in: "Alpha", at: 5)

		try await editor.pressMenu("-", .control)
		try await editor.waitUntil("Alpha's note is revealed with the cursor in it") {
			(try? editor.isNoteShown(for: "Alpha")) == true && editor.cursorDescription.hasSuffix("(note)")
		}
		await editor.close()
	}

	@Test("Moving the cursor out of a revealed note hides it again")
	func leavingNoteHidesIt() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			- Bravo
			""")
		let alphaOneLine = try frame(of: "Alpha", in: editor).height
		try await editor.placeCursor(in: "Alpha", at: 5)
		try await editor.pressMenu("-", .control)
		try await editor.waitUntil("Alpha's note is revealed with the cursor in it") {
			(try? editor.isNoteShown(for: "Alpha")) == true && editor.cursorDescription.hasSuffix("(note)")
		}

		try await editor.placeCursor(in: "Bravo", at: 0)
		try await editor.waitUntil("Alpha's note is hidden again") {
			(try? editor.isNoteShown(for: "Alpha")) == false
		}
		try await editor.waitUntil("Alpha's row shrinks back to one line") {
			(try? self.frame(of: "Alpha", in: editor).height) == alphaOneLine
		}
		await editor.close()
	}

	@Test("The list layout still shows notes inline and offers no icon")
	func listLayoutShowsNotes() async throws {
		let editor = try await EditorHarness.open("""
			- Alpha
			  > alpha note
			""")
		#expect(try editor.isNoteShown(for: "Alpha"))
		#expect(try !editor.isNoteIconShown(for: "Alpha"))
		await editor.close()
	}

	/// Opens an outline and switches it to the tree layout.
	private func openInTreeLayout(_ dsl: String, sourceLocation: SourceLocation = #_sourceLocation) async throws -> EditorHarness {
		let editor = try await EditorHarness.open(dsl, sourceLocation: sourceLocation)
		editor.editor.toggleTreeLayout(nil)
		let section = editor.outline.adjustedRowsSection.rawValue
		let count = editor.outline.shadowTable?.count ?? 0
		try await editor.waitUntil("the tree layout has placed every row", sourceLocation: sourceLocation) {
			editor.editor.collectionView.collectionViewLayout is EditorTreeLayout
				&& (0..<count).allSatisfy { editor.editor.collectionView.layoutAttributesForItem(at: IndexPath(item: $0, section: section)) != nil }
		}
		return editor
	}

	/// The frame the tree layout gave a row, found by its title.
	@Test("Typing in the tree layout grows the row at once, so long text is never drawn outside the row")
	func typingGrowsRowImmediately() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			- Bravo
			""")
		try await editor.placeCursor(in: "Alpha", at: 5)
		let oneLine = try frame(of: "Alpha", in: editor).height

		// Type synchronously, with no await: the run loop never turns, so only the edit itself can update the layout.
		let topic = try #require(editor.focusedTextView)
		for _ in 0..<80 {
			topic.insertText("x")
		}
		// Let the run loop turn once, as it does between key presses, but don't force a layout pass.
		try await Task.sleep(for: .milliseconds(300))
		let grown = try frame(of: "Alpha", in: editor).height
		#expect(grown > oneLine, "Alpha grows as its text wraps, without a later redraw")
		await editor.close()
	}

	private func frame(of title: String, in editor: EditorHarness, sourceLocation: SourceLocation = #_sourceLocation) throws -> CGRect {
		let row = try editor.outline.row(titled: title, sourceLocation: sourceLocation)
		let index = try #require(row.shadowTableIndex, sourceLocation: sourceLocation)
		let attributes = try #require(editor.editor.collectionView.layoutAttributesForItem(at: IndexPath(item: index, section: editor.outline.adjustedRowsSection.rawValue)), sourceLocation: sourceLocation)
		return attributes.frame
	}
}
