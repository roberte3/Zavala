//
//  EditorRowViewCell.swift
//  Zavala
//
//  Created by Maurice Parker on 11/16/20.
//

import UIKit
import VinOutlineKit

@MainActor
protocol EditorRowViewCellDelegate: AnyObject {
	/// The topic of a row changed as it was typed. The tree layout uses this to widen a column for a longer word.
	func editorRowTopicChanged(rowID: String)
	var editorRowUndoManager: UndoManager? { get }
	var editorRowInputAccessoryView: UIView? { get }
	func editorRowScrollIfNecessary()
	func editorRowScrollEditorToVisible(textView: UITextView, rect: CGRect)
	func editorRowTextFieldDidBecomeActive(_: EditorRowTextView)
	func editorRowTextFieldDidBecomeInactive()
	func editorRowToggleDisclosure(rowID: String, applyToAll: Bool)
	func editorRowToggleNoteReveal(rowID: String)
	func editorRowNoteDidBecomeInactive(rowID: String)
	func editorRowMoveCursorTo(rowID: String)
	func editorRowMoveCursorUp(rowID: String)
	func editorRowMoveCursorDown(rowID: String)
	func editorRowMoveRowLeft(rowID: String, rowStrings: RowStrings)
	func editorRowMoveRowRight(rowID: String)
	func editorRowTextChanged(rowID: String, rowStrings: RowStrings, isInNotes: Bool, selection: NSRange)
	func editorRowSizeChanged()
	func editorRowDeleteRow(rowID: String, rowStrings: RowStrings)
	func editorRowCreateRow(beforeRowID: String, rowStrings: RowStrings?, moveCursor: Bool)
	func editorRowCreateRow(afterRowID: String, rowStrings: RowStrings?)
	func editorRowExpandSampleText(rowID: String, command: SampleTextCommand)
	func editorRowSplitRow(rowID: String, topic: NSAttributedString, cursorPosition: Int)
	func editorRowJoinRowWithPreviousSibling(rowID: String, attrText: NSAttributedString)
	func editorRowShouldMoveLeftOnReturn(rowID: String, topic: NSAttributedString?) -> Bool
	func editorRowDeleteRowNote(rowID: String)
	func editorRowEditLink(_ link: String?, text: String?, range: NSRange)
	func editorRowZoomImage(_ image: UIImage, rect: CGRect)
}

class EditorRowViewCell: UICollectionViewListCell {

	var row: Row?
	var rowIndentSize: DefaultsSize?
	var rowSpacingSize: DefaultsSize?
	var isSearching: Bool = false
	/// In the tree layout the column places the row, so its text doesn't indent.
	var isTreeLayout: Bool = false
	/// In the tree layout a note is hidden unless the user has revealed it. Revealing is transient, per device.
	var isNoteRevealed: Bool = false
	weak var delegate: EditorRowViewCellDelegate?
	
	var topicTextView: EditorRowTopicTextView? {
		return (contentView as? EditorRowContentView)?.topicTextView
	}
	
	var noteTextView: EditorRowNoteTextView? {
		return (contentView as? EditorRowContentView)?.noteTextView
	}

	var noteIconButton: UIButton? {
		return (contentView as? EditorRowContentView)?.noteIconButton
	}
	
	override func updateConfiguration(using state: UICellConfigurationState) {
		super.updateConfiguration(using: state)
		
		layoutMargins = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 10)

		guard let row else { return }

		let displayedLevel = isTreeLayout ? 0 : row.currentLevel
		indentationLevel = displayedLevel

		switch rowIndentSize {
		case .small:
			indentationWidth = 10
		case .medium:
			indentationWidth = 13
		default:
			indentationWidth = 16
		}
		
		let isDisclosureVisible = row.rows.count != 0
		let isNotesFiltered = row.outline?.isNotesFilterOn ?? false
		let hasNote = !row.isNoteEmpty
		let isNotesVisible = !isNotesFiltered && hasNote && (!isTreeLayout || isNoteRevealed)
		let isNoteIconVisible = isTreeLayout && !isNotesFiltered && hasNote
		let isSelected = state.isSelected
		let hasChildren = row.rows.count > 0
		
		var searchResultCoordinates = [SearchResultCoordinates]()
		for src in row.searchResultCoordinates.allObjects {
			searchResultCoordinates.append(SearchResultCoordinates(isCurrentResult: src.isCurrentResult, row: src.row, isInNotes: src.isInNotes, range: src.range))
		}
		
		let numberingFont = OutlineFontCache.shared.numberingFont(level: row.trueLevel)
		let numberingColor = OutlineFontCache.shared.numberingColor(level: row.trueLevel)
		let topicFont = OutlineFontCache.shared.topicFont(level: row.trueLevel)
		let topicColor = OutlineFontCache.shared.topicColor(level: row.trueLevel)
		let noteFont = OutlineFontCache.shared.noteFont(level: row.trueLevel)
		let noteColor = OutlineFontCache.shared.noteColor(level: row.trueLevel)

		var content = EditorRowContentConfiguration(rowID: row.id,
													rowTopic: row.topic,
													rowNote: row.note,
													rowHasChildren: hasChildren,
													rowIsExpanded: row.isExpanded,
													rowOutlineNumbering: row.outlineNumbering,
													rowCurrentLevel: displayedLevel,
													rowIsComplete: row.isComplete ?? false,
													rowIsAnyParentComplete: row.isAnyParentComplete,
													rowSearchResultCoordinates: searchResultCoordinates,
													isSearching: isSearching,
													outlineNumberingStyle: row.outline?.numberingStyle,
													outlineCheckSpellingWhileTyping: row.outline?.checkSpellingWhileTyping ?? true,
													outlineCorrectSpellingAutomatically: row.outline?.correctSpellingAutomatically ?? true,
													indentationWidth: indentationWidth,
													isDisclosureVisible: isDisclosureVisible,
													isNotesVisible: isNotesVisible,
													isNoteIconVisible: isNoteIconVisible,
													isSelected: isSelected,
													rowIndentSize: rowIndentSize,
													rowSpacingSize: rowSpacingSize,
													numberingFont: numberingFont,
													numberingColor: numberingColor,
													topicFont: topicFont,
													topicColor: topicColor,
													noteFont: noteFont,
													noteColor: noteColor)

		content = content.updated(for: state)
		content.delegate = delegate
		contentConfiguration = content
	}
	
	/// Routes a tap that the collection view received on this cell's behalf. The row text views stay out of
	/// the touch path until they are being edited so that the collection view's drag interaction owns the
	/// long press, which means taps have to be forwarded to them explicitly.
	func handleTap(at point: CGPoint) {
		guard let rowContentView = contentView as? EditorRowContentView else { return }
		rowContentView.handleTap(at: convert(point, to: rowContentView))
	}

	func isDroppable(session: UIDropSession) -> Bool {
		let cursorLocation = session.location(in: self)
		return (bounds.minY < cursorLocation.y && bounds.maxY - 1 > cursorLocation.y)
	}

	func restoreCursor(_ cursorCoordinates: CursorCoordinates) {
		let textView: EditorRowTextView?
		if cursorCoordinates.isInNotes {
			textView = (contentView as? EditorRowContentView)?.noteTextView
		} else {
			textView = (contentView as? EditorRowContentView)?.topicTextView
		}
		
		if let textView,
		   let startPosition = textView.position(from: textView.beginningOfDocument, offset: cursorCoordinates.selection.location),
		   let endPosition = textView.position(from: startPosition, offset: cursorCoordinates.selection.length) {
			textView.selectedTextRange = textView.textRange(from: startPosition, to: endPosition)
			textView.becomeFirstResponder()
		} else if let textView {
			let endPosition = textView.endOfDocument
			textView.selectedTextRange = textView.textRange(from: endPosition, to: endPosition)
			textView.becomeFirstResponder()
		}
	}
	
	func moveToTopicStart() {
		guard let textView = (contentView as? EditorRowContentView)?.topicTextView else { return }
		let startPosition = textView.beginningOfDocument
		// If you don't set the cursor location this way, sometimes if just doesn't appear.  Weird, I know.
		textView.selectedTextRange = textView.textRange(from: startPosition, to: textView.endOfDocument)
		textView.selectedTextRange = textView.textRange(from: startPosition, to: startPosition)
		textView.becomeFirstResponder()
	}
	
	func moveToTopicEnd() {
		guard let textView = (contentView as? EditorRowContentView)?.topicTextView else { return }
		let endPosition = textView.endOfDocument
		textView.selectedTextRange = textView.textRange(from: endPosition, to: endPosition)
		textView.becomeFirstResponder()
	}
	
	func moveToNoteEnd() {
		guard let textView = (contentView as? EditorRowContentView)?.noteTextView else { return }
		let endPosition = textView.endOfDocument
		textView.selectedTextRange = textView.textRange(from: endPosition, to: endPosition)
		textView.becomeFirstResponder()
	}
	
}
