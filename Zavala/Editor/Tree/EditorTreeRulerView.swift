//
//  EditorTreeRulerView.swift
//  Zavala
//
//  The ruler above the tree layout's columns. It has one divider per column, on each column's right edge.
//  Dragging a divider resizes that column for every row, and double-clicking it resets the column to the default.
//  The ruler stays at the top while the outline scrolls vertically, and its dividers move with the columns.
//

import UIKit

final class EditorTreeRulerView: UIView {

	/// The height of the ruler when it is shown.
	static let height: CGFloat = 28

	/// The width of each divider's touch target. It is wider than the line, to meet the 44 pt target on iPad.
	private static let hitWidth: CGFloat = 44

	/// Called with a column and its new width while a divider is dragged.
	var onColumnWidthChanged: ((Int, CGFloat) -> Void)?

	/// Called with a column when its divider is double-clicked or double-tapped.
	var onColumnDoubleTapped: ((Int) -> Void)?

	/// The left edge and width of a column, in the content's coordinates.
	var columnExtent: ((Int) -> (minX: CGFloat, width: CGFloat))?

	private var dividers = [ColumnDividerView]()
	private var columnCount = 0
	private var scrollOffsetX: CGFloat = 0
	/// The width of the column being dragged, at the start of the drag.
	private var dragStartWidth: CGFloat?

	/// Sets how many dividers there are, and how far the columns are scrolled sideways.
	/// Always asks for a layout: a column's width can change without the count or scroll offset changing, and the dividers must follow.
	func update(columnCount: Int, scrollOffsetX: CGFloat) {
		self.columnCount = columnCount
		self.scrollOffsetX = scrollOffsetX
		setNeedsLayout()
	}

	/// The horizontal centre of a column's divider in the ruler's coordinates, or nil if it has no divider yet.
	func dividerCenterX(forColumn column: Int) -> CGFloat? {
		column < dividers.count ? dividers[column].center.x : nil
	}

	/// The number of dividers on the ruler, one per column.
	var dividerCount: Int {
		dividers.prefix(columnCount).count
	}

	override func layoutSubviews() {
		super.layoutSubviews()
		guard let columnExtent else { return }

		while dividers.count < columnCount {
			dividers.append(makeDivider(column: dividers.count))
		}
		for (column, divider) in dividers.enumerated() {
			divider.isHidden = column >= columnCount
			guard column < columnCount else { continue }
			let extent = columnExtent(column)
			divider.frame = CGRect(x: extent.minX + extent.width - scrollOffsetX - Self.hitWidth / 2, y: 0,
								   width: Self.hitWidth, height: bounds.height)
			divider.column = column
		}
	}

	private func makeDivider(column: Int) -> ColumnDividerView {
		let divider = ColumnDividerView(column: column)
		addSubview(divider)

		let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
		divider.addGestureRecognizer(pan)

		let reset = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
		reset.numberOfTapsRequired = 2
		divider.addGestureRecognizer(reset)
		return divider
	}

	@objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
		guard let divider = recognizer.view as? ColumnDividerView, let columnExtent else { return }
		switch recognizer.state {
		case .began:
			dragStartWidth = columnExtent(divider.column).width
			divider.isDragging = true
		case .changed:
			guard let dragStartWidth else { return }
			divider.showResizeCursor()
			onColumnWidthChanged?(divider.column, dragStartWidth + recognizer.translation(in: self).x)
		default:
			dragStartWidth = nil
			divider.isDragging = false
		}
	}

	@objc private func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
		guard let divider = recognizer.view as? ColumnDividerView else { return }
		onColumnDoubleTapped?(divider.column)
	}

}

/// One divider on the ruler. Its touch target is wider than its line, and it shows a resize cursor on the Mac when hovered.
private final class ColumnDividerView: UIView, UIPointerInteractionDelegate {

	/// The column this divider stands for, which the ruler sets when it lays the dividers out.
	var column: Int

	private let line: UIView = {
		let line = UIView()
		line.backgroundColor = .separator
		line.isUserInteractionEnabled = false
		return line
	}()

	init(column: Int) {
		self.column = column
		super.init(frame: .zero)
		backgroundColor = .clear
		addSubview(line)
		#if targetEnvironment(macCatalyst)
		addGestureRecognizer(UIHoverGestureRecognizer(target: self, action: #selector(handleHover(_:))))
		#else
		addInteraction(UIPointerInteraction(delegate: self))
		#endif
	}

	/// Whether the divider is being dragged. The resize cursor stays for the whole drag, even if the pointer strays.
	var isDragging = false {
		didSet {
			#if targetEnvironment(macCatalyst)
			if !isDragging && !isHovered {
				appDelegate.appKitPlugin?.showArrowCursor()
			}
			#endif
		}
	}

	private var isHovered = false

	func showResizeCursor() {
		#if targetEnvironment(macCatalyst)
		appDelegate.appKitPlugin?.showColumnResizeCursor()
		#endif
	}

	#if targetEnvironment(macCatalyst)
	@objc private func handleHover(_ recognizer: UIHoverGestureRecognizer) {
		switch recognizer.state {
		case .began, .changed:
			// Set on every move, because the system can put the arrow back as the pointer moves.
			isHovered = true
			showResizeCursor()
		default:
			isHovered = false
			if !isDragging {
				appDelegate.appKitPlugin?.showArrowCursor()
			}
		}
	}
	#endif

	required init?(coder: NSCoder) {
		fatalError("init(coder:) is not used")
	}

	override func layoutSubviews() {
		super.layoutSubviews()
		line.frame = CGRect(x: bounds.midX - 0.5, y: 0, width: 1, height: bounds.height)
	}

	func pointerInteraction(_ interaction: UIPointerInteraction, styleFor region: UIPointerRegion) -> UIPointerStyle? {
		// Only used on iPad, where UIKit has no left-right resize pointer, so hovering highlights the line.
		UIPointerStyle(effect: .highlight(UITargetedPreview(view: line)))
	}

	func pointerInteraction(_ interaction: UIPointerInteraction, regionFor request: UIPointerRegionRequest, defaultRegion: UIPointerRegion) -> UIPointerRegion? {
		UIPointerRegion(rect: bounds)
	}

}
