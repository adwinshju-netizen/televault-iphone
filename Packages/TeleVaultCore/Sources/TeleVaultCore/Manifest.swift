import Foundation

/// Manifest v1 — the JSON map of the whole drive.
/// Phase 2 stores one copy in the app (App Group container, shared
/// with the File Provider extension) and one copy as a pinned file
/// message in the private Telegram channel, so a new phone can
/// rebuild the drive from the channel alone.
public struct DriveManifest: Codable, Equatable, Sendable {
    public static let currentVersion = 1

    public var version: Int
    public var generatedAt: Date
    /// Private channel that holds the file parts. Nil in sample v1.
    public var channelID: Int64?
    public var items: [DriveItem]

    public init(version: Int = DriveManifest.currentVersion,
                generatedAt: Date = Date(),
                channelID: Int64? = nil,
                items: [DriveItem]) {
        self.version = version
        self.generatedAt = generatedAt
        self.channelID = channelID
        self.items = items
    }

    public init(index: DriveIndex, channelID: Int64? = nil, generatedAt: Date = Date()) {
        self.init(generatedAt: generatedAt, channelID: channelID,
                  items: index.allItems.sorted { $0.id.uuidString < $1.id.uuidString })
    }

    public var index: DriveIndex { DriveIndex(items: items) }
}

public enum ManifestError: Error, Equatable, Sendable {
    case unsupportedVersion(Int)
}

public enum ManifestCodec {
    public static func encode(_ manifest: DriveManifest) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(manifest)
    }

    public static func decode(_ data: Data) throws -> DriveManifest {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let manifest = try decoder.decode(DriveManifest.self, from: data)
        guard manifest.version == DriveManifest.currentVersion else {
            throw ManifestError.unsupportedVersion(manifest.version)
        }
        return manifest
    }
}
