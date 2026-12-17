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
		isTreeLayout.toggle()

		collectionView.setCollectionViewLayout(layoutForCurrentMode(), animated: false)
		collectionView.reloadData()

		// The offset from the other layout doesn't apply here, so start at the leading edge and keep the vertical position.
		collectionView.setContentOffset(CGPoint(x: -collectionView.adjustedContentInset.left, y: collectionView.contentOffset.y), animated: false)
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

	private func layoutForCurrentMode() -> UICollectionViewLayout {
		usesTreeLayout ? makeTreeLayout() : createLayout()
	}

}
