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
		/// The width of a column that has no override.
		var columnWidth: CGFloat
		var gutter: CGFloat
		var leadingInset: CGFloat
		/// Widths the user has set for individual columns, by column index.
		var widthOverrides: [Int: CGFloat] = [:]

		func width(of column: Int) -> CGFloat {
			widthOverrides[column] ?? columnWidth
		}
	}

	struct Placement: Equatable {
		/// One frame per item, in the same order as the items.
		var frames: [CGRect]
		/// The bottom edge of the last line.
		var bottom: CGFloat
		/// The right edge of the right-most column in use.
		var trailing: CGFloat
	}

	/// A straight piece of a connector: horizontal or vertical.
	struct Segment: Equatable {
		var from: CGPoint
		var to: CGPoint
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

	/// The left edge of a column. Each column before it contributes its own width and a gutter.
	func x(column: Int, metrics: Metrics) -> CGFloat {
		let widthsBefore = (0..<max(0, column)).reduce(CGFloat(0)) { $0 + metrics.width(of: $1) + metrics.gutter }
		return metrics.leadingInset + widthsBefore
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
							   width: metrics.width(of: items[index].column),
							   height: height(at: index))
			frames.append(frame)
			trailing = max(trailing, frame.maxX)
		}

		return Placement(frames: frames, bottom: runningTop, trailing: trailing)
	}

	/// The connectors from each parent to its visible children. A parent gets a stub from its right edge to a spine,
	/// the spine runs down to its last child, and each child gets a tick. The spine sits half a gutter left of the children.
	/// `rowCenterOffset` is where the connector meets a row, measured down from the row's top.
	func connectors(frames: [CGRect], metrics: Metrics, rowCenterOffset: CGFloat) -> [Segment] {
		var childrenByParent = [Int: [Int]]()
		for index in items.indices {
			if let parentIndex = items[index].parentIndex {
				childrenByParent[parentIndex, default: []].append(index)
			}
		}

		var segments = [Segment]()
		for parentIndex in items.indices {
			guard let children = childrenByParent[parentIndex], let first = children.first, let last = children.last,
				  frames.indices.contains(parentIndex), frames.indices.contains(last) else { continue }

			let parentY = frames[parentIndex].minY + rowCenterOffset
			let spineX = frames[first].minX - metrics.gutter / 2
			let firstY = frames[first].minY + rowCenterOffset
			let lastY = frames[last].minY + rowCenterOffset

			segments.append(Segment(from: CGPoint(x: frames[parentIndex].maxX, y: parentY), to: CGPoint(x: spineX, y: parentY)))
			segments.append(Segment(from: CGPoint(x: spineX, y: firstY), to: CGPoint(x: spineX, y: lastY)))
			for child in children {
				let childY = frames[child].minY + rowCenterOffset
				segments.append(Segment(from: CGPoint(x: spineX, y: childY), to: CGPoint(x: frames[child].minX, y: childY)))
			}
		}
		return segments
	}
}
