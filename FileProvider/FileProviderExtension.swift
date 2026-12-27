import FileProvider
import Foundation
import TeleVaultCore
import UniformTypeIdentifiers

// MARK: - PHASE 2 SKELETON — not wired yet
//
// This extension is what will make TeleVault appear as a location
// in the iOS Files app. In sample v1 it compiles as a skeleton and
// reports "not authenticated" — the domain is not even registered
// yet (see Docs/PHASE2-TDLIB.md).
//
// Phase 2 wiring checklist:
//  1. Main app registers an NSFileProviderDomain after TDLib login
//     (NSFileProviderManager.add) and removes it on logout.
//  2. Manifest (DriveManifest JSON) is stored in the App Group
//     container group.com.edwin.televault; this extension reads it.
//  3. fetchContents downloads parts via TDLib and joins them.
//  4. createItem/modifyItem chunk + upload via TDLib, then update
//     the manifest and signal the working set.
//
// IMPORTANT (SideStore): if the app is re-signed on-device with a
// free Apple ID, whether this extension keeps working must be
// tested on Edwin's iPhone. The in-app file manager is the
// guaranteed surface; Files-app integration is a bonus until proven.

final class FileProviderExtension: NSObject, NSFileProviderReplicatedExtension {
    private let domain: NSFileProviderDomain

    required init(domain: NSFileProviderDomain) {
        self.domain = domain
        super.init()
    }

    func invalidate() {
        // Phase 2: cancel TDLib requests owned by this extension.
    }

    func item(for identifier: NSFileProviderItemIdentifier,
                       request: NSFileProviderRequest,
                       completionHandler: @escaping (NSFileProviderItem?, Error?) -> Void) -> Progress {
        // Phase 2: look the identifier up in the App Group manifest.
        if identifier == .rootContainer {
            completionHandler(TeleVaultFileProviderItem.root, nil)
        } else {
            completionHandler(nil, NSFileProviderError(.noSuchItem))
        }
        return Progress(totalUnitCount: 1)
    }

    func enumerator(for containerItemIdentifier: NSFileProviderItemIdentifier,
                             request: NSFileProviderRequest) throws -> NSFileProviderEnumerator {
        FileProviderEnumerator(containerIdentifier: containerItemIdentifier)
    }

    func fetchContents(for itemIdentifier: NSFileProviderItemIdentifier,
                                version: NSFileProviderItemVersion?,
                                request: NSFileProviderRequest,
                                completionHandler: @escaping (URL?, NSFileProviderItem?, Error?) -> Void) -> Progress {
        // Phase 2: download + join parts via TDLib into a temp file.
        completionHandler(nil, nil, NSFileProviderError(.notAuthenticated))
        return Progress(totalUnitCount: 1)
    }

    func createItem(basedOn itemTemplate: NSFileProviderItem,
                             fields: NSFileProviderItemFields,
                             contents url: URL?,
                             options: NSFileProviderCreateItemOptions = [],
                             request: NSFileProviderRequest,
                             completionHandler: @escaping (NSFileProviderItem?, NSFileProviderItemFields, Bool, Error?) -> Void) -> Progress {
        // Phase 2: chunk (ChunkPlanner) + upload parts, update manifest.
        completionHandler(nil, [], false, NSFileProviderError(.notAuthenticated))
        return Progress(totalUnitCount: 1)
    }

    func modifyItem(_ item: NSFileProviderItem,
                             baseVersion version: NSFileProviderItemVersion,
                             changedFields: NSFileProviderItemFields,
                             contents newContents: URL?,
                             options: NSFileProviderModifyItemOptions = [],
                             request: NSFileProviderRequest,
                             completionHandler: @escaping (NSFileProviderItem?, NSFileProviderItemFields, Bool, Error?) -> Void) -> Progress {
        // Phase 2: rename/move = manifest-only; content change = re-upload.
        completionHandler(nil, [], false, NSFileProviderError(.notAuthenticated))
        return Progress(totalUnitCount: 1)
    }

    func deleteItem(identifier: NSFileProviderItemIdentifier,
                             baseVersion version: NSFileProviderItemVersion,
                             options: NSFileProviderDeleteItemOptions = [],
                             request: NSFileProviderRequest,
                             completionHandler: @escaping (Error?) -> Void) -> Progress {
        // Phase 2: delete part messages + manifest entry.
        completionHandler(NSFileProviderError(.notAuthenticated))
        return Progress(totalUnitCount: 1)
    }
}

/// NSFileProviderItem backed by a DriveItem (root for now).
final class TeleVaultFileProviderItem: NSObject, NSFileProviderItem {
    static let root = TeleVaultFileProviderItem(
        identifier: .rootContainer, parent: .rootContainer,
        filename: "TeleVault", isFolder: true, size: nil)

    let itemIdentifier: NSFileProviderItemIdentifier
    let parentItemIdentifier: NSFileProviderItemIdentifier
    let filename: String
    private let isFolder: Bool
    private let size: Int64?

    init(identifier: NSFileProviderItemIdentifier,
         parent: NSFileProviderItemIdentifier,
         filename: String, isFolder: Bool, size: Int64?) {
        self.itemIdentifier = identifier
        self.parentItemIdentifier = parent
        self.filename = filename
        self.isFolder = isFolder
        self.size = size
    }

    convenience init(driveItem: DriveItem) {
        self.init(
            identifier: NSFileProviderItemIdentifier(driveItem.id.uuidString),
            parent: driveItem.parentID.map { NSFileProviderItemIdentifier($0.uuidString) }
                ?? .rootContainer,
            filename: driveItem.name,
            isFolder: driveItem.isFolder,
            size: driveItem.isFolder ? nil : driveItem.sizeBytes)
    }

    var contentType: UTType { isFolder ? .folder : .data }
    var capabilities: NSFileProviderItemCapabilities {
        isFolder
            ? [.allowsReading, .allowsContentEnumerating, .allowsAddingSubItems,
               .allowsRenaming, .allowsDeleting]
            : [.allowsReading, .allowsWriting, .allowsRenaming,
               .allowsDeleting, .allowsReparenting]
    }
    var documentSize: NSNumber? { size.map { NSNumber(value: $0) } }
    var itemVersion: NSFileProviderItemVersion {
        NSFileProviderItemVersion(contentVersion: Data([1]), metadataVersion: Data([1]))
    }
}
