import Foundation

/// Splits a file into Telegram-sized parts.
/// Telegram limit is 2 GB per file (4 GB Premium). We plan at 1.9 GB
/// so a part never crosses the limit after container overhead.
public struct ChunkPlanner: Sendable {
    public static let defaultMaxPartBytes: Int64 = 1_900_000_000 // 1.9 GB

    public let maxPartBytes: Int64

    public init(maxPartBytes: Int64 = ChunkPlanner.defaultMaxPartBytes) {
        precondition(maxPartBytes > 0, "maxPartBytes must be positive")
        self.maxPartBytes = maxPartBytes
    }

    public struct Chunk: Equatable, Sendable {
        public let index: Int
        public let offset: Int64
        public let byteCount: Int64
        public init(index: Int, offset: Int64, byteCount: Int64) {
            self.index = index
            self.offset = offset
            self.byteCount = byteCount
        }
    }

    public func needsSplit(fileSize: Int64) -> Bool {
        fileSize > maxPartBytes
    }

    public func partCount(fileSize: Int64) -> Int {
        guard fileSize > 0 else { return 1 }
        return Int((fileSize + maxPartBytes - 1) / maxPartBytes)
    }

    /// Ordered chunks covering [0, fileSize). An empty file gets one
    /// zero-byte chunk so it still becomes one Telegram message.
    public func plan(fileSize: Int64) -> [Chunk] {
        guard fileSize > 0 else {
            return [Chunk(index: 0, offset: 0, byteCount: 0)]
        }
        var chunks: [Chunk] = []
        var offset: Int64 = 0
        var index = 0
        while offset < fileSize {
            let count = min(maxPartBytes, fileSize - offset)
            chunks.append(Chunk(index: index, offset: offset, byteCount: count))
            offset += count
            index += 1
        }
        return chunks
    }

    /// PartRefs (message IDs still nil) ready to store in the index
    /// before Phase 2 upload fills them in.
    public func partRefs(fileSize: Int64) -> [PartRef] {
        plan(fileSize: fileSize).map {
            PartRef(partIndex: $0.index, byteCount: $0.byteCount)
        }
    }
}
