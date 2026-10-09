//
//  EditorHarness.swift
//  ZavalaTests
//
//  Opens a DSL-built outline in a real EditorViewController, in its own window in the
//  test host's scene, and drives it the way the keyboard does: through key commands
//  dispatched along the responder chain.
//

import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
final class EditorHarness {

	let outline: Outline
	let editor: EditorViewController
	private let window: UIWindow
	private let account: Account
	private let document: Document

	private init(outline: Outline, editor: EditorViewController, window: UIWindow, account: Account, document: Document) {
		self.outline = outline
		self.editor = editor
		self.window = window
		self.account = account
		self.document = document
	}

	/// Builds the outline in the test host's (temporary) local account and opens it in an editor.
	static func open(_ dsl: String, sourceLocation: SourceLocation = #_sourceLocation) async throws -> EditorHarness {
		#expect(TestHost.isActive, "Editor tests must run in the isolated test host", sourceLocation: sourceLocation)

		let nodes = try OutlineSnapshot.parse(dsl)
		let account = try #require(appDelegate.accountManager.localAccount, sourceLocation: sourceLocation)
		let document = try await account.importOPML(Data(OutlineSnapshot.opml(nodes).utf8), tags: nil)
		let outline = try #require(document.outline, sourceLocation: sourceLocation)

		let scene = try #require(UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
								 "No window scene in the test host", sourceLocation: sourceLocation)
		let window = UIWindow(windowScene: scene)
		window.frame = CGRect(x: 0, y: 0, width: 900, height: 700)
		let editor = EditorViewController()
		window.rootViewController = UINavigationController(rootViewController: editor)
		window.makeKeyAndVisible()

		editor.open(outline)
		applyCollapse(outline.rows, nodes)
		editor.edit()

		let harness = EditorHarness(outline: outline, editor: editor, window: window, account: account, document: document)
		try await harness.waitUntil("the editor is on screen with a cell for every visible row", sourceLocation: sourceLocation) {
			let section = Outline.Section.rows.rawValue
			let count = outline.shadowTable?.count ?? 0
			return editor.viewIfLoaded?.window != nil
				&& editor.collectionView.numberOfItems(inSection: section) == count
				&& (0..<count).allSatisfy { editor.collectionView.cellForItem(at: IndexPath(row: $0, section: section)) != nil }
		}
		return harness
	}

	private static func applyCollapse(_ rows: [Row], _ nodes: [OutlineSnapshot.Node]) {
		// OPML import ignores collapse state (see BEHAVIORS.md quirks); apply it like the model tests do.
		for (row, node) in zip(rows, nodes) {
			if node.isCollapsed { row.isExpanded = false }
			applyCollapse(row.rows, node.children)
		}
	}

	/// Closes the window and deletes the outline so tests don't see each other's documents.
	func close() async {
		editor.open(nil, saveCurrentOutline: false)
		window.isHidden = true
		window.rootViewController = nil
		account.deleteDocument(document)
	}

	// MARK: Cursor

	/// Puts the text cursor in a row's topic at a character offset.
	func placeCursor(in title: String, at offset: Int, sourceLocation: SourceLocation = #_sourceLocation) async throws {
		let row = try outline.row(titled: title, sourceLocation: sourceLocation)
		editor.restoreCursorPosition(CursorCoordinates(rowID: row.id, isInNotes: false, selection: NSRange(location: offset, length: 0)))
		try await waitUntil("the cursor is in \"\(title)\" at \(offset)", sourceLocation: sourceLocation) {
			self.cursor?.rowID == row.id && self.cursor?.selection.location == offset
		}
	}

	var cursor: CursorCoordinates? {
		editor.currentCoordinates
	}

	/// Where the cursor is, as (row title, offset, in notes), for readable assertions.
	var cursorDescription: String {
		guard let cursor, let row = outline.findRow(id: cursor.rowID) else { return "no cursor" }
		return "\"\(row.topic?.string ?? "")\" @ \(cursor.selection.location)\(cursor.isInNotes ? " (note)" : "")"
	}

	// MARK: Keyboard

	/// Dispatches the key command the editor offers for this key, the way a key press reaches it.
	/// Records a failure if the editor doesn't offer the key right now.
	func press(_ input: String, _ modifiers: UIKeyModifierFlags = [], sourceLocation: SourceLocation = #_sourceLocation) async throws {
		let command = try #require(
			editor.keyCommands?.first(where: { $0.input == input && $0.modifierFlags == modifiers }),
			"The editor offers no key command for \(Self.describe(input, modifiers)) right now",
			sourceLocation: sourceLocation)
		let action = try #require(command.action, sourceLocation: sourceLocation)
		let handled = UIApplication.shared.sendAction(action, to: nil, from: command, for: nil)
		#expect(handled, "No responder handled \(Self.describe(input, modifiers))", sourceLocation: sourceLocation)
		await settle()
	}

	func offersKey(_ input: String, _ modifiers: UIKeyModifierFlags = []) -> Bool {
		editor.keyCommands?.contains(where: { $0.input == input && $0.modifierFlags == modifiers }) ?? false
	}

	private static func describe(_ input: String, _ modifiers: UIKeyModifierFlags) -> String {
		var parts = [String]()
		if modifiers.contains(.command) { parts.append("Cmd") }
		if modifiers.contains(.control) { parts.append("Ctrl") }
		if modifiers.contains(.alternate) { parts.append("Option") }
		if modifiers.contains(.shift) { parts.append("Shift") }
		switch input {
		case "\t": parts.append("Tab")
		case "\r": parts.append("Return")
		case UIKeyCommand.inputEscape: parts.append("Esc")
		default: parts.append(input)
		}
		return parts.joined(separator: "-")
	}

	// MARK: Waiting

	/// Lets pending UI work (collection view updates, responder changes) run.
	func settle() async {
		for _ in 0..<3 {
			window.layoutIfNeeded()
			await Task.yield()
			try? await Task.sleep(for: .milliseconds(10))
		}
	}

	/// Waits on state, never on time alone. Fails after `timeout`.
	func waitUntil(_ what: String, timeout: Duration = .seconds(5), sourceLocation: SourceLocation = #_sourceLocation, _ condition: () -> Bool) async throws {
		let deadline = ContinuousClock.now + timeout
		while !condition() {
			if ContinuousClock.now > deadline {
				Issue.record("Timed out waiting until \(what)", sourceLocation: sourceLocation)
				throw CancellationError()
			}
			await settle()
		}
	}
}
