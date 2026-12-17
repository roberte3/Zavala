//
//  EditorTreeGeometryTests.swift
//  ZavalaTests
//
//  The tree layout's columns and lines, checked from plain values. Each item is a visible row in
//  preorder, so a parent's first visible child is always the item right after it.
//

import CoreGraphics
import Testing
@testable import Zavala

@Suite("Tree layout geometry")
struct EditorTreeGeometryTests {

	private let metrics = EditorTreeGeometry.Metrics(columnWidth: 200, gutter: 20, leadingInset: 10)

	// Alpha
	//   Alpha-1
	//   Alpha-2
	// Bravo
	private let twoLevels = [
		EditorTreeGeometry.Item(column: 0, parentIndex: nil),
		EditorTreeGeometry.Item(column: 1, parentIndex: 0),
		EditorTreeGeometry.Item(column: 1, parentIndex: 0),
		EditorTreeGeometry.Item(column: 0, parentIndex: nil),
	]

	@Test("Each parent shares a line with its first child, and the other rows start their own lines")
	func parentSharesFirstChildLine() {
		let geometry = EditorTreeGeometry(items: twoLevels)

		#expect(geometry.lines == [0, 0, 1, 2])
	}

	@Test("The number of lines equals the number of visible leaves, counting a collapsed row as a leaf")
	func linesEqualVisibleLeaves() {
		// Alpha is collapsed, so it has no visible children and is a leaf on its own line.
		let collapsed = [
			EditorTreeGeometry.Item(column: 0, parentIndex: nil),
			EditorTreeGeometry.Item(column: 0, parentIndex: nil),
		]
		#expect(EditorTreeGeometry(items: collapsed).lineCount == 2)

		// Alpha has children Alpha-1 (which has its own child) and Alpha-2. Leaves: Alpha-1-1, Alpha-2, Bravo.
		let deep = [
			EditorTreeGeometry.Item(column: 0, parentIndex: nil),
			EditorTreeGeometry.Item(column: 1, parentIndex: 0),
			EditorTreeGeometry.Item(column: 2, parentIndex: 1),
			EditorTreeGeometry.Item(column: 1, parentIndex: 0),
			EditorTreeGeometry.Item(column: 0, parentIndex: nil),
		]
		#expect(EditorTreeGeometry(items: deep).lineCount == 3)
	}

	@Test("A chain of first children all stays on one line")
	func firstChildChainSharesOneLine() {
		let chain = [
			EditorTreeGeometry.Item(column: 0, parentIndex: nil),
			EditorTreeGeometry.Item(column: 1, parentIndex: 0),
			EditorTreeGeometry.Item(column: 2, parentIndex: 1),
		]
		let geometry = EditorTreeGeometry(items: chain)

		#expect(geometry.lines == [0, 0, 0])
		#expect(geometry.lineCount == 1)
	}

	@Test("A parent's frame shares its first child's top")
	func parentFrameSharesFirstChildTop() {
		let heights: [CGFloat] = [30, 40, 20, 25]
		let placement = EditorTreeGeometry(items: twoLevels).place(heights: heights, metrics: metrics)

		#expect(placement.frames[0].minY == placement.frames[1].minY)
	}

	@Test("Each depth is its own column, so a child starts to the right of its parent")
	func columnsFollowDepth() {
		let placement = EditorTreeGeometry(items: twoLevels).place(heights: [30, 40, 20, 25], metrics: metrics)

		#expect(placement.frames[0].minX == 10)
		#expect(placement.frames[1].minX == 230)
		#expect(placement.frames[2].minX == 230)
		#expect(placement.frames[3].minX == 10)
	}

	@Test("Later siblings start below the subtree above them, with a line as tall as its tallest item")
	func linesStackByTallestItem() {
		let heights: [CGFloat] = [30, 40, 20, 25]
		let placement = EditorTreeGeometry(items: twoLevels).place(heights: heights, metrics: metrics)

		// Line 0 holds Alpha and Alpha-1, so it is 40 tall. Line 1 holds Alpha-2, and line 2 holds Bravo.
		#expect(placement.frames[1].minY == 0)
		#expect(placement.frames[2].minY == 40)
		#expect(placement.frames[3].minY == 60)
		#expect(placement.bottom == 85)
	}

	@Test("The trailing edge is the right edge of the right-most column in use")
	func trailingEdgeFollowsDeepestColumn() {
		let placement = EditorTreeGeometry(items: twoLevels).place(heights: [30, 40, 20, 25], metrics: metrics)

		#expect(placement.trailing == 430)
	}

	@Test("Missing heights count as zero rather than crashing")
	func missingHeightsDoNotCrash() {
		let placement = EditorTreeGeometry(items: twoLevels).place(heights: [30], metrics: metrics)

		#expect(placement.frames.count == 4)
		#expect(placement.bottom == 30)
	}

}
