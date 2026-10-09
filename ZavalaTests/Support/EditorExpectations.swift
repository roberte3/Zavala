//
//  EditorExpectations.swift
//  ZavalaTests
//

import Foundation
import Testing
@testable import VinOutlineKit
@testable import Zavala

/// Same comparison as VinOutlineKitTests' expectOutline, for editor tests.
@MainActor
func expectOutline(_ outline: Outline, _ expected: String, sourceLocation: SourceLocation = #_sourceLocation) {
	let actual = OutlineSnapshot.render(OutlineSnapshot.nodes(from: outline))
	do {
		if let report = OutlineSnapshot.diff(expected: try OutlineSnapshot.normalize(expected), actual: actual) {
			Issue.record(Comment(rawValue: report), sourceLocation: sourceLocation)
		}
	} catch {
		Issue.record(error, sourceLocation: sourceLocation)
	}
}

/// Checks the outline right after an edit, after the editor's Undo, and after its Redo.
@MainActor
func expectUndoRedo(_ editor: EditorHarness, before: String, after: String, sourceLocation: SourceLocation = #_sourceLocation) {
	expectOutline(editor.outline, after, sourceLocation: sourceLocation)
	guard let undoManager = editor.editor.undoManager else {
		Issue.record("The editor has no undo manager", sourceLocation: sourceLocation)
		return
	}
	undoManager.undo()
	expectOutline(editor.outline, before, sourceLocation: sourceLocation)
	undoManager.redo()
	expectOutline(editor.outline, after, sourceLocation: sourceLocation)
}
