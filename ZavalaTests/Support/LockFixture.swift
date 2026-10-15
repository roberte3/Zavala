//
//  LockFixture.swift
//  ZavalaTests
//
//  Locking in the test host. The app asks LocalAuthentication and keeps keys in the iCloud keychain; neither
//  works here (see the seams in LockSessionManager and LockKeyManager), so a test says what the prompt answers
//  and the keys live in memory for the run.
//

import Foundation
import Testing
import os
@testable import VinOutlineKit
@testable import Zavala

/// Answers lock prompts the way a test asks it to, and counts them.
final class ScriptedAuthenticator: LockAuthenticating, @unchecked Sendable {

	enum Answer: Sendable {
		case allow
		case refuse
	}

	private struct State {
		var answer: Answer
		var promptCount = 0
	}

	private let state: OSAllocatedUnfairLock<State>

	init(_ answer: Answer) {
		state = OSAllocatedUnfairLock(initialState: State(answer: answer))
	}

	/// How many times the app has asked since this authenticator was installed.
	var promptCount: Int { state.withLock { $0.promptCount } }

	func authenticate(reason: String) async throws {
		let answer = state.withLock { state -> Answer in
			state.promptCount += 1
			return state.answer
		}
		if case .refuse = answer {
			throw LockError.authenticationFailed
		}
	}

}

@MainActor
enum LockFixture {

	/// Back to how the test host starts: nothing unlocked in this session, every prompt refused, no keys.
	/// Call it before and after each test, the way `SettingsFixture.freshInstall()` is used.
	static func reset() {
		LockSessionManager.shared.lockNow()
		LockSessionManager.authenticator = RefusingAuthenticator()
		LockKeyManager.keyStore = InMemoryLockKeyStore()
	}

	/// Makes the device owner say yes to the next prompts, and returns the authenticator so a test can count them.
	@discardableResult
	static func allowAuthentication() -> ScriptedAuthenticator {
		let authenticator = ScriptedAuthenticator(.allow)
		LockSessionManager.authenticator = authenticator
		return authenticator
	}

	/// Locks an outline the way Add Lock does, without going through the menu command: a key, the flag, and a save.
	/// Tests of Add Lock itself (LC-001) drive the command instead.
	static func lock(_ outline: Outline) async throws {
		let key = try LockKeyManager.createKey(for: outline.id)
		outline.load()
		outline.encryptionService = OutlineEncryptionService(key: key)
		outline.update(isLocked: true)
		await outline.forceSave()
		await outline.unload()
	}

}
