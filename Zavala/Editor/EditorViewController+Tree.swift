//
//  EditorViewController+Tree.swift
//  Zavala
//
//  Switches the editor between the list layout and the tree layout. Both use the same data source,
//  cells and shadow table, so only the layout changes.
//

import UIKit
import VinOutlineKit

extension EditorViewController {

	/// The tree layout is used when it's turned on, except while searching, which uses the list layout.
	var usesTreeLayout: Bool {
		isTreeLayout && !isSearching
	}

	@objc func toggleTreeLayout(_ sender: Any?) {
		applyTreeLayout(!isTreeLayout)
	}

	/// Switches the outline between the list and tree layouts. The choice is saved for this outline on this device,
	/// and the cursor stays on its row.
	func applyTreeLayout(_ on: Bool) {
		guard on != isTreeLayout else { return }
		let cursor = currentCoordinates

		isTreeLayout = on
		if let outline {
			AppDefaults.shared.setTreeLayout(on, forOutline: outline.id)
		}

		collectionView.setCollectionViewLayout(layoutForCurrentMode(), animated: false)
		collectionView.reloadData()

		// The offset from the other layout doesn't apply here, so start at the leading edge and keep the vertical position.
		collectionView.setContentOffset(CGPoint(x: -collectionView.adjustedContentInset.left, y: collectionView.contentOffset.y), animated: false)

		// Reloading makes new cells, so lay them out, bring the cursor's row into view if it is off screen, and
		// then put the cursor back on it. Scrolling here, rather than through restoreCursorPosition(scroll:),
		// avoids its retry on a cell that isn't built yet.
		collectionView.layoutIfNeeded()
		if let cursor, let row = outline?.findRow(id: cursor.rowID), let index = row.shadowTableIndex {
			collectionView.scrollToItem(at: IndexPath(row: index, section: row.outline?.adjustedRowsSection.rawValue ?? Outline.Section.rows.rawValue), at: [], animated: false)
			collectionView.layoutIfNeeded()
			restoreCursorPosition(cursor)
		}
	}

	/// Swaps the layout to match the mode without reloading the rows. Search uses this because a reload
	/// inside its batch updates can crash. Visible rows are reconfigured so their indentation follows the mode.
	func syncLayoutToMode() {
		let isShowingTreeLayout = collectionView.collectionViewLayout is EditorTreeLayout
		guard isShowingTreeLayout != usesTreeLayout else { return }
		collectionView.setCollectionViewLayout(layoutForCurrentMode(), animated: false)
		for cell in collectionView.visibleCells {
			if let rowCell = cell as? EditorRowViewCell {
				rowCell.isTreeLayout = usesTreeLayout
				rowCell.setNeedsUpdateConfiguration()
			}
		}
	}

	func makeTreeLayout() -> EditorTreeLayout {
		let layout = EditorTreeLayout()
		layout.outlineProvider = { [weak self] in self?.outline }
		layout.measureCell = { [weak self] indexPath, width in self?.measureCellHeight(at: indexPath, width: width) }
		return layout
	}

	/// The height of a cell at a fixed width, or nil if the cell isn't on screen.
	func measureCellHeight(at indexPath: IndexPath, width: CGFloat) -> CGFloat? {
		guard let cell = collectionView.cellForItem(at: indexPath) else { return nil }
		let size = cell.contentView.systemLayoutSizeFitting(CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
															withHorizontalFittingPriority: .required,
															verticalFittingPriority: .fittingSizeLevel)
		return size.height
	}

	func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
		guard usesTreeLayout,
			  let layout = collectionView.collectionViewLayout as? EditorTreeLayout,
			  let width = layout.layoutAttributesForItem(at: indexPath)?.size.width,
			  let height = measureCellHeight(at: indexPath, width: width) else { return }

		layout.noteMeasuredHeight(height, for: indexPath)
	}

	func layoutForCurrentMode() -> UICollectionViewLayout {
		usesTreeLayout ? makeTreeLayout() : createLayout()
	}

}
