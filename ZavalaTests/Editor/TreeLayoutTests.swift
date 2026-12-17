//
//  TreeLayoutTests.swift
//  ZavalaTests
//
//  The tree layout, driven through the editor's View menu action. Choosing it shows one column per depth
//  with each parent on its first child's line. Choosing it again restores the list layout unchanged.
//

import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Tree layout", .serialized)
struct TreeLayoutTests {

	private let outline = """
	- Alpha
	  - Alpha-1
	  - Alpha-2
	- Bravo
	"""

	@Test("Choosing the tree layout puts each depth in its own column, and a parent on its first child's line")
	func showsColumnsAndSharedLines() async throws {
		let editor = try await EditorHarness.open(outline)
		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the tree layout has placed every row") {
			self.hasFrames(in: editor.editor.collectionView, count: 4)
		}

		let collectionView = editor.editor.collectionView!
		#expect(collectionView.collectionViewLayout is EditorTreeLayout)

		let alpha = try frame(of: 0, in: collectionView)
		let alpha1 = try frame(of: 1, in: collectionView)
		let alpha2 = try frame(of: 2, in: collectionView)
		let bravo = try frame(of: 3, in: collectionView)

		// A parent shares its first child's top, and its children sit in the next column.
		#expect(alpha.minY == alpha1.minY)
		#expect(alpha1.minX > alpha.minX)
		#expect(alpha2.minX == alpha1.minX)

		// The second child starts its own line, and the next root starts below everything above it.
		#expect(alpha2.minY > alpha1.minY)
		#expect(bravo.minX == alpha.minX)
		#expect(bravo.minY > alpha2.minY)

		await editor.close()
	}

	@Test("Choosing the tree layout again restores the list layout and the outline is unchanged")
	func togglingBackRestoresTheListLayout() async throws {
		let editor = try await EditorHarness.open(outline)
		let before = editor.visibleTitles

		editor.editor.toggleTreeLayout(nil)
		#expect(editor.editor.collectionView.collectionViewLayout is EditorTreeLayout)

		editor.editor.toggleTreeLayout(nil)
		#expect(editor.editor.collectionView.collectionViewLayout is EditorCollectionViewCompositionalLayout)
		#expect(editor.visibleTitles == before)
		expectOutline(editor.outline, outline)

		await editor.close()
	}

	@Test("Focus counts columns from the focused row, so the focused row is in column 0")
	func focusCountsColumnsFromTheFocusedRow() async throws {
		let editor = try await EditorHarness.open(outline)
		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the tree layout has a cell for the first row") {
			editor.editor.collectionView.cellForItem(at: IndexPath(item: 0, section: Outline.Section.rows.rawValue)) != nil
		}

		try await editor.placeCursor(in: "Alpha", at: 0)
		editor.editor.focusIn(nil)
		try await editor.waitUntil("Focus In shows Alpha and its children") {
			editor.visibleTitles == ["Alpha", "Alpha-1", "Alpha-2"] && self.hasFrames(in: editor.editor.collectionView, count: 3)
		}

		let collectionView = editor.editor.collectionView!
		let focused = try frame(of: 0, in: collectionView)
		let child = try frame(of: 1, in: collectionView)

		#expect(focused.minX == EditorTreeLayout.leadingInset)
		#expect(child.minX == focused.minX + EditorTreeLayout.columnWidth + EditorTreeLayout.gutter)

		await editor.close()
	}

	// MARK: Helpers

	private func hasFrames(in collectionView: UICollectionView, count: Int) -> Bool {
		collectionView.layoutIfNeeded()
		return (0..<count).allSatisfy { collectionView.layoutAttributesForItem(at: IndexPath(item: $0, section: Outline.Section.rows.rawValue)) != nil }
	}

	private func frame(of index: Int, in collectionView: UICollectionView) throws -> CGRect {
		let indexPath = IndexPath(item: index, section: Outline.Section.rows.rawValue)
		return try #require(collectionView.layoutAttributesForItem(at: indexPath)?.frame)
	}

}
