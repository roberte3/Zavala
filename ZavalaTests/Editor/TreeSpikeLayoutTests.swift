//
//  TreeSpikeLayoutTests.swift
//  ZavalaTests
//
//  SPIKE: checks the tree layout's geometry on the small fixture from prototype-plan section 7.
//  Throwaway. Not for merge.
//

import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Tree spike layout", .serialized)
struct TreeSpikeLayoutTests {

	private let fixture = """
	- Tree
	  - An outline mixed with a mind map
	    - easier visualization than an indented outline
	    - basically a right-aligned mind map
	  - Features
	    - Horizontal trees
	      - Drag nodes around
	      - adjust column sizes
	      - easily reposition with keyboard shortcuts
	    - Tabbed interface
	    - Keyboard shortcuts
	      - slightly customizable, but very intuitive by default
	      - details
	    - Focus on a topic
	    - Notes
	    - Labels
	    - Lion features
	      - Full screen
	      - Versions/Autosave
	      - Customizable appearance
	        - background, text color, font
	        - customizable per node
	    - Missing
	  - Workflow integration
	    - Not a replacement for OO
	      - but it works better for me
	    - Importing
	      - Reads OPML
	      - Open or paste indented text
	    - Export options
	      - Exports include notes
	      - OPML
	"""

	private let rowsSection = Outline.Section.rows.rawValue

	/// Opens the fixture in tree mode and returns the layout's frames for each visible row, by topic.
	private func openInTreeMode() async throws -> (EditorHarness, EditorTreeLayout) {
		let harness = try await EditorHarness.open(fixture)
		harness.editor.isTreeLayout = true
		harness.editor.applyCurrentLayout()
		harness.editor.collectionView.layoutIfNeeded()
		let layout = try #require(harness.editor.collectionView.collectionViewLayout as? EditorTreeLayout)
		return (harness, layout)
	}

	private func index(of title: String, in outline: Outline) throws -> Int {
		let rows = try #require(outline.shadowTable)
		return try #require(rows.firstIndex { $0.topic?.string == title }, "no row \(title)")
	}

	private func frame(_ title: String, _ harness: EditorHarness, _ layout: EditorTreeLayout) throws -> CGRect {
		let i = try index(of: title, in: harness.outline)
		let attributes = try #require(layout.layoutAttributesForItem(at: IndexPath(item: i, section: rowsSection)), "no frame for \(title)")
		return attributes.frame
	}

	@Test("Columns follow depth: each level starts further right")
	func columnsFollowDepth() async throws {
		let (harness, layout) = try await openInTreeMode()
		defer { Task { await harness.close() } }

		let tree = try frame("Tree", harness, layout)
		let mind = try frame("An outline mixed with a mind map", harness, layout)
		let easier = try frame("easier visualization than an indented outline", harness, layout)

		#expect(tree.minX < mind.minX)
		#expect(mind.minX < easier.minX)
		#expect(mind.minX - tree.minX == EditorTreeLayout.columnWidth + EditorTreeLayout.gutter)
	}

	@Test("A parent shares its line with its first child, later siblings start a new line")
	func parentSharesLineWithFirstChild() async throws {
		let (harness, layout) = try await openInTreeMode()
		defer { Task { await harness.close() } }

		let tree = try frame("Tree", harness, layout)
		let mind = try frame("An outline mixed with a mind map", harness, layout)
		let easier = try frame("easier visualization than an indented outline", harness, layout)
		let basically = try frame("basically a right-aligned mind map", harness, layout)
		let features = try frame("Features", harness, layout)
		let horizontal = try frame("Horizontal trees", harness, layout)
		let tabbed = try frame("Tabbed interface", harness, layout)

		#expect(tree.minY == mind.minY, "Tree and its first child share a line")
		#expect(mind.minY == easier.minY, "An outline and its first child share a line")
		#expect(basically.minY > easier.minY, "a later sibling is on a new line below")
		#expect(features.minY > basically.minY, "Features is a later sibling, so below the previous subtree")
		#expect(horizontal.minY == features.minY, "Features and Horizontal trees share a line")
		#expect(tabbed.minY > horizontal.minY, "Tabbed interface starts below Horizontal trees' subtree")
	}

	@Test("Each visible leaf gets its own line, and no two rows overlap")
	func oneLinePerLeafNoOverlap() async throws {
		let (harness, layout) = try await openInTreeMode()
		defer { Task { await harness.close() } }

		let rows = try #require(harness.outline.shadowTable)
		var frames = [CGRect]()
		for i in 0..<rows.count {
			let attributes = try #require(layout.layoutAttributesForItem(at: IndexPath(item: i, section: rowsSection)))
			frames.append(attributes.frame)
		}

		let leaves = rows.filter { $0.rows.isEmpty }.count
		let lineTops = Set(frames.map { $0.minY })
		#expect(lineTops.count == leaves, "lines (\(lineTops.count)) should equal leaves (\(leaves))")

		for a in 0..<frames.count {
			for b in (a + 1)..<frames.count where !frames[a].intersection(frames[b]).isEmpty {
				Issue.record("rows \(a) and \(b) overlap: \(frames[a]) \(frames[b])")
			}
		}
	}

	@Test("A parent with visible children gets one connector decoration")
	func connectorsForParents() async throws {
		let (harness, layout) = try await openInTreeMode()
		defer { Task { await harness.close() } }

		let parents = ["Tree", "An outline mixed with a mind map", "Features", "Horizontal trees", "Keyboard shortcuts",
					   "Lion features", "Customizable appearance", "Workflow integration", "Not a replacement for OO",
					   "Importing", "Export options"]
		for parent in parents {
			let i = try index(of: parent, in: harness.outline)
			let attributes = layout.layoutAttributesForDecorationView(ofKind: EditorTreeLayout.connectorKind, at: IndexPath(item: i, section: rowsSection))
			#expect(attributes != nil, "connector for \(parent)")
		}

		let leaf = try index(of: "details", in: harness.outline)
		#expect(layout.layoutAttributesForDecorationView(ofKind: EditorTreeLayout.connectorKind, at: IndexPath(item: leaf, section: rowsSection)) == nil)
	}

	@Test("Typing until a row wraps grows its line and pushes the rows below it down")
	func typingGrowsRowAndMovesRowsBelow() async throws {
		let (harness, layout) = try await openInTreeMode()
		defer { Task { await harness.close() } }

		let topic = "easier visualization than an indented outline"
		let basicallyBefore = try frame("basically a right-aligned mind map", harness, layout)
		let featuresBefore = try frame("Features", harness, layout)

		try await harness.placeCursor(in: topic, at: topic.count)
		try await harness.type(" and then a long run of words that should wrap onto several lines in a narrow column of this width")
		try await Task.sleep(for: .milliseconds(500))
		try await harness.commitTyping()
		harness.editor.collectionView.layoutIfNeeded()

		let typed = topic + " and then a long run of words that should wrap onto several lines in a narrow column of this width"
		let easierAfter = try frame(typed, harness, layout)
		let basicallyAfter = try frame("basically a right-aligned mind map", harness, layout)
		let featuresAfter = try frame("Features", harness, layout)
		let mindAfter = try frame("An outline mixed with a mind map", harness, layout)

		#expect(easierAfter.height > basicallyBefore.height, "the typed row grew (\(easierAfter.height))")
		#expect(basicallyAfter.minY > basicallyBefore.minY, "the sibling below moved down")
		#expect(featuresAfter.minY > featuresBefore.minY, "rows after the grown line moved down")
		#expect(mindAfter.minY == easierAfter.minY, "the parent stays top-aligned with its first child")
	}

	@Test("A 12-level outline is wider than the screen, so it scrolls sideways")
	func deepOutlineScrollsSideways() async throws {
		var deep = ""
		for depth in 0..<12 {
			deep += String(repeating: "  ", count: depth) + "- Level \(depth)\n"
		}
		let harness = try await EditorHarness.open(deep)
		defer { Task { await harness.close() } }
		harness.editor.isTreeLayout = true
		harness.editor.applyCurrentLayout()
		harness.editor.collectionView.layoutIfNeeded()
		let layout = try #require(harness.editor.collectionView.collectionViewLayout as? EditorTreeLayout)

		let deepest = try frame("Level 11", harness, layout)
		let width = harness.editor.collectionView.bounds.width
		print("[TreeSpikeDeep] collection width \(width), deepest maxX \(deepest.maxX), content width \(layout.collectionViewContentSize.width)")
		#expect(deepest.maxX > width, "the deepest column is off-screen")
		#expect(layout.collectionViewContentSize.width >= deepest.maxX, "content size covers the deepest column")
	}

	@Test("Prepare time on a 1,000-row outline (prototype-plan 6.6, target under 8 ms on Mac)")
	func prepareTimeOn1000Rows() async throws {
		// Fixed-seed generator so every run builds the same outline.
		var state: UInt64 = 42
		func next(_ n: Int) -> Int {
			state = state &* 6364136223846793005 &+ 1442695040888963407
			return Int((state >> 33) % UInt64(n))
		}
		let words = ["alpha", "bravo", "charlie", "delta", "echo", "foxtrot", "golf", "hotel", "india", "juliet"]
		var lines = [String]()
		var count = 0
		func topic() -> String {
			let length = 2 + next(12)
			return (0..<length).map { _ in words[next(words.count)] }.joined(separator: " ")
		}
		func emit(depth: Int) {
			let siblings = 1 + next(4)
			for _ in 0..<siblings where count < 1000 {
				count += 1
				lines.append(String(repeating: "  ", count: depth) + "- " + topic())
				if depth < 5 && count < 1000 && next(3) != 0 {
					emit(depth: depth + 1)
				}
			}
		}
		while count < 1000 { emit(depth: 0) }

		let harness = try await EditorHarness.open(lines.joined(separator: "\n"))
		defer { Task { await harness.close() } }
		harness.editor.isTreeLayout = true
		harness.editor.applyCurrentLayout()
		harness.editor.collectionView.layoutIfNeeded()
		let layout = try #require(harness.editor.collectionView.collectionViewLayout as? EditorTreeLayout)

		var times = [Double]()
		for _ in 0..<20 {
			let start = CFAbsoluteTimeGetCurrent()
			layout.prepare()
			times.append((CFAbsoluteTimeGetCurrent() - start) * 1000)
		}
		times.sort()
		let median = times[times.count / 2]
		print("[TreeSpikePerf] rows \(harness.outline.shadowTable?.count ?? -1) prepare median \(median) ms worst \(times.last ?? -1) ms")
		#expect(harness.outline.shadowTable?.count == 1000)
	}

	@Test("Control-Option-Command-T switches between the list and tree layouts, both ways")
	func keyCommandToggles() async throws {
		let harness = try await EditorHarness.open(fixture)
		defer { Task { await harness.close() } }
		let toggle: UIKeyModifierFlags = [.control, .alternate, .command]

		#expect(!harness.editor.isTreeLayout)
		try await harness.press("t", toggle)
		#expect(harness.editor.collectionView.collectionViewLayout is EditorTreeLayout, "on: tree")
		try await harness.press("t", toggle)
		#expect(harness.editor.collectionView.collectionViewLayout is EditorCollectionViewCompositionalLayout, "off: list")
	}

	@Test("Writes a PNG of the tree layout for the design note (spike screenshot)")
	func snapshotTreeLayout() async throws {
		let harness = try await EditorHarness.open(fixture)
		defer { Task { await harness.close() } }
		harness.editor.isTreeLayout = true
		harness.editor.applyCurrentLayout()
		harness.editor.collectionView.layoutIfNeeded()
		try await Task.sleep(for: .milliseconds(300))

		let view = harness.editor.view!
		let renderer = UIGraphicsImageRenderer(bounds: view.bounds)
		let image = renderer.image { _ in
			view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
		}
		let path = "/private/tmp/claude-501/tree-spike-fixtures/snapshot-\(UIDevice.current.userInterfaceIdiom == .pad ? "ipad" : "mac")-tree.png"
		try image.pngData()?.write(to: URL(fileURLWithPath: path))
		print("[TreeSpikeSnapshot] wrote \(path) size \(view.bounds.size)")
	}

	@Test("Toggling back restores the list layout")
	func toggleBackToList() async throws {
		let (harness, _) = try await openInTreeMode()
		defer { Task { await harness.close() } }

		harness.editor.isTreeLayout = false
		harness.editor.applyCurrentLayout()
		#expect(harness.editor.collectionView.collectionViewLayout is EditorCollectionViewCompositionalLayout)
	}
}
