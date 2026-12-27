import Foundation

public enum DriveIndexError: Error, Equatable, Sendable {
    case itemNotFound
    case parentNotFound
    case parentIsNotFolder
    case emptyName
    case duplicateNameInFolder(String)
    case cannotMoveIntoSelfOrDescendant
}

/// The drive map: every file/folder, parent links, and part refs.
/// Pure value type — no network, no disk. Phase 2 persists this as
/// the manifest (see Manifest.swift) locally and in the channel.
public struct DriveIndex: Codable, Equatable, Sendable {
    public private(set) var items: [UUID: DriveItem]

    public init(items: [DriveItem] = []) {
        self.items = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
    }

    public var allItems: [DriveItem] { Array(items.values) }
    public var fileCount: Int { items.values.filter { $0.kind == .file && !$0.isTrashed }.count }
    public var folderCount: Int { items.values.filter { $0.kind == .folder && !$0.isTrashed }.count }
    public var totalSizeBytes: Int64 {
        items.values.filter { $0.kind == .file && !$0.isTrashed }.reduce(0) { $0 + $1.sizeBytes }
    }

    public func item(_ id: UUID) -> DriveItem? { items[id] }

    /// Children of a folder (nil = drive root), folders first, then name.
    public func children(of parentID: UUID?, includeTrashed: Bool = false) -> [DriveItem] {
        items.values
            .filter { $0.parentID == parentID && (includeTrashed || !$0.isTrashed) }
            .sorted {
                if $0.isFolder != $1.isFolder { return $0.isFolder }
                return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
    }

    public func search(_ query: String) -> [DriveItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return [] }
        return items.values
            .filter { !$0.isTrashed && $0.name.localizedCaseInsensitiveContains(q) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    /// Root-to-item breadcrumb names, e.g. ["Weddings", "2026", "clip.mp4"].
    public func pathNames(for id: UUID) -> [String] {
        var names: [String] = []
        var current = items[id]
        var guardCount = 0
        while let item = current, guardCount < 10_000 {
            names.append(item.name)
            current = item.parentID.flatMap { items[$0] }
            guardCount += 1
        }
        return names.reversed()
    }

    // MARK: - Mutations

    @discardableResult
    public mutating func add(_ item: DriveItem) throws -> DriveItem {
        var item = item
        item.name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !item.name.isEmpty else { throw DriveIndexError.emptyName }
        try validateParent(item.parentID)
        try validateNoDuplicate(name: item.name, parentID: item.parentID, excluding: nil)
        items[item.id] = item
        return item
    }

    @discardableResult
    public mutating func addFolder(name: String, parentID: UUID? = nil) throws -> DriveItem {
        try add(DriveItem(name: name, kind: .folder, parentID: parentID))
    }

    public mutating func rename(_ id: UUID, to newName: String) throws {
        guard var item = items[id] else { throw DriveIndexError.itemNotFound }
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw DriveIndexError.emptyName }
        try validateNoDuplicate(name: trimmed, parentID: item.parentID, excluding: id)
        item.name = trimmed
        item.modifiedAt = Date()
        items[id] = item
    }

    public mutating func move(_ id: UUID, to newParentID: UUID?) throws {
        guard var item = items[id] else { throw DriveIndexError.itemNotFound }
        try validateParent(newParentID)
        if let newParentID {
            // Walk up from the destination: meeting `id` means a cycle.
            var cursor: UUID? = newParentID
            var guardCount = 0
            while let c = cursor, guardCount < 10_000 {
                if c == id { throw DriveIndexError.cannotMoveIntoSelfOrDescendant }
                cursor = items[c]?.parentID
                guardCount += 1
            }
        }
        try validateNoDuplicate(name: item.name, parentID: newParentID, excluding: id)
        item.parentID = newParentID
        item.modifiedAt = Date()
        items[id] = item
    }

    /// Deletes an item and, for folders, everything inside it.
    /// Returns the removed items so Phase 2 can delete their
    /// Telegram messages too.
    @discardableResult
    public mutating func delete(_ id: UUID) throws -> [DriveItem] {
        guard items[id] != nil else { throw DriveIndexError.itemNotFound }
        var removed: [DriveItem] = []
        var stack: [UUID] = [id]
        while let current = stack.popLast() {
            if let item = items.removeValue(forKey: current) {
                removed.append(item)
                stack.append(contentsOf: items.values.filter { $0.parentID == current }.map(\.id))
            }
        }
        return removed
    }

    public mutating func setTrashed(_ id: UUID, _ trashed: Bool) throws {
        guard var item = items[id] else { throw DriveIndexError.itemNotFound }
        item.isTrashed = trashed
        item.modifiedAt = Date()
        items[id] = item
    }

    public mutating func setFavorite(_ id: UUID, _ favorite: Bool) throws {
        guard var item = items[id] else { throw DriveIndexError.itemNotFound }
        item.isFavorite = favorite
        items[id] = item
    }

    // MARK: - Validation

    private func validateParent(_ parentID: UUID?) throws {
        guard let parentID else { return }
        guard let parent = items[parentID] else { throw DriveIndexError.parentNotFound }
        guard parent.isFolder else { throw DriveIndexError.parentIsNotFolder }
    }

    private func validateNoDuplicate(name: String, parentID: UUID?, excluding: UUID?) throws {
        let clash = items.values.contains {
            $0.id != excluding && $0.parentID == parentID && !$0.isTrashed
                && $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame
        }
        if clash { throw DriveIndexError.duplicateNameInFolder(name) }
    }
}
