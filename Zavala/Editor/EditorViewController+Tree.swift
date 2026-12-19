//
//  EditorViewController+Tree.swift
//  Zavala
//
//  Switches the editor between the list layout and the tree layout. Both use the same data source,
//  cells and shadow table, so only the layout changes.
//

import UIKit
import VinOutlineKit
import VinUtility

#if targetEnvironment(macCatalyst)
/// The segments of the list and tree layout control: the list layout, then the tree layout.
#endif

extension EditorViewController {

	/// The tree layout is used when it's turned on, except while searching, which uses the list layout, and at compact
	/// width (iPhone, Slide Over), where the toggle is hidden. The saved choice stays on, so the tree layout returns when
	/// there is space for it again.
	var usesTreeLayout: Bool {
		isTreeLayout && !isSearching && !isCompactWidth
	}

	var isCompactWidth: Bool {
		traitCollection.horizontalSizeClass == .compact
	}

	/// Shows the layout the width allows when the width changes. This doesn't change the saved choice.
	func layoutWidthChanged() {
		guard usesTreeLayout != (collectionView.collectionViewLayout is EditorTreeLayout) else { return }
		rebuildLayout()
	}

	@objc func toggleTreeLayout(_ sender: Any?) {
		applyTreeLayout(!isTreeLayout)
	}

	/// Switches the outline between the list and tree layouts. The choice is saved for this outline on this device,
	/// and the cursor stays on its row.
	func applyTreeLayout(_ on: Bool) {
		guard on != isTreeLayout else { return }

		isTreeLayout = on
		if let outline {
			AppDefaults.shared.setTreeLayout(on, forOutline: outline.id)
		}
		rebuildLayout()
		// The layout button shows the layout it switches to, so the toolbar needs revalidating after the change.
		delegate?.validateToolbar(self)
	}

	/// Puts the layout for the current mode and width on the collection view, and keeps the cursor on its row.
	private func rebuildLayout() {
		let cursor = currentCoordinates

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
		// A cell measured before the layout changed still has the flags it was configured with, so set them from
		// the current state, and apply its configuration, before measuring.
		if let rowCell = cell as? EditorRowViewCell, let rowID = rowCell.row?.id {
			rowCell.isTreeLayout = usesTreeLayout
			rowCell.isNoteRevealed = revealedNoteRowIDs.contains(rowID)
			rowCell.setNeedsUpdateConfiguration()
		}
		cell.layoutIfNeeded()
		let size = cell.contentView.systemLayoutSizeFitting(CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
															withHorizontalFittingPriority: .required,
															verticalFittingPriority: .fittingSizeLevel)
		return size.height
	}

	/// Reconfigures one row's cell, for a change that only the row itself shows (such as revealing its note).
	func reloadRow(rowID: String) {
		guard let row = outline?.findRow(id: rowID), let index = row.shadowTableIndex else { return }
		collectionView.reloadItems(at: [IndexPath(row: index, section: adjustedRowsSection)])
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


	#if targetEnvironment(macCatalyst)
	/// The list and tree layout button for a Mac toolbar. One button (rather than a segmented control) so that it also
	/// works from the toolbar's overflow menu, which doesn't dispatch a segmented control's segments.
	/// TODO (project todo list): a segmented control in the overflow menu doesn't switch layouts on Mac Catalyst. The
	/// AppKit fix (`menuFormRepresentation`) is unavailable on Catalyst, so this single button is the workaround for now.
	/// The button shows the layout it switches to. Its action goes up the responder chain to the editor.
	static func makeViewLayoutToolbarItem(isTreeLayout: @escaping () -> Bool) -> NSToolbarItem {
		let item = ValidatingToolbarItem(itemIdentifier: .viewLayout)
		item.action = #selector(EditorViewController.toggleTreeLayout(_:))
		func showTarget(_ item: NSToolbarItem) {
			let treeIsOn = isTreeLayout()
			item.image = treeIsOn ? .listLayout : .treeLayoutIcon
			item.label = treeIsOn ? .listLayoutControlLabel : .treeLayoutControlLabel
			item.toolTip = item.label
		}
		showTarget(item)
		if let validating = item as? ValidatingToolbarItem {
			validating.checkForUnavailable = { [weak item] _ in
				if let item { showTarget(item) }
				return !UIResponder.valid(action: .toggleTreeLayout)
			}
		}
		return item
	}

	#endif

}
