//
//  EditorTreeLayout.swift
//  Zavala
//
//  SPIKE: throwaway prototype of a Tree-style horizontal layout. Not for merge.
//  See Tree-Fork/prototype-plan.md (section 5) for the algorithm.
//

import UIKit
import VinOutlineKit

// SPIKE: attributes for the connector lines drawn for one parent and its visible children.
// Segments are pairs of absolute content-space points: start, end, start, end, ...
final class EditorTreeConnectorAttributes: UICollectionViewLayoutAttributes {
	var segments: [CGPoint] = []

	override func copy(with zone: NSZone? = nil) -> Any {
		let copy = super.copy(with: zone) as! EditorTreeConnectorAttributes
		copy.segments = segments
		return copy
	}

	override func isEqual(_ object: Any?) -> Bool {
		guard let other = object as? EditorTreeConnectorAttributes else { return false }
		return super.isEqual(object) && other.segments == segments
	}
}

// SPIKE: draws the connector segments in the gutter between a parent's column and its children's column.
final class EditorTreeConnectorView: UICollectionReusableView {
	private var segments: [CGPoint] = []
	private var origin: CGPoint = .zero

	override init(frame: CGRect) {
		super.init(frame: frame)
		// Without this the decoration view's background renders black in snapshots.
		backgroundColor = .clear
		isOpaque = false
	}

	required init?(coder: NSCoder) {
		super.init(coder: coder)
		backgroundColor = .clear
		isOpaque = false
	}

	override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
		super.apply(layoutAttributes)
		guard let attributes = layoutAttributes as? EditorTreeConnectorAttributes else { return }
		segments = attributes.segments
		origin = attributes.frame.origin
		setNeedsDisplay()
	}

	override func draw(_ rect: CGRect) {
		guard let context = UIGraphicsGetCurrentContext() else { return }
		context.setStrokeColor(UIColor.separator.cgColor)
		context.setLineWidth(1)
		var index = 0
		while index + 1 < segments.count {
			let start = CGPoint(x: segments[index].x - origin.x, y: segments[index].y - origin.y)
			let end = CGPoint(x: segments[index + 1].x - origin.x, y: segments[index + 1].y - origin.y)
			context.move(to: start)
			context.addLine(to: end)
			index += 2
		}
		context.strokePath()
	}
}

// SPIKE: Tree-style layout. One column per depth level, a parent on the same line as its first child,
// later siblings start a new line below the previous sibling's subtree.
final class EditorTreeLayout: UICollectionViewLayout {

	static let connectorKind = "connector"

	static let columnWidth: CGFloat = 220
	static let gutter: CGFloat = 24
	static let leadingInset: CGFloat = 20
	static let defaultRowHeight: CGFloat = 32
	static let defaultOtherHeight: CGFloat = 44
	static let textMidOffset: CGFloat = 16

	/// Supplies the outline being shown. Set by the editor after creating the layout.
	var outlineProvider: (() -> Outline?)?

	// Heights measured from cells. Rows are keyed by row ID so they survive inserts, deletes and moves.
	private var measuredHeights = [String: CGFloat]()

	private var itemAttributes = [IndexPath: UICollectionViewLayoutAttributes]()
	private var connectorAttributes = [IndexPath: EditorTreeConnectorAttributes]()
	private var contentSize: CGSize = .zero
	private var preparedWidth: CGFloat = 0

	private var rowsSection: Int { Outline.Section.rows.rawValue }

	override init() {
		super.init()
		// Decoration views are registered on the layout, not the collection view.
		register(EditorTreeConnectorView.self, forDecorationViewOfKind: EditorTreeLayout.connectorKind)
	}

	required init?(coder: NSCoder) {
		super.init(coder: coder)
		register(EditorTreeConnectorView.self, forDecorationViewOfKind: EditorTreeLayout.connectorKind)
	}

	// MARK: Public helpers used by the editor

	/// Records a height measured from a cell that is being displayed. Invalidates if it changed.
	func noteMeasuredHeight(_ height: CGFloat, for indexPath: IndexPath) {
		let key = measurementKey(for: indexPath)
		let old = measuredHeights[key] ?? 0
		guard abs(old - height) > 0.5 else { return }
		measuredHeights[key] = height
		invalidateLayout()
	}

	// MARK: UICollectionViewLayout

	override func prepare() {
		super.prepare()

		itemAttributes = [:]
		connectorAttributes = [:]
		guard let collectionView else {
			contentSize = .zero
			return
		}

		let fullWidth = max(0, collectionView.bounds.width - collectionView.contentInset.left - collectionView.contentInset.right)
		preparedWidth = collectionView.bounds.width
		let sectionCount = collectionView.numberOfSections
		var y: CGFloat = 0
		var maxX: CGFloat = fullWidth

		for section in 0..<sectionCount {
			if section == rowsSection {
				let (gridBottom, gridMaxX) = layoutRowsGrid(collectionView: collectionView, top: y)
				y = gridBottom
				maxX = max(maxX, gridMaxX + EditorTreeLayout.leadingInset)
			} else {
				for item in 0..<collectionView.numberOfItems(inSection: section) {
					let indexPath = IndexPath(item: item, section: section)
					let height = measuredHeights[measurementKey(for: indexPath)] ?? EditorTreeLayout.defaultOtherHeight
					let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
					attributes.frame = CGRect(x: 0, y: y, width: fullWidth, height: height)
					itemAttributes[indexPath] = attributes
					y += height
				}
			}
		}

		// Allow the editor overscroll by 50%, as the list layout does.
		contentSize = CGSize(width: maxX, height: y + collectionView.visibleSize.height / 2)
	}

	override var collectionViewContentSize: CGSize {
		return contentSize
	}

	override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
		var result = [UICollectionViewLayoutAttributes]()
		for attributes in itemAttributes.values where attributes.frame.intersects(rect) {
			result.append(attributes)
		}
		for attributes in connectorAttributes.values where attributes.frame.intersects(rect) {
			result.append(attributes)
		}
		return result
	}

	override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
		return itemAttributes[indexPath]
	}

	override func layoutAttributesForDecorationView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
		guard elementKind == EditorTreeLayout.connectorKind else { return nil }
		return connectorAttributes[indexPath]
	}

	override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
		// Scrolling doesn't change positions; only a width change does.
		return newBounds.width != preparedWidth
	}

	override func shouldInvalidateLayout(forPreferredLayoutAttributes preferredAttributes: UICollectionViewLayoutAttributes, withOriginalAttributes originalAttributes: UICollectionViewLayoutAttributes) -> Bool {
		let key = measurementKey(for: preferredAttributes.indexPath)
		let old = measuredHeights[key] ?? 0
		return abs(old - preferredAttributes.size.height) > 0.5
	}

	override func invalidationContext(forPreferredLayoutAttributes preferredAttributes: UICollectionViewLayoutAttributes, withOriginalAttributes originalAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutInvalidationContext {
		// SPIKE: log to confirm the self-sizing path fires while typing.
		print("[TreeSpike] self-sizing invalidation for \(preferredAttributes.indexPath): \(originalAttributes.size.height) -> \(preferredAttributes.size.height)")
		measuredHeights[measurementKey(for: preferredAttributes.indexPath)] = preferredAttributes.size.height
		return super.invalidationContext(forPreferredLayoutAttributes: preferredAttributes, withOriginalAttributes: originalAttributes)
	}

	// MARK: Grid

	/// Lays out the rows section as a grid starting at `top`. Returns the bottom edge and the right-most edge used.
	private func layoutRowsGrid(collectionView: UICollectionView, top: CGFloat) -> (CGFloat, CGFloat) {
		let rows = outlineProvider?()?.shadowTable ?? []
		// Size from both sources: during a batch update they can briefly disagree.
		let count = min(rows.count, collectionView.numberOfItems(inSection: rowsSection))
		guard count > 0 else { return (top, 0) }

		var lineForRow = [Int](repeating: 0, count: count)
		var columnForRow = [Int](repeating: 0, count: count)
		var nextLine = 0

		for index in 0..<count {
			let row = rows[index]
			// A row whose parent is the row right before it is that parent's first child: share its line.
			if index > 0, let parent = row.parent as? Row, parent === rows[index - 1] {
				lineForRow[index] = lineForRow[index - 1]
			} else {
				lineForRow[index] = nextLine
				nextLine += 1
			}
			columnForRow[index] = max(0, row.currentLevel)
		}

		var lineHeights = [CGFloat](repeating: 0, count: nextLine)
		var rowHeights = [CGFloat](repeating: 0, count: count)
		for index in 0..<count {
			let height = measuredHeights[measurementKey(for: IndexPath(item: index, section: rowsSection), row: rows[index])] ?? EditorTreeLayout.defaultRowHeight
			rowHeights[index] = height
			lineHeights[lineForRow[index]] = max(lineHeights[lineForRow[index]], height)
		}

		var lineTops = [CGFloat](repeating: 0, count: nextLine)
		var runningTop = top
		for line in 0..<nextLine {
			lineTops[line] = runningTop
			runningTop += lineHeights[line]
		}

		func columnX(_ column: Int) -> CGFloat {
			return EditorTreeLayout.leadingInset + CGFloat(column) * (EditorTreeLayout.columnWidth + EditorTreeLayout.gutter)
		}

		var rightEdge: CGFloat = 0
		for index in 0..<count {
			let indexPath = IndexPath(item: index, section: rowsSection)
			let frame = CGRect(x: columnX(columnForRow[index]),
							   y: lineTops[lineForRow[index]],
							   width: EditorTreeLayout.columnWidth,
							   height: rowHeights[index])
			let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
			attributes.frame = frame
			itemAttributes[indexPath] = attributes
			rightEdge = max(rightEdge, frame.maxX)
		}

		// Connectors: one decoration per parent that has visible children.
		var childrenOf = [Int: [Int]]()
		for index in 0..<count {
			if let parent = rows[index].parent as? Row, let parentIndex = parent.shadowTableIndex, parentIndex < count, rows[parentIndex] === parent {
				childrenOf[parentIndex, default: []].append(index)
			}
		}

		for (parentIndex, children) in childrenOf {
			let parentColumn = columnForRow[parentIndex]
			let parentRight = columnX(parentColumn) + EditorTreeLayout.columnWidth
			let spineX = parentRight + EditorTreeLayout.gutter / 2
			func midY(_ index: Int) -> CGFloat {
				return lineTops[lineForRow[index]] + EditorTreeLayout.textMidOffset
			}

			var segments = [CGPoint]()
			// Stub from the parent to the spine
			segments.append(CGPoint(x: parentRight, y: midY(parentIndex)))
			segments.append(CGPoint(x: spineX, y: midY(parentIndex)))
			// Spine from the first child to the last child
			if let first = children.first, let last = children.last {
				segments.append(CGPoint(x: spineX, y: midY(first)))
				segments.append(CGPoint(x: spineX, y: midY(last)))
			}
			// Ticks to each child
			for child in children {
				segments.append(CGPoint(x: spineX, y: midY(child)))
				segments.append(CGPoint(x: columnX(columnForRow[child]), y: midY(child)))
			}

			let xs = segments.map { $0.x }
			let ys = segments.map { $0.y }
			let bounds = CGRect(x: xs.min() ?? 0, y: ys.min() ?? 0,
								width: (xs.max() ?? 0) - (xs.min() ?? 0),
								height: (ys.max() ?? 0) - (ys.min() ?? 0))
			let indexPath = IndexPath(item: parentIndex, section: rowsSection)
			let attributes = EditorTreeConnectorAttributes(forDecorationViewOfKind: EditorTreeLayout.connectorKind, with: indexPath)
			attributes.frame = bounds.insetBy(dx: -2, dy: -2)
			attributes.zIndex = -1
			attributes.segments = segments
			connectorAttributes[indexPath] = attributes
		}

		return (runningTop, rightEdge)
	}

	// MARK: Keys

	private func measurementKey(for indexPath: IndexPath) -> String {
		if indexPath.section == rowsSection, let rows = outlineProvider?()?.shadowTable, indexPath.item < rows.count {
			return measurementKey(for: indexPath, row: rows[indexPath.item])
		}
		return "item:\(indexPath.section).\(indexPath.item)"
	}

	private func measurementKey(for indexPath: IndexPath, row: Row) -> String {
		return "row:\(row.id)"
	}
}
