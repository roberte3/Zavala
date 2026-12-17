//
//  EditorTreeGeometry.swift
//  Zavala
//
//  Where each visible row goes in the tree layout: one column per depth, and each parent on the line
//  of its first child. This is plain geometry with no UIKit, so it can be tested from values alone.
//

import CoreGraphics

struct EditorTreeGeometry {

	/// One visible row, in shadow-table order (preorder).
	struct Item: Equatable {
		/// Depth, counted from the focused row.
		var column: Int
		/// Index of the parent in the same array, or nil when the parent isn't visible.
		var parentIndex: Int?
	}

	struct Metrics: Equatable {
		var columnWidth: CGFloat
		var gutter: CGFloat
		var leadingInset: CGFloat
	}

	struct Placement: Equatable {
		/// One frame per item, in the same order as the items.
		var frames: [CGRect]
		/// The bottom edge of the last line.
		var bottom: CGFloat
		/// The right edge of the right-most column in use.
		var trailing: CGFloat
	}

	let items: [Item]

	/// The line of each item. A parent shares its first child's line, and every other item starts a new line.
	private(set) var lines: [Int]

	/// The number of lines. A collapsed row has no visible children, so it counts as a leaf.
	private(set) var lineCount: Int

	init(items: [Item]) {
		self.items = items

		var lines = [Int](repeating: 0, count: items.count)
		var nextLine = 0
		for index in items.indices {
			// In preorder a parent's first visible child comes directly after it, so that child takes the parent's line.
			if let parentIndex = items[index].parentIndex, parentIndex == index - 1 {
				lines[index] = lines[index - 1]
			} else {
				lines[index] = nextLine
				nextLine += 1
			}
		}

		self.lines = lines
		self.lineCount = nextLine
	}

	/// The left edge of a column.
	func x(column: Int, metrics: Metrics) -> CGFloat {
		metrics.leadingInset + CGFloat(column) * (metrics.columnWidth + metrics.gutter)
	}

	/// Places every item. A line is as tall as its tallest item, and the lines stack from `top`.
	func place(heights: [CGFloat], metrics: Metrics, top: CGFloat = 0) -> Placement {
		func height(at index: Int) -> CGFloat {
			index < heights.count ? heights[index] : 0
		}

		var lineHeights = [CGFloat](repeating: 0, count: lineCount)
		for index in items.indices {
			lineHeights[lines[index]] = max(lineHeights[lines[index]], height(at: index))
		}

		var lineTops = [CGFloat](repeating: 0, count: lineCount)
		var runningTop = top
		for line in 0..<lineCount {
			lineTops[line] = runningTop
			runningTop += lineHeights[line]
		}

		var frames = [CGRect]()
		frames.reserveCapacity(items.count)
		var trailing: CGFloat = 0
		for index in items.indices {
			let frame = CGRect(x: x(column: items[index].column, metrics: metrics),
							   y: lineTops[lines[index]],
							   width: metrics.columnWidth,
							   height: height(at: index))
			frames.append(frame)
			trailing = max(trailing, frame.maxX)
		}

		return Placement(frames: frames, bottom: runningTop, trailing: trailing)
	}
}
