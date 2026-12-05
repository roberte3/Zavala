//
//  VOKTestCase+Sync.swift
//  VinOutlineKitTests
//
//  Helpers for the SY behaviors. Sync is tested from the records themselves: an iCloud account that has no
//  `CloudKitManager` (so no `CKContainer`, which needs an entitlement a test host doesn't have), and CKRecords
//  built by hand and handed to the same delegate the app's zone hands its fetched changes to. Nothing here
//  talks to iCloud, and nothing depends on the record shape beyond the field names the app itself defines.
//

import CloudKit
import Foundation
import Testing
import UIKit
import VinCloudKit
@testable import VinOutlineKit

extension VOKTestCase {

	/// An outline in an iCloud account (no manager, so nothing is ever sent), loaded and ready to read.
	@MainActor
	func makeCloudKitOutline(_ dsl: String, sourceLocation: SourceLocation = #_sourceLocation) async throws -> (outline: Outline, account: Account, accountManager: AccountManager) {
		let nodes = try OutlineSnapshot.parse(dsl)
		let accountManager = buildAccountManager()
		try FileManager.default.createDirectory(at: accountManager.cloudKitAccountFolder, withIntermediateDirectories: true)
		let account = Account(accountManager: accountManager, accountType: .cloudKit)
		accountManager.accountsDictionary[AccountType.cloudKit.rawValue] = account

		let document = try await account.importOPML(Data(OutlineSnapshot.opml(nodes).utf8), tags: nil)
		let outline = try #require(document.outline, sourceLocation: sourceLocation)
		#expect(document.isCloudKit, "the document should belong to the iCloud account", sourceLocation: sourceLocation)
		// The account's manager normally supplies the zone.
		outline.zoneID = CloudKitOutlineZone.defaultZoneID
		outline.load()
		OutlineSnapshot.clearEmptyTopics(outline.rows)
		// As if the outline had already been sent: nothing is waiting to be merged.
		outline.visitAllRows { $0.clearSyncData() }
		outline.clearSyncData()
		outline.prepareForViewing()
		if undoManager == nil {
			undoManager = UndoManager()
		}
		return (outline, account, accountManager)
	}

	/// Hands records to the delegate as the zone does after a fetch, then reopens the outline from disk, which is
	/// where the delegate leaves it (it applies the changes, saves, and unloads).
	@MainActor
	func receive(_ records: [CKRecord], deleted: [CKRecord.ID] = [], deletedType: String = "Row", in outline: Outline,
				 sourceLocation: SourceLocation = #_sourceLocation) async throws {
		let account = try #require(outline.account, sourceLocation: sourceLocation)
		try await deliver(records, deleted: deleted, deletedType: deletedType, to: account)
		try await reopen(outline, sourceLocation: sourceLocation)
	}

	/// Hands records to an account's zone delegate, as a fetch does.
	@MainActor
	func deliver(_ records: [CKRecord], deleted: [CKRecord.ID] = [], deletedType: String = "Row", to account: Account) async throws {
		let delegate = CloudKitOutlineZoneDelegate(account: account, zoneID: CloudKitOutlineZone.defaultZoneID)
		try await delegate.cloudKitDidModify(changed: records, deleted: deleted.map { (recordType: deletedType, recordID: $0) })
	}

	/// What the server would hold for a row right now: its record, changed by `edit`.
	@MainActor
	func serverRecord(for row: Row, sourceLocation: SourceLocation = #_sourceLocation, _ edit: (CKRecord) -> Void = { _ in }) throws -> CKRecord {
		let record = try #require(row.buildRecord(), "the row has no record", sourceLocation: sourceLocation)
		edit(record)
		return record
	}

	/// The stored form of a row's text, as it travels in a record.
	@MainActor
	func topicData(_ text: String, in outline: Outline) -> Data? {
		let scratch = Row(outline: outline, id: UUID().uuidString)
		scratch.topic = NSAttributedString(string: text, attributes: [.font: UIFont.preferredFont(forTextStyle: .body)])
		return scratch.topicData
	}

	/// A record for a row that exists only on the server, under `parent` (nil for the top level).
	@MainActor
	func newRowRecord(text: String, order: String, parent: Row?, id: String = UUID().uuidString, in outline: Outline) -> CKRecord {
		let rowID = EntityID.row(outline.id.accountID, outline.id.documentUUID, id)
		let record = CKRecord(recordType: Row.CloudKitRecord.recordType,
							  recordID: CKRecord.ID(recordName: rowID.description, zoneID: CloudKitOutlineZone.defaultZoneID))
		let parentRecordID = CKRecord.ID(recordName: parent?.entityID.description ?? outline.id.description, zoneID: CloudKitOutlineZone.defaultZoneID)
		record.parent = CKRecord.Reference(recordID: parentRecordID, action: .none)
		record[Row.CloudKitRecord.Fields.outline] = CKRecord.Reference(recordID: parentRecordID, action: .deleteSelf)
		record[Row.CloudKitRecord.Fields.subtype] = "text"
		record[Row.CloudKitRecord.Fields.order] = order
		record[Row.CloudKitRecord.Fields.parentRowID] = parent?.id
		record[Row.CloudKitRecord.Fields.isComplete] = "0"
		record[Row.CloudKitRecord.Fields.topicData] = topicData(text, in: outline)
		return record
	}

}

extension VOKTestCase {

	/// What a failed save of `record` tells the device: the copy the server holds instead.
	func conflict(serverRecord record: CKRecord) -> CKError {
		CKError(.serverRecordChanged, userInfo: [CKRecordChangedErrorServerRecordKey: record])
	}

}

extension Outline {

	@MainActor
	func visitAllRows(_ body: @escaping (Row) -> Void) {
		func visit(_ row: Row) {
			body(row)
			row.rows.forEach { $0.visit(visitor: visit) }
		}
		rows.forEach { $0.visit(visitor: visit) }
	}

}
