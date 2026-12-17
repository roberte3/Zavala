//
//  EditorBacklinkViewCell.swift
//  Zavala
//
//  Created by Maurice Parker on 3/16/21.
//

import UIKit

class EditorBacklinkViewCell: UICollectionViewListCell {

	var reference: NSAttributedString? {
		didSet {
			setNeedsUpdateConfiguration()
		}
	}
	
	// In the tree layout the layout gives this cell its size. UIKit's default fitting asserts for this content at an unbounded width.
	override func preferredLayoutAttributesFitting(_ layoutAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
		if isInEditorTreeLayout {
			return layoutAttributes.copy() as? UICollectionViewLayoutAttributes ?? layoutAttributes
		}
		return super.preferredLayoutAttributesFitting(layoutAttributes)
	}

	override func updateConfiguration(using state: UICellConfigurationState) {
		super.updateConfiguration(using: state)
		let content = EditorBacklinkContentConfiguration(reference: reference).updated(for: state)
		contentConfiguration = content
	}


}
