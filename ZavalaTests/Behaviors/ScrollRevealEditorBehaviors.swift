//
//  ScrollRevealEditorBehaviors.swift
//  ZavalaTests
//
//  ED-240: moving the cursor to a row that is off-screen scrolls just enough to bring the whole row
//  into view, on either axis. Driven through the editor: the tree layout is chosen from the View menu
//  action, and the cursor moves with Ctrl-N, the same path a keyboard user takes.
//

import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Scroll reveal", .serialized)
struct ScrollRevealEditorBehaviors {

	/// Eight levels, each nested in the one above. In the tree layout each level is 244 pt wide, so the
	/// bottom row is about 1,950 pt to the right on a 900 pt window.
	private let deepOutline = (0..<8)
		.map { String(repeating: "  ", count: $0) + "- L\($0)" }
		.joined(separator: "\n")

	@Test("ED-240 Moving the cursor to a row that is off-screen scrolls just enough to bring the whole row into view, on both axes")
	func ed240() async throws {
		let editor = try await EditorHarness.open(deepOutline)
		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the tree layout has placed every row") {
			self.hasFrames(in: editor.editor.collectionView, count: 8)
		}

		try await editor.placeCursor(in: "L0", at: 0)
		for depth in 1..<8 {
			try await editor.press("n", .control)
			// Each move waits for the next row's cell, so wait for it to land before pressing again.
			try await editor.waitUntil("the cursor has moved to L\(depth)") {
				editor.cursorDescription.contains("\"L\(depth)\"")
			}
		}

		let deepest = IndexPath(item: 7, section: Outline.Section.rows.rawValue)
		let collectionView = try #require(editor.editor.collectionView)
		try await editor.waitUntil("the cursor's row is fully in view") {
			self.wholeRowIsVisible(collectionView, deepest)
		}

		#expect(editor.cursorDescription.contains("\"L7\""), "The cursor should be on L7, not \(editor.cursorDescription)")
		#expect(collectionView.contentOffset.x > 0, "The view should have scrolled horizontally to reach L7")

		await editor.close()
	}

	// MARK: Helpers

	private func hasFrames(in collectionView: UICollectionView, count: Int) -> Bool {
		collectionView.layoutIfNeeded()
		return (0..<count).allSatisfy { collectionView.layoutAttributesForItem(at: IndexPath(item: $0, section: Outline.Section.rows.rawValue)) != nil }
	}

	/// True when the row's whole frame lies inside the visible rectangle, on both axes.
	private func wholeRowIsVisible(_ collectionView: UICollectionView, _ indexPath: IndexPath) -> Bool {
		guard let frame = collectionView.layoutAttributesForItem(at: indexPath)?.frame else { return false }
		let visible = CGRect(origin: collectionView.contentOffset, size: collectionView.bounds.size)
		return visible.contains(frame)
	}

}
