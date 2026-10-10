//
//  ZavalaUITests.swift
//  ZavalaUITests
//
//  End-to-end smoke flows (L3) with real keystrokes, Mac only. Task 19 replaces this file with SmokeFlows.swift.
//

import XCTest

final class ZavalaUITests: XCTestCase {

	@MainActor
	func testLaunchesIsolated() throws {
		let app = XCUIApplication()
		// The app under a UI test doesn't see the scheme's environment, so pass the isolation switch directly:
		// a temp accounts folder and settings store, no iCloud (Zavala/Utility/TestHost.swift).
		app.launchEnvironment["ZAVALA_TEST_HOST"] = "1"
		app.launch()
		XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
		app.terminate()
	}
}
