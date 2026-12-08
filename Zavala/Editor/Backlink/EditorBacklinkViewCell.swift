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
	
	// SPIKE: see EditorTitleViewCell. Keeps the layout's size in tree mode.
	override func preferredLayoutAttributesFitting(_ layoutAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
		if spikeIsInTreeLayout {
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
