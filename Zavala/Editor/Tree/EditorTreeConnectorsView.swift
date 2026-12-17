//
//  EditorTreeConnectorsView.swift
//  Zavala
//
//  The connectors of the tree layout: a stub, a spine and a tick from each parent to its children. The
//  layout computes the segments, and this decoration view draws them behind the cells.
//

import UIKit

/// Layout attributes for the connector decoration. It carries the segments, since a decoration view has
/// no other way to know what to draw.
final class EditorTreeConnectorAttributes: UICollectionViewLayoutAttributes {

	var segments: [EditorTreeGeometry.Segment] = []

	override func copy(with zone: NSZone? = nil) -> Any {
		let copy = super.copy(with: zone) as? EditorTreeConnectorAttributes ?? EditorTreeConnectorAttributes()
		copy.segments = segments
		return copy
	}

	override func isEqual(_ object: Any?) -> Bool {
		guard let other = object as? EditorTreeConnectorAttributes else { return false }
		return super.isEqual(other) && other.segments == segments
	}

	// Equal attributes must hash equally, so the hash includes the segments too.
	override var hash: Int {
		var hasher = Hasher()
		hasher.combine(super.hash)
		for segment in segments {
			hasher.combine(segment.from.x)
			hasher.combine(segment.from.y)
			hasher.combine(segment.to.x)
			hasher.combine(segment.to.y)
		}
		return hasher.finalize()
	}

}

/// Draws the connector segments in the coordinate space of the whole grid.
final class EditorTreeConnectorsView: UICollectionReusableView {

	private var segments: [EditorTreeGeometry.Segment] = []

	override init(frame: CGRect) {
		super.init(frame: frame)
		backgroundColor = .clear
		isUserInteractionEnabled = false
	}

	required init?(coder: NSCoder) {
		super.init(coder: coder)
		backgroundColor = .clear
		isUserInteractionEnabled = false
	}

	override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
		super.apply(layoutAttributes)
		segments = (layoutAttributes as? EditorTreeConnectorAttributes)?.segments ?? []
		setNeedsDisplay()
	}

	override func draw(_ rect: CGRect) {
		guard let context = UIGraphicsGetCurrentContext() else { return }
		context.setStrokeColor(UIColor.separator.cgColor)
		context.setLineWidth(1)
		for segment in segments {
			context.move(to: segment.from)
			context.addLine(to: segment.to)
		}
		context.strokePath()
	}

	override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
		super.traitCollectionDidChange(previousTraitCollection)
		setNeedsDisplay()
	}

}
