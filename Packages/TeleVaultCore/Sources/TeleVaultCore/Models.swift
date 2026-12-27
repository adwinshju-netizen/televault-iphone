import Foundation

/// One stored part of a file inside a Telegram private channel.
/// Phase 2 (TDLib) fills `messageID` / `channelID` after a real upload.
/// In sample v1 these stay nil — nothing is uploaded.
public struct PartRef: Codable, Equatable, Sendable, Hashable {
    public var partIndex: Int
    public var byteCount: Int64
    public var messageID: Int64?
    public var channelID: Int64?
    public var sha256Hex: String?

    public init(partIndex: Int, byteCount: Int64, messageID: Int64? = nil,
                channelID: Int64? = nil, sha256Hex: String? = nil) {
        self.partIndex = partIndex
        self.byteCount = byteCount
        self.messageID = messageID
        self.channelID = channelID
        self.sha256Hex = sha256Hex
    }
}

public enum DriveItemKind: String, Codable, Sendable {
    case file
    case folder
}

/// One file or folder in the TeleVault drive.
/// Folders are logical (index-only) — we do NOT create one Telegram
/// channel per folder. Everything lives in one private channel and
/// this index is the map. Rename/move then never re-uploads bytes.
public struct DriveItem: Codable, Equatable, Sendable, Identifiable, Hashable {
    public var id: UUID
    public var name: String
    public var kind: DriveItemKind
    public var parentID: UUID?
    public var sizeBytes: Int64
    public var mimeType: String?
    public var createdAt: Date
    public var modifiedAt: Date
    public var parts: [PartRef]
    public var isFavorite: Bool
    public var isTrashed: Bool

    public init(id: UUID = UUID(), name: String, kind: DriveItemKind,
                parentID: UUID? = nil, sizeBytes: Int64 = 0, mimeType: String? = nil,
                createdAt: Date = Date(), modifiedAt: Date = Date(),
                parts: [PartRef] = [], isFavorite: Bool = false, isTrashed: Bool = false) {
        self.id = id
        self.name = name
        self.kind = kind
        self.parentID = parentID
        self.sizeBytes = sizeBytes
        self.mimeType = mimeType
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.parts = parts
        self.isFavorite = isFavorite
        self.isTrashed = isTrashed
    }

    public var isFolder: Bool { kind == .folder }

    /// True only when every part has a real Telegram message behind it.
    public var isFullyUploaded: Bool {
        kind == .file && !parts.isEmpty && parts.allSatisfy { $0.messageID != nil }
    }

    public var fileExtension: String {
        (name as NSString).pathExtension.lowercased()
    }
}

public enum ByteFormat {
    public static func string(_ bytes: Int64) -> String {
        let f = ByteCountFormatter()
        f.allowedUnits = [.useKB, .useMB, .useGB, .useTB]
        f.countStyle = .file
        return f.string(fromByteCount: max(0, bytes))
    }
}
