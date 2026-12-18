//
//  TreeLayoutEditingTests.swift
//  ZavalaTests
//
//  Editing in the tree layout (ticket 04): the same edits as in the list layout, with the same results and undo,
//  plus typing growth and the layout's attributes handed to UIKit.
//

import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Editing in the tree layout", .serialized)
struct TreeLayoutEditingTests {

	@Test("The tree layout gives UIKit a copy of its attributes, not the object it caches, so UIKit does not warn about a cached frame mismatch")
	func attributesAreCopies() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  - A1
			- Bravo
			""")
		let layout = editor.editor.collectionView.collectionViewLayout
		let index = IndexPath(item: 0, section: editor.outline.adjustedRowsSection.rawValue)

		let first = try #require(layout.layoutAttributesForItem(at: index))
		let second = try #require(layout.layoutAttributesForItem(at: index))
		#expect(first !== second)

		let fromElements = try #require(layout.layoutAttributesForElements(in: editor.editor.collectionView.bounds)?.first { $0.indexPath == index })
		#expect(fromElements !== first)

		await editor.close()
	}

	@Test("Return at the end of a row creates an empty row below it in the tree layout, and undo and redo restore it")
	func returnCreatesRow() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			- Bravo
			""")
		try await editor.placeCursor(in: "Alpha", at: 5)

		try await editor.type("\n")

		#expect(editor.cursorDescription == "\"\" @ 0")
		expectUndoRedo(editor, before: """
			- Alpha
			- Bravo
			""", after: """
			- Alpha
			-
			- Bravo
			""")
		await editor.close()
	}

	@Test("Return in an empty last child outdents it in the tree layout, and undo and redo restore it")
	func returnOutdentsEmptyLastChild() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  - A1
			- Bravo
			""")
		try await editor.placeCursor(in: "A1", at: 2)
		try await editor.type("\n")
		expectOutline(editor.outline, """
			- Alpha
			  - A1
			  -
			- Bravo
			""")

		try await editor.type("\n")

		#expect(editor.cursorDescription == "\"\" @ 0")
		expectUndoRedo(editor, before: """
			- Alpha
			  - A1
			  -
			- Bravo
			""", after: """
			- Alpha
			  - A1
			-
			- Bravo
			""")
		await editor.close()
	}

	@Test("Tab indents a row under the row above in the tree layout, and undo and redo restore it")
	func tabIndents() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			- Bravo
			""")
		try await editor.placeCursor(in: "Bravo", at: 3)

		try await editor.press("\t")

		#expect(editor.cursorDescription == "\"Bravo\" @ 3")
		expectUndoRedo(editor, before: """
			- Alpha
			- Bravo
			""", after: """
			- Alpha
			  - Bravo
			""")
		await editor.close()
	}

	@Test("Shift-Tab outdents a row in the tree layout, and undo and redo restore it")
	func shiftTabOutdents() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  - A1
			- Bravo
			""")
		try await editor.placeCursor(in: "A1", at: 1)

		try await editor.press("\t", .shift)

		#expect(editor.cursorDescription == "\"A1\" @ 1")
		expectUndoRedo(editor, before: """
			- Alpha
			  - A1
			- Bravo
			""", after: """
			- Alpha
			- A1
			- Bravo
			""")
		await editor.close()
	}

	@Test("Delete in an empty row removes it and puts the cursor at the end of the row above, in the tree layout; undo and redo restore it")
	func deleteRemovesEmptyRow() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			-
			- Bravo
			""")
		try await editor.placeCursor(in: "", at: 0)

		try await editor.deleteBackward()

		#expect(editor.cursorDescription == "\"Alpha\" @ 5")
		expectUndoRedo(editor, before: """
			- Alpha
			-
			- Bravo
			""", after: """
			- Alpha
			- Bravo
			""")
		await editor.close()
	}

	@Test("Collapse Parent Row collapses the parent in the tree layout, and undo and redo restore it")
	func collapseParent() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  - A1
			  - A2
			- Bravo
			""")
		try await editor.placeCursor(in: "A2", at: 1)

		try await editor.pressMenu("0", [.control, .alternate, .command])

		expectUndoRedo(editor, before: """
			- Alpha
			  - A1
			  - A2
			- Bravo
			""", after: """
			- (+) Alpha
			  - A1
			  - A2
			- Bravo
			""")
		await editor.close()
	}

	@Test("Expand on a collapsed row shows its children in the tree layout, and undo and redo collapse it again")
	func expandShowsChildren() async throws {
		let editor = try await openInTreeLayout("""
			- (+) Alpha
			  - A1
			  - A2
			- Bravo
			""")
		try await editor.placeCursor(in: "Alpha", at: 0)

		try await editor.pressMenu("9", .command)

		expectUndoRedo(editor, before: """
			- (+) Alpha
			  - A1
			  - A2
			- Bravo
			""", after: """
			- Alpha
			  - A1
			  - A2
			- Bravo
			""")
		await editor.close()
	}

	@Test("Typing until a row wraps grows its line and moves the rows below, keeps the parent on its first child's line, keeps focus, and shrinks again when the text is deleted")
	func typingGrowsAndShrinks() async throws {
		let editor = try await openInTreeLayout("""
			- Alpha
			  - A1
			- Bravo
			""")
		try await editor.placeCursor(in: "Alpha", at: 5)
		let oneLine = try frame(of: "Alpha", in: editor).height
		let bravoBefore = try frame(of: "Bravo", in: editor).minY

		let longText = String(repeating: " word", count: 40)
		try await editor.type(longText)
		try await editor.waitUntil("the Alpha line has grown to wrap") {
			(try? self.frame(of: "Alpha", in: editor).height ?? 0) ?? 0 > oneLine
		}

		let grown = try frame(of: "Alpha", in: editor)
		#expect(grown.height > oneLine)
		#expect(try frame(of: "Bravo", in: editor).minY > bravoBefore, "the rows below move down")
		#expect(try frame(of: "Alpha", in: editor).minY == frame(of: "A1", in: editor).minY, "the parent stays top-aligned with its first child")
		#expect(editor.focusedTextView != nil, "the typed row keeps focus")
		#expect(editor.focusedTextMarkdown?.hasSuffix("word") == true)

		for _ in 0..<longText.count {
			try await editor.deleteBackward()
		}
		try await editor.waitUntil("the Alpha line has shrunk back to one line") {
			(try? self.frame(of: "Alpha", in: editor).height ?? 0) ?? 0 == oneLine
		}
		#expect(try frame(of: "Bravo", in: editor).minY == bravoBefore)
		await editor.close()
	}

	@Test("Adding a note to a row in the tree layout moves the rows below and keeps the layout in step with the cells on screen")
	func addingNoteMovesRowsBelow() async throws {
		// Alpha shares its line with the title node, which is taller than Alpha, so Bravo has its own line.
		let editor = try await openInTreeLayout("""
			- Alpha
			- Bravo
			- Charlie
			""")
		try await editor.placeCursor(in: "Bravo", at: 5)
		let charlieBefore = try frame(of: "Charlie", in: editor).minY

		try await editor.pressMenu("-", .control)
		try await editor.waitUntil("Charlie has moved down to make room for the note") {
			(try? self.frame(of: "Charlie", in: editor).minY) ?? 0 > charlieBefore
		}

		let charlieRow = try editor.outline.row(titled: "Charlie")
		let charlieIndex = try #require(charlieRow.shadowTableIndex)
		let charlieCell = try #require(editor.editor.collectionView.cellForItem(at: IndexPath(item: charlieIndex, section: editor.outline.adjustedRowsSection.rawValue)))
		#expect(abs(try frame(of: "Charlie", in: editor).minY - charlieCell.frame.minY) < 1, "the layout's frame for Charlie matches its cell")
		await editor.close()
	}

	/// The frame the tree layout gave a row, found by its title.
	private func frame(of title: String, in editor: EditorHarness, sourceLocation: SourceLocation = #_sourceLocation) throws -> CGRect {
		let row = try editor.outline.row(titled: title, sourceLocation: sourceLocation)
		let index = try #require(row.shadowTableIndex, sourceLocation: sourceLocation)
		let attributes = try #require(editor.editor.collectionView.layoutAttributesForItem(at: IndexPath(item: index, section: editor.outline.adjustedRowsSection.rawValue)), sourceLocation: sourceLocation)
		return attributes.frame
	}

	/// Opens the outline and turns the tree layout on, waiting until every row has its place in the tree.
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
}
