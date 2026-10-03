# Automerge Migration: Testing Requirements

This document outlines all the testing that will be required if the project migrates from PropertyList-based persistence to Automerge (CRDT-based) persistence.

## Current Architecture (PropertyList-based)

**Serialization Format:**
- Binary PropertyList encoding via `PropertyListEncoder`/`PropertyListDecoder`
- Data structure: `OutlineRows` containing keyed rows (RowCoder objects)
- File format version: 4 (with migration support for versions 1-3)
- Optional encryption via `encryptionService`

**File Persistence:**
- `RowsFile` class handles rows serialization
- `ImagesFile` class handles images serialization
- Both inherit from `ManagedResourceFile` which implements:
  - 5-second debounced saves
  - NSFileCoordinator for file coordination
  - NSFilePresenter for external change detection
  - Change tracking via `isDirty` flag

**Change Tracking:**
- Methods call `rowsFile?.markAsDirty()` to trigger save
- Separate `requestCloudKitUpdate()` calls queue CloudKit syncs
- Batch requests with `beginCloudKitBatchRequest()` / `endCloudKitBatchRequest()`

**Data Model:**
- Rows stored in `rowIndex: [String: Row]` dictionary
- Hierarchy represented by `parentID` and `order` (fractional indexing)
- Metadata stored in `RowCoder` with ancestor fields (CloudKit conflict tracking)

---

## Automerge Architecture (Proposed)

Automerge will change:
- Serialization: Automerge binary format instead of PropertyList
- Change tracking: Automatic, not explicit `markAsDirty()`
- Merging: CRDT automatic merges instead of manual conflict resolution
- Syncing: Document changes instead of entity-level changes
- History: Built-in version tracking

---

## 1. Serialization & Deserialization Tests

### 1.1 Automerge Document Creation
```
MUST TEST:
- Creating empty Automerge document from Outline
- Populating with row data (rowIndex, hierarchy, metadata)
- Encoding to binary format
- Verifying binary format size (vs PropertyList baseline)
- Memory footprint during encoding
```

**Current Code to Replace:**
- `Outline+Persistence.swift`: `buildRowFileData()` (lines 57-90)
- `Outline+Persistence.swift`: `buildImageFileData()` (lines 123-157)
- `RowCoder.swift`: `encode(to:)` method (lines 137-154)

**Tests Needed:**
```swift
func testAutomergeEmptyOutlineEncoding()
func testAutomergeRowsEncoding()
func testAutomergeMetadataEncoding()
func testAutomergeImagesEncoding()
func testAutomergeEncodingPerformance()
func testAutomergeEncodingMemory()
func testBinarySizeComparison_PropertyListVsAutomerge()
```

### 1.2 Automerge Document Deserialization
```
MUST TEST:
- Loading binary Automerge data
- Reconstructing Outline from Automerge document
- Rebuilding rowIndex from Automerge structure
- Rebuilding hierarchy (parentID, order)
- Handling missing data gracefully
- Performance with large documents
```

**Current Code to Replace:**
- `Outline+Persistence.swift`: `loadRowFileData()` (lines 10-55)
- `Outline+Persistence.swift`: `loadImageFileData()` (lines 92-121)
- `RowCoder.swift`: `init(from:)` method (lines 53-103)

**Tests Needed:**
```swift
func testAutomergeEmptyOutlineDecoding()
func testAutomergeRowsDecoding()
func testAutomergeHierarchyReconstruction()
func testAutomergeMetadataDecoding()
func testAutomergeImagesDecoding()
func testAutomergeDecodingPerformance()
func testAutomergeDecodingMemory()
func testAutomergeCorruptedDataHandling()
func testAutomergeMissingFieldsHandling()
```

### 1.3 Round-Trip Testing
```
MUST TEST:
- Encode → Decode → Encode produces consistent binary
- Data integrity after round-trip
- All row properties preserved
- All metadata preserved
- Images preserved
- Bidirectional conversion from PropertyList to Automerge
```

**Tests Needed:**
```swift
func testAutomergeRoundTripWithSimpleOutline()
func testAutomergeRoundTripWithComplexHierarchy()
func testAutomergeRoundTripWithMetadata()
func testAutomergeRoundTripWithImages()
func testAutomergeRoundTripWithEncryption()
func testPropertyListToAutomergeConversion()
func testAutomergeToPropertyListConversion()
```

---

## 2. Change Tracking & Debouncing Tests

### 2.1 Automatic Change Tracking
```
CURRENT: Methods call rowsFile?.markAsDirty()
AUTOMERGE: Changes tracked automatically via mutations

MUST TEST:
- Changes to outline properties trigger saves
- Changes to row data trigger saves
- Multiple rapid changes coalesce into single save
- No data loss from concurrent changes
- Change notification order preserved
```

**Current Code Architecture:**
- `outlineContentDidChange()` calls `rowsFile?.markAsDirty()`
- `outlineViewPropertyDidChange()` calls `rowsFile?.markAsDirty()`
- Various row mutations call on outline: `outline.outlineContentDidChange()`
- ManagedResourceFile debounces with 5-second delay (line 142)

**Tests Needed:**
```swift
func testAutomergeChangeTracking_RowTopic()
func testAutomergeChangeTracking_RowNote()
func testAutomergeChangeTracking_RowCompletion()
func testAutomergeChangeTracking_OutlineMetadata()
func testAutomergeChangeTracking_Hierarchy()
func testAutomergeMultipleChangesDebounce()
func testAutomergeChangeCoalescing()
func testAutomergeChangeNotificationOrder()
func testAutomergeNoDataLossOnConcurrentChanges()
```

### 2.2 Debouncing Behavior
```
MUST TEST:
- 5-second debounce still works with Automerge
- Multiple changes within 5 seconds don't trigger multiple saves
- Forced saves bypass debounce (forceSave())
- Saves happen when debounce timer expires
- Early unload triggers immediate save
```

**Current Code:**
- `ManagedResourceFile.debounceSaveToDisk()` (line 130-143)
- `Outline.forceSave()` marks dirty and calls saveIfNecessary (line 2785)
- `Outline.unload()` calls `saveIfNecessary()` (line 2755)

**Tests Needed:**
```swift
func testAutomergeDebounce_RapidChanges()
func testAutomergeDebounce_TimerExpiry()
func testAutomergeDebounce_ChangeAfterExpiry()
func testAutomergeForceSave_BypassesDebounce()
func testAutomergeUnload_ImmediateSave()
func testAutomergeDebounce_Cancellation()
```

### 2.3 Dirty Flag Replacement
```
CURRENT: isDirty boolean tracks if save needed
AUTOMERGE: May use different mechanism (heads comparison, pending changes)

MUST TEST:
- Outline detects when changes need saving
- Clean state properly recognized
- No unnecessary saves
- No missed saves
```

**Tests Needed:**
```swift
func testAutomergeIsDirtyTracking()
func testAutomergeCleanStateDetection()
func testAutomergeUnnecessarySavePrevention()
```

---

## 3. Merge Conflict & CRDT Tests

### 3.1 Automatic Conflict Resolution
```
AUTOMERGE: Handles merge conflicts automatically via CRDTs
CURRENT: Ancestor fields in RowCoder track CloudKit conflicts

KEY DIFFERENCE:
- PropertyList: needs manual conflict tracking with ancestor fields
- Automerge: automatic convergence, no ancestor fields needed
- But: may need different testing approach

MUST TEST:
- Two edits to same row converge correctly
- Insertions at same position are ordered consistently
- Deletions don't conflict with edits
- Metadata changes merge properly
- Complex multi-node conflicts resolve
- No data loss in conflicts
```

**Affected Code:**
- `RowCoder.swift`: ancestor fields (lines 18, 24, 32-33, 45-46, 49-50)
- Outline+CloudKit: conflict tracking logic
- CloudKitOutlineZoneDelegate: merge logic

**Tests Needed:**
```swift
func testAutomergeCRDT_ConcurrentRowEdits()
func testAutomergeCRDT_ConcurrentRowInserts()
func testAutomergeCRDT_RowDeleteConflict()
func testAutomergeCRDT_ReorderConflict()
func testAutomergeCRDT_MetadataConflict()
func testAutomergeCRDT_ComplexMultiNodeConflict()
func testAutomergeCRDT_DataConsistency()
func testAutomergeCRDT_ConvergenceTime()
func testAutomergeCRDT_HistoricalConsistency()
```

### 3.2 Fractional Indexing with Automerge
```
CURRENT: Uses fractional indexing strings for row order
AUTOMERGE: Can use CRDTs for ordering (e.g., ordered maps/lists)

ISSUE: Need to decide:
- Keep fractional indexing strings in Automerge?
- Use Automerge's list/ordered-map types?
- Hybrid approach?

MUST TEST:
- Row ordering preserved after save/load
- Row reordering works correctly
- Inserting between rows maintains order
- Moving rows to different parents works
- Deep hierarchies maintain correct order
- Circular parent references prevented
```

**Current Migration Code:**
- `Outline+Persistence.migrateToFractionalIndexing()` (lines 163-195)
- RowCoder fractional indexing fields (lines 30-33)

**Tests Needed:**
```swift
func testAutomergeOrderingPreservation()
func testAutomergeReorderOperations()
func testAutomergeInsertBetweenRows()
func testAutomergeMoveRowToParent()
func testAutomergeDeepHierarchyOrdering()
func testAutomergeCircularReferenceDetection()
func testAutomergeOrderingConsistency()
```

### 3.3 Concurrent Edits Handling
```
MUST TEST:
- Same row edited on two devices
- Different rows edited on two devices
- Parent-child relationship changes simultaneously
- Reordering during edits
- Deletion during edits
- Metadata changes during content edits
```

**Tests Needed:**
```swift
func testAutomergeConcurrentEdits_SameRow()
func testAutomergeConcurrentEdits_DifferentRows()
func testAutomergeConcurrentEdits_HierarchyChange()
func testAutomergeConcurrentEdits_Reordering()
func testAutomergeConcurrentEdits_Deletion()
func testAutomergeConcurrentEdits_MetadataAndContent()
```

---

## 4. File Persistence & Coordination Tests

### 4.1 File Writing with Automerge
```
MUST TEST:
- Automerge binary written to disk correctly
- File size is reasonable
- File modification dates are correct
- Atomic writes (file not corrupted on crash)
- File permissions preserved
- Concurrent write coordination with NSFileCoordinator
```

**Current Code:**
- `ManagedResourceFile.saveFile()` (lines 180-199)
- Uses NSFileCoordinator for coordination

**Tests Needed:**
```swift
func testAutomergeFileWrite_BasicWrite()
func testAutomergeFileWrite_BinaryIntegrity()
func testAutomergeFileWrite_FileSize()
func testAutomergeFileWrite_ModificationDate()
func testAutomergeFileWrite_AtomicWrite()
func testAutomergeFileWrite_FilePermissions()
func testAutomergeFileWrite_ConcurrentWrites()
func testAutomergeFileWrite_NSFileCoordinator()
func testAutomergeFileWrite_LargeDocuments()
```

### 4.2 File Reading with Automerge
```
MUST TEST:
- Read Automerge binary from disk
- Modification date tracking
- Only reloading when file changed (optimization)
- Handling missing files
- Handling corrupted files
- Performance with large files
- Concurrent read coordination
```

**Current Code:**
- `ManagedResourceFile.loadFile()` (lines 153-178)
- Checks modification date before reloading (line 162)

**Tests Needed:**
```swift
func testAutomergeFileRead_BasicRead()
func testAutomergeFileRead_ModificationDateTracking()
func testAutomergeFileRead_SkipUnchangedFile()
func testAutomergeFileRead_MissingFile()
func testAutomergeFileRead_CorruptedFile()
func testAutomergeFileRead_LargeFiles()
func testAutomergeFileRead_ConcurrentReads()
func testAutomergeFileRead_NSFileCoordinator()
```

### 4.3 External Change Detection
```
CURRENT: NSFilePresenter.presentedItemDidChange() (line 58-62)
AUTOMERGE: Same mechanism, but merges Automerge documents

MUST TEST:
- External file changes detected
- External changes merged correctly
- Dirty outline doesn't reload (prevents data loss)
- File watcher properly suspended/resumed
- iCloud changes detected and merged
- Simultaneous local + external changes handled
```

**Tests Needed:**
```swift
func testAutomergeExternalChange_Detection()
func testAutomergeExternalChange_Merge()
func testAutomergeExternalChange_DirtyOutlineIgnored()
func testAutomergeFilePresenter_Suspension()
func testAutomergeFilePresenter_Resume()
func testAutomergeFilePresenter_iCloudChanges()
func testAutomergeExternalChange_SimultaneousLocal()
```

### 4.4 File Deletion
```
MUST TEST:
- Automerge file deleted from disk
- Associated image files deleted
- File deletion during active edits handled
- Backlinks cleaned up on deletion
- CloudKit records deleted
```

**Current Code:**
- `ManagedResourceFile.deleteFile()` (lines 201-218)
- `Outline.delete()` (lines 2797-2819)

**Tests Needed:**
```swift
func testAutomergeFileDeletion_Basic()
func testAutomergeFileDeletion_WithImages()
func testAutomergeFileDeletion_BacklinksCleanup()
func testAutomergeFileDeletion_CloudKitSync()
func testAutomergeFileDeletion_DuringEdits()
```

---

## 5. CloudKit Sync Tests

### 5.1 Automerge Document ↔ CloudKit Record Mapping
```
ISSUE: How to sync Automerge binary with CloudKit?

OPTIONS:
A) Store Automerge binary in CloudKit record field
B) Map Automerge changes to individual CloudKit records per row
C) Store complete snapshot + deltas

MUST TEST:
- Outline record metadata syncs (title, settings)
- Row records synced with Automerge data
- Image records synced
- Sync happens after debounce period
- Network errors don't lose local changes
- CloudKit quotas respected
```

**Current Code:**
- `Outline+CloudKit.apply()` processes CloudKit updates
- `requestCloudKitUpdate()` queues updates (appears ~20 times)
- `CloudKitOutlineZoneDelegate` handles zone operations
- CloudKitRecordType fields (lines 16-32 of Outline+CloudKit.swift)

**Tests Needed:**
```swift
func testAutomergeCloudKit_OutlineMetadataSyncToCloud()
func testAutomergeCloudKit_OutlineMetadataSyncFromCloud()
func testAutomergeCloudKit_RowDataSyncToCloud()
func testAutomergeCloudKit_RowDataSyncFromCloud()
func testAutomergeCloudKit_ImagesSyncToCloud()
func testAutomergeCloudKit_HierarchySyncConsistency()
func testAutomergeCloudKit_NetworkErrorRecovery()
func testAutomergeCloudKit_QuotaHandling()
func testAutomergeCloudKit_SyncLatency()
```

### 5.2 Batch CloudKit Requests
```
CURRENT: beginCloudKitBatchRequest/endCloudKitBatchRequest batch updates

MUST TEST:
- Automerge changes queued in batches
- Batch size manageable (CloudKit has limits)
- Batch timing coordinated with debounce
- No requests lost in batch processing
```

**Current Code:**
- `Outline.beginCloudKitBatchRequest()` (line 2886)
- `Outline.endCloudKitBatchRequest()` (line 2900)
- Used in migration code (line 186)

**Tests Needed:**
```swift
func testAutomergeBatchCloudKit_Batching()
func testAutomergeBatchCloudKit_BatchSize()
func testAutomergeBatchCloudKit_DebounceCoordination()
func testAutomergeBatchCloudKit_NoDataLoss()
```

### 5.3 Merge from CloudKit
```
CURRENT: apply(_ update: CloudKitOutlineUpdate)
AUTOMERGE: Need to merge CloudKit Automerge document with local

MUST TEST:
- CloudKit version merged into local
- CRDT automatic merge applied
- Conflict detection/resolution
- No duplicate data
- User changes preserved
- CloudKit deletions respected
```

**Tests Needed:**
```swift
func testAutomergeCloudKitMerge_IncomingChanges()
func testAutomergeCloudKitMerge_Conflicts()
func testAutomergeCloudKitMerge_Deletions()
func testAutomergeCloudKitMerge_UserChangesPreserved()
func testAutomergeCloudKitMerge_ConsistencyPostMerge()
```

---

## 6. Encryption Tests

### 6.1 Automerge Document Encryption
```
CURRENT: 
- loadRowFileData: decrypt data if locked (lines 12-20)
- buildRowFileData: encrypt data if locked (lines 78-87)

AUTOMERGE:
- Must encrypt entire Automerge binary document
- Same encryption service provider

MUST TEST:
- Automerge binary encrypted correctly
- Encrypted binary decrypted correctly
- Encryption key lifecycle
- No key leakage
- Performance impact
- Large document encryption
- Encryption during iCloud sync
```

**Current Code:**
- `Outline+Persistence.loadRowFileData()` encryption (lines 12-20)
- `Outline+Persistence.buildRowFileData()` encryption (lines 78-87)
- `encryptionService` property set in load() (line 2726)

**Tests Needed:**
```swift
func testAutomergeEncryption_Encrypt()
func testAutomergeEncryption_Decrypt()
func testAutomergeEncryption_RoundTrip()
func testAutomergeEncryption_KeyManagement()
func testAutomergeEncryption_Performance()
func testAutomergeEncryption_LargeDocuments()
func testAutomergeEncryption_iCloudSync()
func testAutomergeEncryption_NoKeyLeakage()
```

### 6.2 Lock/Unlock Operations
```
CURRENT: update(isLocked:) method

AUTOMERGE: Same flow but with Automerge data

MUST TEST:
- Locking encrypted outline works
- Unlocking decrypted outline works
- Re-encryption of document
- Key switching
```

**Tests Needed:**
```swift
func testAutomergeLock_Locking()
func testAutomergeLock_Unlocking()
func testAutomergeLock_Reencryption()
func testAutomergeLock_KeySwitching()
```

---

## 7. Undo/Redo Tests

### 7.1 Undo/Redo with Automerge
```
ISSUE: Automerge has built-in history/undo

CURRENT: UndoManager handles undo/redo
AUTOMERGE: May use Automerge.save()/history

MUST TEST:
- Undo works with Automerge changes
- Redo works correctly
- Multiple undo/redo sequence
- Undo preserves data integrity
- Undo doesn't corrupt file
- Undo compatible with CloudKit sync
```

**Current Code:**
- `Outline.undoManager` property
- Various operations register with UndoManager

**Tests Needed:**
```swift
func testAutomergeUndo_BasicUndo()
func testAutomergeUndo_BasicRedo()
func testAutomergeUndo_UndoRedoSequence()
func testAutomergeUndo_DataIntegrity()
func testAutomergeUndo_FileIntegrity()
func testAutomergeUndo_CloudKitConsistency()
func testAutomergeUndo_ConcurrentUndoCloudKit()
```

---

## 8. Migration & Backward Compatibility Tests

### 8.1 PropertyList → Automerge Migration
```
MUST TEST:
- Load old PropertyList files
- Convert to Automerge format
- Data integrity preserved in conversion
- All row properties migrated
- Hierarchy preserved
- Metadata preserved
- Images migrated
- Encryption keys migrated
- No data loss
- Rollback capability
```

**Current Code:**
- `Outline+Persistence.migrateToFractionalIndexing()` is similar pattern (lines 163-195)
- Version handling in OutlineRows decoder (lines 241-288)

**Tests Needed:**
```swift
func testAutomergeMigration_PropertyListToAutomerge()
func testAutomergeMigration_DataIntegrity()
func testAutomergeMigration_HierarchyPreservation()
func testAutomergeMigration_MetadataPreservation()
func testAutomergeMigration_ImagesPreservation()
func testAutomergeMigration_EncryptionPreservation()
func testAutomergeMigration_LargeDocuments()
func testAutomergeMigration_CorruptedFiles()
func testAutomergeMigration_Rollback()
```

### 8.2 File Format Versioning
```
MUST TEST:
- Old Automerge format recognized
- Version migration path exists
- No data loss in format changes
- Forward compatibility considerations
```

**Tests Needed:**
```swift
func testAutomergeVersioning_Version1Load()
func testAutomergeVersioning_VersionMigration()
func testAutomergeVersioning_ForwardCompatibility()
```

---

## 9. Performance & Scalability Tests

### 9.1 Large Document Performance
```
CURRENT: 50k+ rows test (OutlinePersistenceTests line 88 adds only 100)

AUTOMERGE: Must handle large documents efficiently

MUST TEST:
- Load time with 50k rows
- Save time with 50k rows
- Memory usage with large docs
- Merge performance with large docs
- Search performance with large docs
- Undo/redo with large docs
```

**Tests Needed:**
```swift
func testAutomergePerformance_Load_50kRows()
func testAutomergePerformance_Save_50kRows()
func testAutomergePerformance_Memory_50kRows()
func testAutomergePerformance_Merge_50kRows()
func testAutomergePerformance_Search_50kRows()
func testAutomergePerformance_UndoRedo_50kRows()
func testAutomergePerformance_FileSize_Comparison()
```

### 9.2 Sync Performance
```
MUST TEST:
- CloudKit sync latency
- Debounce + sync throughput
- Network bandwidth usage
- Concurrent device sync
- Sync under poor network
```

**Tests Needed:**
```swift
func testAutomergeSyncPerformance_Latency()
func testAutomergeSyncPerformance_Throughput()
func testAutomergeSyncPerformance_Bandwidth()
func testAutomergeSyncPerformance_ConcurrentDevices()
func testAutomergeSyncPerformance_PoorNetwork()
```

### 9.3 Memory Footprint
```
MUST TEST:
- Outline in-memory size
- Automerge document overhead
- Document history overhead
- Comparison with PropertyList baseline
```

**Tests Needed:**
```swift
func testAutomergeMemory_Footprint()
func testAutomergeMemory_HistoryOverhead()
func testAutomergeMemory_Comparison()
```

---

## 10. Integration & Edge Cases Tests

### 10.1 Multi-Device Sync
```
MUST TEST:
- Edit on device A
- Edit on device B (while A offline)
- Devices come online
- Merge happens correctly
- No conflicts or data loss
- Sync order doesn't matter
```

**Tests Needed:**
```swift
func testAutomergeMultiDevice_ConcurrentEdits()
func testAutomergeMultiDevice_OfflineSync()
func testAutomergeMultiDevice_MergeConsistency()
func testAutomergeMultiDevice_SyncOrder()
```

### 10.2 Shared Outlines
```
CURRENT: DocumentLinks and sharing support
AUTOMERGE: Must work with Automerge

MUST TEST:
- Sharing outline with Automerge
- Receiving changes from shared outline
- Permissions enforcement
- Edit conflict resolution in shared outline
```

**Tests Needed:**
```swift
func testAutomergeSharing_BasicShare()
func testAutomergeSharing_ReceiveChanges()
func testAutomergeSharing_Permissions()
func testAutomergeSharing_EditConflicts()
```

### 10.3 Document Linking
```
CURRENT: documentLinks and backlinks
AUTOMERGE: Must maintain link integrity

MUST TEST:
- Links preserved through Automerge save/load
- Backlinks updated correctly
- Link target deletion handled
- Link metadata synced
```

**Tests Needed:**
```swift
func testAutomergeLinks_PreserveLinksMeta()
func testAutomergeLinks_UpdateBacklinks()
func testAutomergeLinks_TargetDeletion()
func testAutomergeLinks_SyncMetadata()
```

### 10.4 Tags Management
```
CURRENT: Outline.tags, createTag(), deleteTag()
AUTOMERGE: Must sync with Automerge

MUST TEST:
- Tags stored in Automerge
- Tag creation/deletion synced
- Tag references in rows maintained
- Tag merging on conflict
```

**Tests Needed:**
```swift
func testAutomergeTags_Store()
func testAutomergeTags_CreateDelete()
func testAutomergeTags_RowReferences()
func testAutomergeTags_MergeConflict()
```

### 10.5 Images Handling
```
CURRENT: Separate ImagesFile, images dictionary
AUTOMERGE: How to store images?

ISSUE: Binary images in Automerge may be inefficient
OPTIONS:
- Separate Automerge document for images
- Reference external storage
- Embed as base64

MUST TEST:
- Image storage strategy
- Image retrieval
- Image sync with Automerge
- Large images handling
```

**Tests Needed:**
```swift
func testAutomergeImages_Store()
func testAutomergeImages_Retrieve()
func testAutomergeImages_Sync()
func testAutomergeImages_LargeImages()
```

### 10.6 Account & Document Lifecycle
```
CURRENT: Account manages documents
AUTOMERGE: Must maintain lifecycle

MUST TEST:
- Document creation
- Document loading
- Document unloading (saves automatically)
- Document deletion
- Account switching
- Multiple accounts
```

**Tests Needed:**
```swift
func testAutomergeDocumentLifecycle_Create()
func testAutomergeDocumentLifecycle_Load()
func testAutomergeDocumentLifecycle_Unload()
func testAutomergeDocumentLifecycle_Delete()
func testAutomergeDocumentLifecycle_AccountSwitch()
```

---

## 11. Error Handling & Recovery Tests

### 11.1 Corruption Recovery
```
MUST TEST:
- Corrupted Automerge binary handled gracefully
- Partial file corruption recovery
- Automatic recovery with backup
- Error reporting
```

**Tests Needed:**
```swift
func testAutomergeRecovery_CorruptedBinary()
func testAutomergeRecovery_PartialCorruption()
func testAutomergeRecovery_BackupRecovery()
func testAutomergeRecovery_ErrorReporting()
```

### 11.2 Sync Error Recovery
```
MUST TEST:
- CloudKit sync failure handling
- Retry logic
- Exponential backoff
- User notification
- State consistency after failure
```

**Tests Needed:**
```swift
func testAutomergeSyncError_NetworkFailure()
func testAutomergeSyncError_RetryLogic()
func testAutomergeSyncError_ExponentialBackoff()
func testAutomergeSyncError_StateConsistency()
```

### 11.3 Encryption Error Handling
```
MUST TEST:
- Decryption failures
- Key not found
- Wrong key provided
- Partial encryption failure
```

**Tests Needed:**
```swift
func testAutomergeEncryptionError_DecryptionFailure()
func testAutomergeEncryptionError_MissingKey()
func testAutomergeEncryptionError_WrongKey()
```

---

## 12. Import/Export Tests

### 12.1 OPML Import with Automerge
```
CURRENT: Account.importOPML()
AUTOMERGE: Must populate Automerge document

MUST TEST:
- OPML structure correctly mapped to Automerge
- All OPML data preserved
- Hierarchy preserved
- Metadata preserved
- Image handling
- Performance
```

**Tests Needed:**
```swift
func testAutomergeOPMLImport_BasicStructure()
func testAutomergeOPMLImport_Hierarchy()
func testAutomergeOPMLImport_Metadata()
func testAutomergeOPMLImport_Images()
func testAutomergeOPMLImport_Performance()
```

### 12.2 Export to OPML from Automerge
```
MUST TEST:
- Automerge document exported as valid OPML
- All data included in export
- Hierarchy preserved
- Formatting preserved
- Performance with large documents
```

**Tests Needed:**
```swift
func testAutomergeOPMLExport_ValidStructure()
func testAutomergeOPMLExport_DataIntegrity()
func testAutomergeOPMLExport_Hierarchy()
func testAutomergeOPMLExport_Performance()
```

### 12.3 Markdown Export from Automerge
```
CURRENT: Outline.markdownList(), markdownDoc()
AUTOMERGE: Must work from Automerge data

MUST TEST:
- Markdown generation from Automerge
- Formatting preserved
- Links preserved
- Hierarchy formatted correctly
```

**Tests Needed:**
```swift
func testAutomergeMarkdownExport_List()
func testAutomergeMarkdownExport_Document()
func testAutomergeMarkdownExport_Formatting()
func testAutomergeMarkdownExport_Links()
```

---

## 13. State Management Tests

### 13.1 Outline ↔ Automerge Sync
```
ISSUE: Outline is in-memory representation
Automerge is persistent data structure

MUST TEST:
- In-memory Outline stays in sync with Automerge
- No stale data in Outline
- Changes in Outline reflected in Automerge
- External Automerge changes reflected in Outline
```

**Tests Needed:**
```swift
func testAutomergeStateSync_RowChanges()
func testAutomergeStateSync_Metadata()
func testAutomergeStateSync_Hierarchy()
func testAutomergeStateSync_ExternalChanges()
func testAutomergeStateSync_NoStaleData()
```

### 13.2 View Updates
```
CURRENT: Outline publishes changes via notifications
AUTOMERGE: Same must work

MUST TEST:
- View updates on Automerge change
- Change notifications sent correctly
- UI stays synchronized
- No missed updates
- No duplicate updates
```

**Tests Needed:**
```swift
func testAutomergeNotifications_RowChanged()
func testAutomergeNotifications_MetadataChanged()
func testAutomergeNotifications_HierarchyChanged()
func testAutomergeNotifications_NoDuplicates()
func testAutomergeNotifications_NoMissed()
```

---

## 14. Compatibility Tests

### 14.1 Existing Feature Compatibility
```
MUST TEST:
- Focus mode
- Numbering style
- Filtering (completed, notes)
- Backlinks
- Search
- Spell checking
- Auto-linking
- All metadata properties
```

**Tests Needed:**
```swift
func testAutomergeCompat_FocusMode()
func testAutomergeCompat_NumberingStyle()
func testAutomergeCompat_Filtering()
func testAutomergeCompat_Backlinks()
func testAutomergeCompat_Search()
func testAutomergeCompat_Metadata()
```

### 14.2 Platform Compatibility
```
MUST TEST:
- iOS compatibility
- macOS compatibility
- iPadOS compatibility
- App extensions
- Share extension
- Spotlight indexing
```

**Tests Needed:**
```swift
func testAutomergePlatform_iOS()
func testAutomergePlatform_macOS()
func testAutomergePlatform_iPadOS()
func testAutomergePlatform_ShareExtension()
func testAutomergePlatform_Spotlight()
```

---

## Test Implementation Priority

### Phase 1 (Critical - Must work)
1. Serialization/Deserialization (Section 1)
2. CRDT Merge (Section 3)
3. File Persistence (Section 4)
4. CloudKit Integration (Section 5)

### Phase 2 (High Priority)
1. Encryption (Section 6)
2. Multi-Device Sync (Section 10.1)
3. Performance (Section 9)
4. Error Handling (Section 11)

### Phase 3 (Important)
1. Migration (Section 8)
2. Import/Export (Section 12)
3. State Management (Section 13)
4. Existing Features (Section 14)

### Phase 4 (Refinement)
1. Edge Cases (Section 10)
2. Undo/Redo (Section 7)
3. Performance Optimization

---

## Summary

**Total Test Categories:** 14  
**Total Test Functions Needed:** ~150+  
**Affected Source Files:**
- Outline.swift
- Outline+Persistence.swift
- Outline+CloudKit.swift
- RowCoder.swift
- Account.swift
- ManagedResourceFile.swift
- CloudKitOutlineZoneDelegate.swift
- All persistence-related classes

**Estimated Effort:** 2-3 months for comprehensive testing
