//
//  EditorCollectionView.swift
//  Zavala
//
//  Created by Maurice Parker on 10/18/21.
//

import UIKit

class EditorCollectionView: UICollectionView {

	override func scrollRectToVisible(_ rect: CGRect, animated: Bool) {
		// This is disabled to prevent the UITextView from scrolling constantly when we don't want it to
		// https://stackoverflow.com/a/12640831/11330872
	}

	func scrollRectToVisibleBypass(_ rect: CGRect, animated: Bool) {
		super.scrollRectToVisible(rect, animated: animated)
	}

	/// Scrolls just enough, on whichever axis the layout uses, to bring an item's frame into view.
	/// The frame comes from the layout, so this doesn't depend on the layout being a vertical list.
	func scrollItemToVisible(at indexPath: IndexPath, animated: Bool) {
		guard let frame = layoutAttributesForItem(at: indexPath)?.frame else { return }
		scrollRectToVisibleBypass(frame, animated: animated)
	}

}
