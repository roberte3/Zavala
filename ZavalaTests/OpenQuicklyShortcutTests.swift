//
//  OpenQuicklyShortcutTests.swift
//  ZavalaTests
//

import Testing
import UIKit
@testable import Zavala

@Suite("Open Quickly shortcut choices")
struct OpenQuicklyShortcutTests {

	@Test("The default choice is Shift-Command-O, the key command Zavala has always had")
	func defaultIsShiftCommandO() {
		#expect(OpenQuicklyShortcut(rawValue: "shift-command-o") == .shiftCommandO)
		#expect(OpenQuicklyShortcut.shiftCommandO.input == "o")
		#expect(OpenQuicklyShortcut.shiftCommandO.modifierFlags == [.shift, .command])
	}

	@Test("Each choice maps to the key and modifiers it is labelled with")
	func choicesMapToKeys() {
		let expected: [(OpenQuicklyShortcut, String, UIKeyModifierFlags)] = [
			(.shiftCommandO, "o", [.shift, .command]),
			(.shiftCommandJ, "j", [.shift, .command]),
			(.optionCommandO, "o", [.alternate, .command]),
			(.controlCommandO, "o", [.control, .command]),
		]
		for (choice, input, flags) in expected {
			#expect(choice.input == input, "\(choice) uses the key \(input)")
			#expect(choice.modifierFlags == flags, "\(choice) uses the modifiers \(flags)")
		}
	}

	@Test("Every choice has a distinct raw value, so a saved choice reads back the same")
	func rawValuesRoundTrip() {
		let rawValues = OpenQuicklyShortcut.allCases.map(\.rawValue)
		#expect(Set(rawValues).count == rawValues.count)
		for choice in OpenQuicklyShortcut.allCases {
			#expect(OpenQuicklyShortcut(rawValue: choice.rawValue) == choice)
		}
	}

	@Test("Every choice has a distinct label, so the picker can show them apart")
	func labelsAreDistinct() {
		let labels = OpenQuicklyShortcut.allCases.map(\.description)
		#expect(Set(labels).count == labels.count)
	}
}
