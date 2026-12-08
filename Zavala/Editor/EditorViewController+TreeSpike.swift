//
//  EditorViewController+TreeSpike.swift
//  Zavala
//
//  SPIKE: throwaway tree layout hooks. Not for merge. Everything here is marked for removal.
//

import UIKit
import VinOutlineKit

extension EditorViewController {

	// SPIKE: the tree layout is used when the toggle is on and we are not searching (see prototype-plan 6.5)
	func makeTreeLayout() -> EditorTreeLayout {
		let layout = EditorTreeLayout()
		layout.outlineProvider = { [weak self] in self?.outline }
		return layout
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
	}

	// SPIKE: lets the tree layout learn each cell's real height once it is displayed (see the layout's notes)
	func measureForTreeLayout(_ cell: UICollectionViewCell, at indexPath: IndexPath) {
		guard usesTreeLayout, let layout = collectionView.collectionViewLayout as? EditorTreeLayout,
			  let attributes = layout.layoutAttributesForItem(at: indexPath) else { return }
		let fitted = cell.preferredLayoutAttributesFitting(attributes)
		layout.noteMeasuredHeight(fitted.size.height, for: indexPath)
	}
}
