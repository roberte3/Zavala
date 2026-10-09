//
//  IndentEditorBehaviors.swift
//  ZavalaTests
//
//  Editor-level indent/outdent behaviors (L2). Model-level ones are in VinOutlineKitTests.
//

import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Indent / Outdent in the editor", .serialized)
struct IndentEditorBehaviors {

	@Test("ED-012 After Tab, the cursor stays at the same character position in the moved row")
	func ed012() async throws {
		let editor = try await EditorHarness.open("""
			- Alpha
			- Bravo
			""")

		try await editor.placeCursor(in: "Bravo", at: 3)
		#expect(editor.offersKey("\t"), "Tab should be available while editing a topic")

		try await editor.press("\t")

		expectOutline(editor.outline, """
			- Alpha
			  - Bravo
			""")
		#expect(editor.cursorDescription == "\"Bravo\" @ 3")

		await editor.close()
	}
}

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
