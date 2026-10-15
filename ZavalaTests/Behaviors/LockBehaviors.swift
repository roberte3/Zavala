//
//  LockBehaviors.swift
//  ZavalaTests
//
//  LC-004, 007, 008, 010: the parts of locking that don't need the device owner to answer a prompt.
//  Outlines are locked through `LockFixture`, which stands in for the keychain; a lock session is opened the
//  way the Unlock button does, through `LockSessionManager.unlockOutline`, with the prompt answered by a
//  scripted authenticator.
//  Sentences live in planning/behaviors/BEHAVIORS.md.
//

import AppIntents
import Foundation
import Testing
import UIKit
@testable import VinOutlineKit
@testable import Zavala

@MainActor
@Suite("Lock", .serialized)
struct LockBehaviors {

	/// Two new outlines in the test host's local account, locked, with their lock sessions open.
	private func lockedOutlines(_ titles: [String], sourceLocation: SourceLocation = #_sourceLocation) async throws -> [Outline] {
		let account = try #require(appDelegate.accountManager.localAccount, sourceLocation: sourceLocation)
		var outlines = [Outline]()
		for title in titles {
			let document = account.createOutline(title: title)
			let outline = try #require(document.outline, sourceLocation: sourceLocation)
			try await LockFixture.lock(outline)
			outlines.append(outline)
		}
		return outlines
	}

	private func delete(_ outlines: [Outline]) {
		guard let account = appDelegate.accountManager.localAccount else { return }
		for outline in outlines {
			if let document = account.findDocument(outline.id) {
				account.deleteDocument(document)
			}
		}
	}

	@Test("LC-004 Lock Now re-locks the selected outlines whose lock session is open, and leaves the others open; it's unavailable when no selected outline has one")
	func lc004() async throws {
		LockFixture.reset()
		defer { LockFixture.reset() }

		let harness = try await MainWindowHarness.open(["LC4 A", "LC4 B"])
		let a = try #require(harness.document("LC4 A").outline)
		let b = try #require(harness.document("LC4 B").outline)
		try await LockFixture.lock(a)
		try await LockFixture.lock(b)

		LockFixture.allowAuthentication()
		try await LockSessionManager.shared.unlockOutline(a)
		try await LockSessionManager.shared.unlockOutline(b)
		#expect(LockSessionManager.shared.isUnlocked(a.id))
		#expect(LockSessionManager.shared.isUnlocked(b.id))

		// Selecting an outline in the documents list is what the menu command acts on.
		try await harness.open("LC4 A")
		#expect(harness.split.canPerformAction(.lockNow, withSender: nil), "Lock Now should be offered for the open session")

		harness.split.lockNow(nil)
		await harness.settle()
		#expect(!LockSessionManager.shared.isUnlocked(a.id), "the selected outline should be locked again")
		#expect(LockSessionManager.shared.isUnlocked(b.id), "an outline that wasn't selected should keep its session")
		#expect(!harness.split.canPerformAction(.lockNow, withSender: nil), "nothing selected has an open session any more")

		await harness.close()
	}

	@Test("LC-007 Shortcuts refuse a locked outline and leave it out of the outlines they offer")
	func lc007() async throws {
		LockFixture.reset()
		defer { LockFixture.reset() }

		let outlines = try await lockedOutlines(["LC7 Locked"])
		let locked = outlines[0]
		let account = try #require(appDelegate.accountManager.localAccount)
		let openOutline = try #require(account.createOutline(title: "LC7 Open").outline)
		defer { delete(outlines + [openOutline]) }

		// An action that changes an outline refuses the locked one and works on the other.
		func addRow(to outline: Outline) async throws {
			let intent = AddRowsAppIntent()
			intent.entityID = outline.id
			intent.destination = .insideAtEnd
			intent.topics = ["Added by Shortcuts"]
			_ = try await intent.perform()
		}

		do {
			try await addRow(to: locked)
			Issue.record("Add Rows should refuse a locked outline")
		} catch ZavalaAppIntentError.outlineIsLocked {
			// what we want
		}
		try await addRow(to: openOutline)
		openOutline.load()
		#expect(openOutline.rows.compactMap { $0.topic?.string } == ["Added by Shortcuts"], "control: the same action works on an unlocked outline")
		await openOutline.unload()

		// Finding outlines leaves the locked one out, by name and by id.
		let suggested = try await FindOutlinesEntityQuery().suggestedEntities().map { $0.id }
		#expect(!suggested.contains(locked.id), "a locked outline shouldn't be suggested")
		#expect(suggested.contains(openOutline.id), "control: an unlocked outline is suggested")

		let fetched = await FindOutlinesEntityQuery().entities(for: [locked.id, openOutline.id]).map { $0.id }
		#expect(fetched == [openOutline.id], "asking for a locked outline by id should return nothing for it")
	}

	@Test("LC-008 Remove Lock is offered only for a locked outline; a separate editor window also requires its lock session to be open")
	func lc008() async throws {
		LockFixture.reset()
		defer { LockFixture.reset() }

		let harness = try await MainWindowHarness.open(["LC8 A"])
		let outline = try #require(harness.document("LC8 A").outline)
		try await harness.open("LC8 A")
		#expect(!harness.split.canPerformAction(.removeLock, withSender: nil), "an unlocked outline has no lock to remove")

		try await LockFixture.lock(outline)
		await harness.settle()
		#expect(harness.split.canPerformAction(.removeLock, withSender: nil), "a locked outline's lock can be removed")
		await harness.close()

		// A separate editor window asks for the lock session as well, which the main window doesn't.
		let scene = try #require(UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first)
		let window = UIWindow(windowScene: scene)
		window.frame = CGRect(x: 0, y: 0, width: 900, height: 700)
		let container = EditorContainerViewController()
		window.rootViewController = container
		window.makeKeyAndVisible()
		container.loadViewIfNeeded()
		container.editorViewController?.open(outline)
		#expect(!container.canPerformAction(.removeLock, withSender: nil), "the editor window should wait for the lock session")

		LockFixture.allowAuthentication()
		try await LockSessionManager.shared.unlockOutline(outline)
		#expect(container.canPerformAction(.removeLock, withSender: nil), "with the session open the editor window offers it")

		container.editorViewController?.open(nil, saveCurrentOutline: false)
		UIResponder.currentFirstResponder?.resignFirstResponder()
		window.isHidden = true
		window.rootViewController = nil
	}

	@Test("LC-010 Every open lock session closes when the device locks")
	func lc010() async throws {
		LockFixture.reset()
		defer { LockFixture.reset() }

		let outlines = try await lockedOutlines(["LC10 A", "LC10 B"])
		defer { delete(outlines) }

		LockFixture.allowAuthentication()
		for outline in outlines {
			try await LockSessionManager.shared.unlockOutline(outline)
		}
		#expect(outlines.allSatisfy { LockSessionManager.shared.isUnlocked($0.id) })

		NotificationCenter.default.post(name: UIApplication.protectedDataWillBecomeUnavailableNotification, object: nil)
		await Task.yield()

		#expect(outlines.allSatisfy { !LockSessionManager.shared.isUnlocked($0.id) }, "the device locking should close every session")
	}

}
