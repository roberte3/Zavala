//
//  EditorTreeLayout.swift
//  Zavala
//
//  The tree layout for the editor. It uses the same data source, cells and shadow table as the list
//  layout. Only the placement changes, and EditorTreeGeometry decides that. The title, tags and
//  backlinks are stacked full width above and below the grid.
//

import UIKit
import VinOutlineKit

final class EditorTreeLayout: UICollectionViewLayout {

	static let columnWidth: CGFloat = 220
	static let gutter: CGFloat = 24
	static let leadingInset: CGFloat = 20

	/// Used for a row until its cell has been measured.
	static let defaultRowHeight: CGFloat = 32

	/// Used for a stacked cell (title, tags, backlinks) until its cell has been measured.
	static let defaultStackedHeight: CGFloat = 44

	/// Supplies the outline being shown. Set by the editor after creating the layout.
	var outlineProvider: (() -> Outline?)?

	/// Measures the cell at an index path at the given width. Returns nil when the cell isn't on screen.
	var measureCell: ((IndexPath, CGFloat) -> CGFloat?)?

	/// Heights measured from cells. Rows are keyed by row ID so they survive inserts, deletes and moves.
	/// Stacked cells are keyed by their section and item.
	private var measuredHeights = [String: CGFloat]()

	private var attributesByIndexPath = [IndexPath: UICollectionViewLayoutAttributes]()
	private var contentSize: CGSize = .zero
	private var preparedBounds: CGSize = .zero

	private var metrics: EditorTreeGeometry.Metrics {
		EditorTreeGeometry.Metrics(columnWidth: Self.columnWidth, gutter: Self.gutter, leadingInset: Self.leadingInset)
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
		guard let collectionView else {
			contentSize = .zero
			return
		}

		let fullWidth = max(0, collectionView.bounds.width - collectionView.contentInset.left - collectionView.contentInset.right)
		preparedBounds = collectionView.bounds.size

		// Measure the visible cells first, so that this pass lays out their real heights.
		for indexPath in collectionView.indexPathsForVisibleItems {
			let width = indexPath.section == rowsSection() ? Self.columnWidth : fullWidth
			if let height = measureCell?(indexPath, width), let key = cacheKey(for: indexPath) {
				measuredHeights[key] = height
			}
		}

		var y: CGFloat = 0
		var trailing = fullWidth
		for section in 0..<collectionView.numberOfSections {
			if section == rowsSection() {
				let placement = placeRows(in: collectionView, top: y)
				y = placement.bottom
				trailing = max(trailing, placement.trailing + Self.leadingInset)
			} else {
				for item in 0..<collectionView.numberOfItems(inSection: section) {
					let indexPath = IndexPath(item: item, section: section)
					let height = measuredHeights[stackedKey(for: indexPath)] ?? Self.defaultStackedHeight
					let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
					attributes.frame = CGRect(x: 0, y: y, width: fullWidth, height: height)
					attributesByIndexPath[indexPath] = attributes
					y += height
				}
			}
		}

		// Overscroll by half a screen, as the list layout does.
		contentSize = CGSize(width: trailing, height: y + collectionView.bounds.height / 2)
	}

	override var collectionViewContentSize: CGSize {
		contentSize
	}

	override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes] {
		attributesByIndexPath.values.filter { $0.frame.intersects(rect) }
	}

	override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
		attributesByIndexPath[indexPath]
	}

	override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
		// Scrolling doesn't move anything. A width change moves the grid, and a height change moves the overscroll.
		newBounds.width != preparedBounds.width || newBounds.height != preparedBounds.height
	}

	// MARK: Placement

	private func rowsSection() -> Int {
		outlineProvider?()?.adjustedRowsSection.rawValue ?? Outline.Section.rows.rawValue
	}

	/// Places the rows as a grid starting at `top`. Rows that aren't measured yet get the default height.
	private func placeRows(in collectionView: UICollectionView, top: CGFloat) -> EditorTreeGeometry.Placement {
		let section = rowsSection()
		let shadowTable = outlineProvider?()?.shadowTable ?? []
		// Use the smaller of the two counts: during a batch update they can briefly disagree.
		let rows = Array(shadowTable.prefix(collectionView.numberOfItems(inSection: section)))

		let geometry = EditorTreeGeometry(items: Self.items(for: rows))
		let heights = rows.map { measuredHeights[$0.id] ?? Self.defaultRowHeight }
		let placement = geometry.place(heights: heights, metrics: metrics, top: top)

		for (index, frame) in placement.frames.enumerated() {
			let indexPath = IndexPath(item: index, section: section)
			let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
			attributes.frame = frame
			attributesByIndexPath[indexPath] = attributes
		}

		return placement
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

	/// The geometry items for visible rows in shadow-table order. A row's column is its depth from the focused row.
	static func items(for rows: [Row]) -> [EditorTreeGeometry.Item] {
		var indexByRow = [ObjectIdentifier: Int]()
		for (index, row) in rows.enumerated() {
			indexByRow[ObjectIdentifier(row)] = index
		}

		return rows.map { row in
			let parentIndex = (row.parent as? Row).flatMap { indexByRow[ObjectIdentifier($0)] }
			return EditorTreeGeometry.Item(column: max(0, row.currentLevel), parentIndex: parentIndex)
		}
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
