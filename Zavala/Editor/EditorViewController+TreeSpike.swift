//
//  EditorViewController+TreeSpike.swift
//  Zavala
//
//  SPIKE: throwaway tree layout hooks. Not for merge. Everything here is marked for removal.
//

import UIKit
import VinOutlineKit

// SPIKE: true when this view sits in a collection view that is using the tree layout
extension UIView {
	var spikeIsInTreeLayout: Bool {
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

extension EditorViewController {

	// SPIKE: the tree layout is used when the toggle is on and we are not searching (see prototype-plan 6.5)
	func makeTreeLayout() -> EditorTreeLayout {
		let layout = EditorTreeLayout()
		layout.outlineProvider = { [weak self] in self?.outline }
		return layout
	}

	// SPIKE: swaps the layout without reloading the data, so the search's batch updates still line up.
	// Visible rows are told the new mode and reconfigured, so their indentation and notes update.
	func swapLayoutKeepingRows(_ layout: UICollectionViewLayout) {
		collectionView.setCollectionViewLayout(layout, animated: false)
		for cell in collectionView.visibleCells {
			if let rowCell = cell as? EditorRowViewCell {
				rowCell.isTreeLayout = usesTreeLayout
				rowCell.setNeedsUpdateConfiguration()
			}
		}
	}

	// SPIKE: ⌃⌥⌘T
	@objc func toggleTreeLayout() {
		isTreeLayout.toggle()
		print("[TreeSpike] tree layout \(isTreeLayout ? "on" : "off")")
		applyCurrentLayout()
	}

	// SPIKE: swaps the collection view's layout to match the current mode and reloads the cells so they reconfigure
	func applyCurrentLayout() {
		let layout: UICollectionViewLayout = usesTreeLayout ? makeTreeLayout() : createLayout()
		collectionView.setCollectionViewLayout(layout, animated: false)
		collectionView.reloadData()
		// The old offset would carry over from the other layout, so start the new one at the leading edge.
		collectionView.setContentOffset(CGPoint(x: -collectionView.adjustedContentInset.left, y: collectionView.contentOffset.y), animated: false)
	}

	// SPIKE: lets the tree layout learn each cell's real height once it is displayed (see the layout's notes)
	func measureForTreeLayout(_ cell: UICollectionViewCell, at indexPath: IndexPath) {
		// SPIKE: only rows are measured. Measuring the title cell asserts in UIKit (EditorTitleContentView returns
		// an unbounded width), so title, tags and backlinks keep their estimated heights.
		guard usesTreeLayout, indexPath.section == Outline.Section.rows.rawValue,
			  let layout = collectionView.collectionViewLayout as? EditorTreeLayout,
			  let attributes = layout.layoutAttributesForItem(at: indexPath) else { return }
		// Measure at the layout's fixed width. Calling the cell's preferredLayoutAttributesFitting with an
		// unbounded width asserts in UIKit for the title cell (EditorTitleContentView), so don't do that.
		let width = attributes.size.width
		let size = cell.contentView.systemLayoutSizeFitting(CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
															withHorizontalFittingPriority: .required,
															verticalFittingPriority: .fittingSizeLevel)
		layout.noteMeasuredHeight(size.height, for: indexPath)
	}
}
