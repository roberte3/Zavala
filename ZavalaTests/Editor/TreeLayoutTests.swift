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

	@Test("Focus counts columns from the focused row, so the focused row is in the first column after the title node")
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

		// The title node takes column 0, so the focused row is in column 1.
		#expect(focused.minX == EditorTreeLayout.leadingInset + EditorTreeLayout.columnWidth + EditorTreeLayout.gutter)
		#expect(child.minX == focused.minX + EditorTreeLayout.columnWidth + EditorTreeLayout.gutter)

		await editor.close()
	}

	@Test("The title node sits in column 0 on line 0, the first root shares its line, and every row shifts one column right")
	func titleNodeSitsInColumnZero() async throws {
		let editor = try await EditorHarness.open(outline)
		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the tree layout has placed every row") {
			self.hasFrames(in: editor.editor.collectionView, count: 4)
		}

		let collectionView = editor.editor.collectionView!
		let title = try #require(collectionView.layoutAttributesForItem(at: IndexPath(item: 0, section: Outline.Section.title.rawValue))?.frame)
		let alpha = try frame(of: 0, in: collectionView)
		let bravo = try frame(of: 3, in: collectionView)

		#expect(title.minX == EditorTreeLayout.leadingInset)
		#expect(title.width == EditorTreeLayout.columnWidth)
		#expect(title.minY == 0)
		#expect(alpha.minY == title.minY)
		#expect(alpha.minX == title.minX + EditorTreeLayout.columnWidth + EditorTreeLayout.gutter)
		#expect(bravo.minX == alpha.minX)

		await editor.close()
	}

	@Test("Connectors run from the title node and from each parent to its children, and follow collapse and expand")
	func connectorsFollowCollapseAndExpand() async throws {
		let editor = try await EditorHarness.open(outline)
		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the tree layout has placed every row") {
			self.hasFrames(in: editor.editor.collectionView, count: 4)
		}

		// The title node has two roots, and Alpha has two children: a stub, a spine and a tick each, so 4 + 4.
		try await editor.waitUntil("the connectors join the title node to Alpha and Bravo, and Alpha to its children") {
			self.connectorCount(in: editor.editor.collectionView) == 8
		}

		try await editor.placeCursor(in: "Alpha", at: 0)
		editor.editor.collapse(nil)
		try await editor.waitUntil("collapsing Alpha leaves only the title node's connectors") {
			self.connectorCount(in: editor.editor.collectionView) == 4
		}

		editor.editor.expand(nil)
		try await editor.waitUntil("expanding Alpha restores its connectors") {
			self.connectorCount(in: editor.editor.collectionView) == 8
		}

		await editor.close()
	}

	@Test("A backlink that appears while the tree layout is on sits below the grid, stacked full width")
	func backlinkAppearingInTreeLayoutSitsBelowTheGrid() async throws {
		let editor = try await EditorHarness.open(outline)
		let account = try #require(appDelegate.accountManager.localAccount)
		let nodes = try OutlineSnapshot.parse("- Linking row")
		let linker = try #require(try await account.importOPML(Data(OutlineSnapshot.opml(nodes).utf8), tags: nil).outline)
		let collection = editor.editor.collectionView!
		let backlinks = Outline.Section.backlinks.rawValue

		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the tree layout has placed every row") {
			self.hasFrames(in: collection, count: 4)
		}

		linker.load()
		let linkingRow = try #require(linker.rows.first)
		linkingRow.topic = NSAttributedString(string: "Linking row", attributes: [.link: try #require(editor.outline.id.url)])
		linker.updateAllLinkRelationships()
		try await editor.waitUntil("the backlinks section appears") { collection.numberOfSections > backlinks }
		try await editor.waitUntil("the backlinks are placed") {
			collection.layoutIfNeeded()
			return collection.layoutAttributesForItem(at: IndexPath(item: 0, section: backlinks)) != nil
		}

		let bottomOfRows = try (0..<4).map { try frame(of: $0, in: collection).maxY }.max() ?? 0
		let backlinkFrame = try #require(collection.layoutAttributesForItem(at: IndexPath(item: 0, section: backlinks))?.frame)
		#expect(backlinkFrame.minY >= bottomOfRows)
		#expect(backlinkFrame.minX == 0)

		linkingRow.topic = NSAttributedString(string: "Linking row")
		linker.updateAllLinkRelationships()
		account.deleteDocument(try #require(account.findDocument(linker.id)))
		await editor.close()
	}

	@Test("In list mode the title is stacked full width at the top, as before")
	func titleIsUnchangedInListMode() async throws {
		let editor = try await EditorHarness.open(outline)
		let collection = editor.editor.collectionView!
		collection.layoutIfNeeded()

		let title = try #require(collection.layoutAttributesForItem(at: IndexPath(item: 0, section: Outline.Section.title.rawValue))?.frame)
		#expect(title.width > EditorTreeLayout.columnWidth)
		#expect(title.minY == 0)

		await editor.close()
	}

	@Test("The tree layout is saved for the outline, and reopening the outline shows the saved layout")
	func savedLayoutIsRestoredWhenTheOutlineIsOpened() async throws {
		let editor = try await EditorHarness.open(outline)
		let collection = editor.editor.collectionView!

		editor.editor.toggleTreeLayout(nil)
		#expect(AppDefaults.shared.isTreeLayout(forOutline: editor.outline.id))

		editor.editor.open(nil)
		editor.editor.open(editor.outline)
		try await editor.waitUntil("reopening the outline shows the tree layout") {
			collection.collectionViewLayout is EditorTreeLayout
		}

		editor.editor.toggleTreeLayout(nil)
		#expect(!AppDefaults.shared.isTreeLayout(forOutline: editor.outline.id))

		editor.editor.open(nil)
		editor.editor.open(editor.outline)
		try await editor.waitUntil("reopening the outline shows the list layout") {
			collection.collectionViewLayout is EditorCollectionViewCompositionalLayout
		}

		await editor.close()
	}

	@Test("The cursor stays on its row when switching to the tree layout and back")
	func cursorSurvivesSwitching() async throws {
		let editor = try await EditorHarness.open(outline)
		try await editor.placeCursor(in: "Alpha-2", at: 0)
		let before = editor.cursorDescription
		#expect(before.contains("Alpha-2"))

		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the cursor is still on Alpha-2 in the tree layout") {
			editor.cursorDescription == before
		}

		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the cursor is still on Alpha-2 in the list layout") {
			editor.cursorDescription == before
		}

		await editor.close()
	}

	@Test("A cursor on a row below the screen is brought back into view after switching layouts")
	func offScreenCursorSurvivesSwitching() async throws {
		let rows = (1...60).map { "- Row \($0)" }.joined(separator: "\n")
		let editor = try await EditorHarness.open(rows)
		try await editor.placeCursor(in: "Row 1", at: 0)
		// placeCursor can only reach a row that is on screen, so walk down to Row 60 with Ctrl-N, as ED-240 does.
		for row in 2...60 {
			try await editor.press("n", .control)
			try await editor.waitUntil("the cursor has moved to Row \(row)") {
				editor.cursorDescription.contains("\"Row \(row)\"")
			}
		}
		let before = editor.cursorDescription

		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the cursor is still on Row 60 in the tree layout") {
			editor.cursorDescription == before
		}

		await editor.close()
	}

	@Test("Deleting an outline removes its saved tree layout")
	func deletingTheOutlineRemovesItsSavedLayout() async throws {
		let editor = try await EditorHarness.open(outline)
		let account = try #require(appDelegate.accountManager.localAccount)
		let id = editor.outline.id

		editor.editor.toggleTreeLayout(nil)
		#expect(AppDefaults.shared.isTreeLayout(forOutline: id))

		let document = try #require(account.findDocument(id))
		await editor.close()
		account.deleteDocument(document)

		// The observer runs on the main queue, so wait for it rather than checking straight away.
		try await editor.waitUntil("the deleted outline's saved layout is removed") {
			!AppDefaults.shared.isTreeLayout(forOutline: id)
		}
	}

	#if targetEnvironment(macCatalyst)
	@Test("Clicking a segment of the layout control switches the editor to that layout")
	func layoutControlSegmentsSwitchTheLayout() async throws {
		let editor = try await EditorHarness.open(outline)
		let control = EditorViewController.makeViewLayoutToolbarItem { editor.editor.isTreeLayout }
		let treeSegment = try #require(control.subitems.first { $0.itemIdentifier == .viewTreeLayout })
		let listSegment = try #require(control.subitems.first { $0.itemIdentifier == .viewListLayout })
		let action = try #require(treeSegment.action)

		// A click sends the segment's action up the responder chain, which ends at the editor.
		UIApplication.shared.sendAction(action, to: editor.editor, from: treeSegment, for: nil)
		#expect(editor.editor.isTreeLayout)

		UIApplication.shared.sendAction(try #require(listSegment.action), to: editor.editor, from: listSegment, for: nil)
		#expect(!editor.editor.isTreeLayout)

		await editor.close()
	}
	#endif

	@Test("At compact width a tree-mode outline shows the list layout and the toggle is hidden, then the tree layout returns")
	func compactWidthFallsBackToListAndReturns() async throws {
		let editor = try await EditorHarness.open(outline)
		editor.editor.toggleTreeLayout(nil)
		try await editor.waitUntil("the tree layout has placed every row") {
			self.hasFrames(in: editor.editor.collectionView, count: 4)
		}
		#expect(editor.editor.canPerformAction(#selector(EditorViewController.toggleTreeLayout(_:)), withSender: nil))

		// Slide Over and iPhone are compact width. The editor is a child of the navigation controller, so the
		// navigation controller can override its trait collection the same way the system does for a size change.
		setHorizontalSizeClass(.compact, for: editor.editor)
		try await editor.waitUntil("the list layout is shown at compact width") {
			!(editor.editor.collectionView.collectionViewLayout is EditorTreeLayout)
		}
		#expect(editor.editor.isTreeLayout, "the saved choice stays on while the width is compact")
		#expect(!editor.editor.canPerformAction(#selector(EditorViewController.toggleTreeLayout(_:)), withSender: nil))

		setHorizontalSizeClass(.regular, for: editor.editor)
		try await editor.waitUntil("the tree layout returns when space allows") {
			editor.editor.collectionView.collectionViewLayout is EditorTreeLayout
				&& self.hasFrames(in: editor.editor.collectionView, count: 4)
		}
		#expect(editor.editor.canPerformAction(#selector(EditorViewController.toggleTreeLayout(_:)), withSender: nil))

		await editor.close()
	}

	// MARK: Helpers
	private func setHorizontalSizeClass(_ sizeClass: UIUserInterfaceSizeClass, for editor: EditorViewController) {
		let navigation = try! #require(editor.navigationController)
		navigation.setOverrideTraitCollection(UITraitCollection(horizontalSizeClass: sizeClass), forChild: editor)
	}


	/// The number of connector segments the layout is drawing, or nil if it has no connector decoration.
	private func connectorCount(in collectionView: UICollectionView) -> Int? {
		collectionView.layoutIfNeeded()
		let attributes = (collectionView.collectionViewLayout as? EditorTreeLayout)?
			.layoutAttributesForDecorationView(ofKind: EditorTreeLayout.connectorsKind, at: IndexPath(item: 0, section: 0))
		return (attributes as? EditorTreeConnectorAttributes)?.segments.count
	}

	private func hasFrames(in collectionView: UICollectionView, count: Int) -> Bool {
		collectionView.layoutIfNeeded()
		return (0..<count).allSatisfy { collectionView.layoutAttributesForItem(at: IndexPath(item: $0, section: Outline.Section.rows.rawValue)) != nil }
	}

	private func frame(of index: Int, in collectionView: UICollectionView) throws -> CGRect {
		let indexPath = IndexPath(item: index, section: Outline.Section.rows.rawValue)
		return try #require(collectionView.layoutAttributesForItem(at: indexPath)?.frame)
	}

}
