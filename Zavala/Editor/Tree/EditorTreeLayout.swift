//
//  EditorTreeLayout.swift
//  Zavala
//
//  The tree layout for the editor. It uses the same data source, cells and shadow table as the list
//  layout. Only the placement changes, and EditorTreeGeometry decides that. The title and tags form a
//  title node in column 0 on line 0, the rows are a grid to its right, and the backlinks are stacked
//  full width below the grid.
//

import UIKit
import VinOutlineKit

final class EditorTreeLayout: UICollectionViewLayout {

	static let columnWidth: CGFloat = 220
	static let gutter: CGFloat = 24
	static let leadingInset: CGFloat = 20

	/// The narrowest a column can be dragged to.
	static let minimumColumnWidth: CGFloat = 120

	/// Used for a row until its cell has been measured.
	static let defaultRowHeight: CGFloat = 32

	/// Used for a stacked cell (title, tags, backlinks) until its cell has been measured.
	static let defaultStackedHeight: CGFloat = 44

	/// Supplies the outline being shown. Set by the editor after creating the layout.
	var outlineProvider: (() -> Outline?)?

	/// Called at the end of each prepare, so the column ruler can follow the columns.
	var didPrepare: (() -> Void)?

	/// Widths the user has dragged columns to, by column index. A column without one uses the default width.
	/// Changing them lays the grid out again.
	var columnWidthOverrides: [Int: CGFloat] = [:] {
		didSet {
			guard oldValue != columnWidthOverrides else { return }
			invalidateLayout()
		}
	}

	/// The number of grid columns in the last placement, counting the title node's column when it is shown.
	private(set) var columnCount = 0

	/// 1 when the title node is in column 0 and rows start at column 1, otherwise 0.
	private(set) var rowColumnOffset = 0

	/// Measures the cell at an index path at the given width. Returns nil when the cell isn't on screen.
	var measureCell: ((IndexPath, CGFloat) -> CGFloat?)?

	/// Heights measured from cells. Rows are keyed by row ID so they survive inserts, deletes and moves.
	/// Stacked cells are keyed by their section and item.
	private var measuredHeights = [String: CGFloat]()

	private var attributesByIndexPath = [IndexPath: UICollectionViewLayoutAttributes]()
	/// The last placement of every item this layout has placed. A row that a batch update removes, such as one hidden
	/// by a collapse, has no place in the new layout, so UIKit asks for its last placement. The layout is prepared more
	/// than once during an update, so this can't be just the previous layout.
	private var lastPlacementByIndexPath = [IndexPath: UICollectionViewLayoutAttributes]()
	private var contentSize: CGSize = .zero
	private var preparedBounds: CGSize = .zero

	/// The kind of the connector decoration view.
	static let connectorsKind = "EditorTreeConnectors"

	/// The connectors between parents and children in the last placement.
	private(set) var connectorSegments: [EditorTreeGeometry.Segment] = []
	private var connectorAttributes: EditorTreeConnectorAttributes?

	private var metrics: EditorTreeGeometry.Metrics {
		EditorTreeGeometry.Metrics(columnWidth: Self.columnWidth, gutter: Self.gutter, leadingInset: Self.leadingInset,
								   widthOverrides: columnWidthOverrides)
	}

	/// The left edge and width of a grid column in the last placement.
	func horizontalExtent(ofColumn column: Int) -> (minX: CGFloat, width: CGFloat) {
		(EditorTreeGeometry(items: []).x(column: column, metrics: metrics), metrics.width(of: column))
	}

	override init() {
		super.init()
		registerDecorations()
	}

	required init?(coder: NSCoder) {
		super.init(coder: coder)
		registerDecorations()
	}

	private func registerDecorations() {
		register(EditorTreeConnectorsView.self, forDecorationViewOfKind: Self.connectorsKind)
	}

	/// Records a height measured from a cell. Invalidates the layout if the height changed.
	func noteMeasuredHeight(_ height: CGFloat, for indexPath: IndexPath) {
		guard let key = cacheKey(for: indexPath) else { return }
		let old = measuredHeights[key] ?? 0
		guard abs(old - height) > 0.5 else { return }
		measuredHeights[key] = height
		invalidateLayout()
	}

	// MARK: UICollectionViewLayout

	override func prepare() {
		super.prepare()

		attributesByIndexPath = [:]
		connectorSegments = []
		connectorAttributes = nil
		guard let collectionView else {
			contentSize = .zero
			return
		}

		let fullWidth = max(0, collectionView.bounds.width - collectionView.contentInset.left - collectionView.contentInset.right)
		preparedBounds = collectionView.bounds.size
		let hasTitleNode = !titleNodeIndexPaths(in: collectionView).isEmpty

		// Measure the visible cells first, so that this pass lays out their real heights, each at its column's width.
		for indexPath in collectionView.indexPathsForVisibleItems {
			let width = isGridSection(indexPath.section) ? metrics.width(of: gridColumn(for: indexPath, hasTitleNode: hasTitleNode)) : fullWidth
			if let height = measureCell?(indexPath, width), let key = cacheKey(for: indexPath) {
				measuredHeights[key] = height
			}
		}

		let placement = placeGrid(in: collectionView, top: 0)
		var y = placement.bottom
		let trailing = max(fullWidth, placement.trailing + Self.leadingInset)

		// Backlinks sit below the grid, stacked full width.
		let backlinksSection = Outline.Section.backlinks.rawValue
		if backlinksSection < collectionView.numberOfSections {
			for item in 0..<collectionView.numberOfItems(inSection: backlinksSection) {
				let indexPath = IndexPath(item: item, section: backlinksSection)
				let height = measuredHeights[stackedKey(for: indexPath)] ?? Self.defaultStackedHeight
				let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
				attributes.frame = CGRect(x: 0, y: y, width: fullWidth, height: height)
				attributesByIndexPath[indexPath] = attributes
				y += height
			}
		}

		// Overscroll by half a screen, as the list layout does.
		contentSize = CGSize(width: trailing, height: y + collectionView.bounds.height / 2)

		// The connectors cover the whole grid and sit behind the cells.
		let connectors = EditorTreeConnectorAttributes(forDecorationViewOfKind: Self.connectorsKind, with: IndexPath(item: 0, section: 0))
		connectors.frame = CGRect(origin: .zero, size: contentSize)
		connectors.zIndex = -1
		connectors.segments = connectorSegments
		connectorAttributes = connectors

		lastPlacementByIndexPath.merge(attributesByIndexPath) { _, placed in placed }
		didPrepare?()
	}

	override var collectionViewContentSize: CGSize {
		contentSize
	}

	// UIKit warns "has cached frame mismatch" when the attributes it gets back are the objects the layout caches, so
	// each call returns copies, as the list layout does.
	override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes] {
		var elements: [UICollectionViewLayoutAttributes] = attributesByIndexPath.values.filter { $0.frame.intersects(rect) }.map(copy)
		if let connectorAttributes, connectorAttributes.frame.intersects(rect) {
			elements.append(copy(connectorAttributes))
		}
		return elements
	}

	override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
		if let attributes = attributesByIndexPath[indexPath] {
			return copy(attributes)
		}
		// A row that a collapse hid is no longer placed, but UIKit still asks for it while the update runs.
		return lastPlacementByIndexPath[indexPath].map(copy)
	}

	override func layoutAttributesForDecorationView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
		elementKind == Self.connectorsKind ? connectorAttributes.map(copy) : nil
	}

	private func copy(_ attributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
		attributes.copy() as? UICollectionViewLayoutAttributes ?? attributes
	}

	override func finalLayoutAttributesForDisappearingItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
		// Without this UIKit fails with "missing final attributes" when a collapse removes rows.
		guard let attributes = lastPlacementByIndexPath[indexPath] else { return nil }
		return copy(attributes)
	}

	override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
		// Scrolling doesn't move anything. A width change moves the grid, and a height change moves the overscroll.
		newBounds.width != preparedBounds.width || newBounds.height != preparedBounds.height
	}

	// MARK: Placement

	private func rowsSection() -> Int {
		outlineProvider?()?.adjustedRowsSection.rawValue ?? Outline.Section.rows.rawValue
	}

	/// The title, tags and rows are placed in the grid. Backlinks are not.
	private func isGridSection(_ section: Int) -> Bool {
		section == Outline.Section.title.rawValue || section == Outline.Section.tags.rawValue || section == rowsSection()
	}

	/// The index paths of the title node's cells: the title, then the tags and the tag input, in order.
	private func titleNodeIndexPaths(in collectionView: UICollectionView) -> [IndexPath] {
		[Outline.Section.title.rawValue, Outline.Section.tags.rawValue].flatMap { section -> [IndexPath] in
			guard section < collectionView.numberOfSections else { return [] }
			return (0..<collectionView.numberOfItems(inSection: section)).map { IndexPath(item: $0, section: section) }
		}
	}

	/// Places the title node and the rows as one grid starting at `top`. The title node is column 0 on line 0,
	/// and the first root row shares its line. Its cells are stacked inside the node. Rows that aren't measured
	/// yet get the default height.
	private func placeGrid(in collectionView: UICollectionView, top: CGFloat) -> EditorTreeGeometry.Placement {
		let section = rowsSection()
		let shadowTable = outlineProvider?()?.shadowTable ?? []
		// Use the smaller of the two counts: during a batch update they can briefly disagree.
		let rows = Array(shadowTable.prefix(collectionView.numberOfItems(inSection: section)))

		let nodeCells = titleNodeIndexPaths(in: collectionView)
		let hasTitleNode = !nodeCells.isEmpty
		columnCount = 0
		rowColumnOffset = hasTitleNode ? 1 : 0
		let nodeCellHeights = nodeCells.map { measuredHeights[stackedKey(for: $0)] ?? Self.defaultStackedHeight }

		var heights = rows.map { measuredHeights[$0.id] ?? Self.defaultRowHeight }
		if hasTitleNode {
			heights.insert(nodeCellHeights.reduce(0, +), at: 0)
		}

		let items = Self.items(for: rows, hasTitleNode: hasTitleNode)
		let geometry = EditorTreeGeometry(items: items)
		let placement = geometry.place(heights: heights, metrics: metrics, top: top)
		columnCount = (items.map(\.column).max() ?? -1) + 1

		let rowOffset = hasTitleNode ? 1 : 0
		if hasTitleNode {
			var nodeY = placement.frames[0].minY
			for (cellIndex, indexPath) in nodeCells.enumerated() {
				let height = nodeCellHeights[cellIndex]
				let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
				attributes.frame = CGRect(x: placement.frames[0].minX, y: nodeY, width: placement.frames[0].width, height: height)
				attributesByIndexPath[indexPath] = attributes
				nodeY += height
			}
		}

		for index in rows.indices {
			let indexPath = IndexPath(item: index, section: section)
			let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
			attributes.frame = placement.frames[index + rowOffset]
			attributesByIndexPath[indexPath] = attributes
		}

		connectorSegments = geometry.connectors(frames: placement.frames, metrics: metrics, rowCenterOffset: Self.defaultRowHeight / 2)
		return placement
	}

	/// The grid column a cell sits in: the title node's column for the title and tags, and a row's column for a row.
	private func gridColumn(for indexPath: IndexPath, hasTitleNode: Bool) -> Int {
		let rowOffset = hasTitleNode ? 1 : 0
		guard indexPath.section == rowsSection() else { return 0 }
		let shadowTable = outlineProvider?()?.shadowTable ?? []
		guard indexPath.item < shadowTable.count else { return rowOffset }
		return max(0, shadowTable[indexPath.item].currentLevel) + rowOffset
	}

	/// The key a cell's height is cached under, or nil if the cell is not a row in the shadow table.
	private func cacheKey(for indexPath: IndexPath) -> String? {
		if indexPath.section == rowsSection() {
			let shadowTable = outlineProvider?()?.shadowTable ?? []
			guard indexPath.item < shadowTable.count else { return nil }
			return shadowTable[indexPath.item].id
		}
		return stackedKey(for: indexPath)
	}

	private func stackedKey(for indexPath: IndexPath) -> String {
		"stacked:\(indexPath.section).\(indexPath.item)"
	}

	/// The geometry items for the title node (when shown) and the visible rows, in order. The title node is item 0.
	/// A row's column is its depth from the focused row, plus one column when the title node is shown. A root row's
	/// parent is the title node, so the first root shares its line.
	static func items(for rows: [Row], hasTitleNode: Bool) -> [EditorTreeGeometry.Item] {
		let rowOffset = hasTitleNode ? 1 : 0
		var indexByRow = [ObjectIdentifier: Int]()
		for (index, row) in rows.enumerated() {
			indexByRow[ObjectIdentifier(row)] = index + rowOffset
		}

		var items = hasTitleNode ? [EditorTreeGeometry.Item(column: 0, parentIndex: nil)] : []
		for row in rows {
			let visibleParent = (row.parent as? Row).flatMap { indexByRow[ObjectIdentifier($0)] }
			let parentIndex = visibleParent ?? (hasTitleNode ? 0 : nil)
			items.append(EditorTreeGeometry.Item(column: max(0, row.currentLevel) + rowOffset, parentIndex: parentIndex))
		}
		return items
	}

}

extension UIView {

	/// True when this view sits in a collection view that uses the editor's tree layout.
	var isInEditorTreeLayout: Bool {
		var view = superview
		while let current = view {
			if let collectionView = current as? UICollectionView {
				return collectionView.collectionViewLayout is EditorTreeLayout
			}
			view = current.superview
		}
		return false
	}

}
