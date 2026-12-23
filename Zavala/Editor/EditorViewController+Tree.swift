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
		updateColumnRulerLayout()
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
		updateColumnRulerLayout()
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
		layout.columnWidthOverrides = treeColumnWidths
		layout.didPrepare = { [weak self, weak layout] in self?.updateColumnRuler(layout: layout) }
		return layout
	}

	/// Shows the ruler and moves the collection view below it in the tree layout. In the list layout the ruler has no
	/// height and the collection view starts at the top of the view, as it did before the ruler existed.
	func updateColumnRulerLayout() {
		let isTree = usesTreeLayout
		columnRulerHeight?.constant = isTree ? EditorTreeRulerView.height : 0
		columnRuler.isHidden = !isTree
		listCollectionTopConstraint?.isActive = !isTree
		treeCollectionTopConstraint?.isActive = isTree
		updateColumnRuler()
	}

	/// Gives the ruler the current columns and scroll position. Does nothing in the list layout.
	func updateColumnRuler(layout: EditorTreeLayout? = nil) {
		guard usesTreeLayout, let layout = layout ?? collectionView.collectionViewLayout as? EditorTreeLayout else { return }
		columnRuler.columnExtent = { [weak layout] column in layout?.horizontalExtent(ofColumn: column) ?? (0, 0) }
		columnRuler.onColumnWidthChanged = { [weak self] column, width in self?.setTreeColumnWidth(width, forColumn: column) }
		columnRuler.onColumnDoubleTapped = { [weak self] column in self?.doubleTapTreeColumn(column) }
		columnRuler.update(columnCount: layout.columnCount, scrollOffsetX: collectionView.contentOffset.x)
		columnRuler.backgroundColor = collectionView.backgroundColor
	}

	/// A double-click on a divider. A column that isn't the default width snaps to it. A column already at the default
	/// snaps to the width that shows every character of the longest first word in it.
	func doubleTapTreeColumn(_ column: Int) {
		guard let layout = collectionView.collectionViewLayout as? EditorTreeLayout else { return }
		if layout.horizontalExtent(ofColumn: column).width == EditorTreeLayout.columnWidth {
			setTreeColumnWidth(fittedTreeColumnWidth(forColumn: column), forColumn: column)
		} else {
			setTreeColumnWidth(nil, forColumn: column)
		}
	}

	/// The width that shows the whole of the longest first word in a column. Each word is measured as its text view draws
	/// it. The title counts for column 0. The width starts from the word, then grows by any shortfall that the laid-out
	/// cells show, so the spacing around the text comes from the real layout, not an estimate.
	func fittedTreeColumnWidth(forColumn column: Int) -> CGFloat {
		guard let layout = collectionView.collectionViewLayout as? EditorTreeLayout else { return EditorTreeLayout.columnWidth }
		let rowColumnOffset = layout.rowColumnOffset
		let rowsSection = outline?.adjustedRowsSection.rawValue ?? Outline.Section.rows.rawValue

		// Each word to fit, with the cell that shows it and the width the word needs.
		var targets = [(indexPath: IndexPath, word: CGFloat)]()
		if column == 0, rowColumnOffset == 1, let title = outline?.title, let word = Self.firstWord(in: title) {
			targets.append((IndexPath(item: 0, section: Outline.Section.title.rawValue),
							Self.textWidth(of: word, font: OutlineFontCache.shared.titleFont)))
		}
		for (index, row) in (outline?.shadowTable ?? []).enumerated() where max(0, row.currentLevel) + rowColumnOffset == column {
			guard let topic = row.topic, let word = Self.firstWordAttributed(in: topic) else { continue }
			let font = OutlineFontCache.shared.topicFont(level: row.trueLevel)
			targets.append((IndexPath(item: index, section: rowsSection), Self.textWidth(of: word, defaultFont: font)))
		}
		guard let widest = targets.map(\.word).max() else { return EditorTreeLayout.columnWidth }

		var width = ceil(widest + Self.fitMargin) + Self.estimatedTextChrome
		for _ in 0..<Self.fitPasses {
			setLayoutColumnWidth(width, forColumn: column)
			var shortfall: CGFloat = 0
			for target in targets {
				guard let cell = collectionView.cellForItem(at: target.indexPath),
					  let shown = Self.displayedFit(in: cell) else { continue }
				shortfall = max(shortfall, ceil(shown.word + Self.fitMargin) - shown.available)
			}
			if shortfall <= 0 { break }
			width += shortfall
		}

		// The caller sets the final width. Until then, the layout goes back to the widths the user has set.
		layout.columnWidthOverrides = treeColumnWidths
		return min(ceil(width), Self.treeColumnMaxWidth)
	}

	/// Widens a row's column as its first word is typed, so the word stays whole. The column only grows: it never
	/// narrows while typing, and a column the user set is widened only when a word no longer fits.
	func editorRowTopicChanged(rowID: String) {
		guard usesTreeLayout, let layout = collectionView.collectionViewLayout as? EditorTreeLayout,
			  let row = outline?.findRow(id: rowID), let index = row.shadowTableIndex else { return }
		let rowsSection = outline?.adjustedRowsSection.rawValue ?? Outline.Section.rows.rawValue
		let column = max(0, row.currentLevel) + layout.rowColumnOffset

		guard let cell = collectionView.cellForItem(at: IndexPath(item: index, section: rowsSection)),
			  let shown = Self.displayedFit(in: cell) else { return }
		// The space around the text is the cell's width minus the text area, so the width the word needs is the word,
		// plus the margin, plus that space. Working from the word, not the old width, keeps a fast typist from over-growing.
		let chrome = cell.bounds.width - shown.available
		let needed = ceil(shown.word + Self.fitMargin) + chrome
		let current = layout.horizontalExtent(ofColumn: column).width
		guard needed > current else { return }
		setTreeColumnWidth(needed, forColumn: column)
	}

	/// Lays out the collection view with one column at a width, to measure the cells in it.
	private func setLayoutColumnWidth(_ width: CGFloat, forColumn column: Int) {
		guard let layout = collectionView.collectionViewLayout as? EditorTreeLayout else { return }
		var overrides = treeColumnWidths
		overrides[column] = width
		layout.columnWidthOverrides = overrides
		collectionView.layoutIfNeeded()
	}

	/// For a visible cell: the width of its first word as the text view draws it, and the width its text can use.
	/// Nil for a cell with no text. The stored text can measure differently from what is drawn, so the drawn text is used.
	private static func displayedFit(in cell: UICollectionViewCell) -> (word: CGFloat, available: CGFloat)? {
		let textView: UITextView
		if let content = cell.contentView as? EditorRowContentView {
			textView = content.topicTextView
		} else if let content = cell.contentView as? EditorTitleContentView {
			textView = content.textView
		} else {
			return nil
		}
		cell.layoutIfNeeded()
		textView.layoutIfNeeded()
		let available = textView.bounds.width - textView.textContainerInset.left - textView.textContainerInset.right
			- 2 * textView.textContainer.lineFragmentPadding

		let shown = textView.attributedText ?? NSAttributedString(string: textView.text ?? "")
		guard let word = firstWordAttributed(in: shown) else { return nil }
		return (textWidth(of: word, defaultFont: textView.font ?? UIFont.preferredFont(forTextStyle: .body)), available)
	}

	/// The space around a topic's text when no visible cell can say how much there is. Used only for a column with no
	/// cell on screen, where the fit can't be checked against a layout.
	private static let estimatedTextChrome: CGFloat = 40

	/// Extra room added to a fitted column, so that rounding in the text layout can't split the last character.
	static let fitMargin: CGFloat = 4

	/// How many times the fit lays out the cells to check for a shortfall before it settles.
	private static let fitPasses = 3

	private static func firstWord(in text: String) -> String? {
		text.split(whereSeparator: { $0.isWhitespace }).first.map(String.init)
	}

	/// The first word of a topic, keeping its attributes. Words without a font of their own take the default font later.
	static func firstWordAttributed(in topic: NSAttributedString) -> NSAttributedString? {
		let string = topic.string as NSString
		let whitespace = CharacterSet.whitespacesAndNewlines
		let first = string.rangeOfCharacter(from: whitespace.inverted)
		guard first.location != NSNotFound else { return nil }
		let rest = NSRange(location: first.location, length: string.length - first.location)
		let gap = string.rangeOfCharacter(from: whitespace, options: [], range: rest)
		let end = gap.location == NSNotFound ? string.length : gap.location
		return topic.attributedSubstring(from: NSRange(location: first.location, length: end - first.location))
	}

	/// The width a word takes when the text system lays it out with no padding, as a topic text view does. This is the
	/// layout the text view uses, rather than a plain string measurement, so it matches what is drawn.
	static func textWidth(of word: String, font: UIFont) -> CGFloat {
		textWidth(of: NSAttributedString(string: word, attributes: [.font: font]), defaultFont: font)
	}

	static func textWidth(of word: NSAttributedString, defaultFont: UIFont) -> CGFloat {
		let storage = NSMutableAttributedString(attributedString: word)
		if storage.length > 0, storage.attribute(.font, at: 0, effectiveRange: nil) == nil {
			storage.addAttribute(.font, value: defaultFont, range: NSRange(location: 0, length: storage.length))
		}
		let layoutStorage = NSTextStorage(attributedString: storage)
		let layoutManager = NSLayoutManager()
		let container = NSTextContainer(size: CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
		container.lineFragmentPadding = 0
		layoutManager.addTextContainer(container)
		layoutStorage.addLayoutManager(layoutManager)
		layoutManager.ensureLayout(for: container)
		return layoutManager.usedRect(for: container).width
	}

	/// The widest a column can be: room for 35 characters of text, plus the space around the text in a cell. The text is
	/// measured as digits in the topic font, which are close to the average character width.
	static var treeColumnMaxWidth: CGFloat {
		textWidth(of: String(repeating: "0", count: 35), font: OutlineFontCache.shared.topicFont(level: 0))
			+ estimatedTextChrome + fitMargin
	}

	/// Sets a column's width for every row, for this session. A nil width resets the column to the default. Widths
	/// below the minimum are raised to it.
	func setTreeColumnWidth(_ width: CGFloat?, forColumn column: Int) {
		if let width {
			treeColumnWidths[column] = min(max(EditorTreeLayout.minimumColumnWidth, width), Self.treeColumnMaxWidth)
		} else {
			treeColumnWidths[column] = nil
		}
		(collectionView.collectionViewLayout as? EditorTreeLayout)?.columnWidthOverrides = treeColumnWidths
		updateColumnRuler()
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
