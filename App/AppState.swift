import Foundation
import TeleVaultCore

/// App-wide state for sample v1: local index + transfer queue.
/// Sample data is clearly labelled DEMO in the UI. Phase 2 replaces
/// the sample index with the real manifest from Telegram (TDLib).
@MainActor
final class AppState: ObservableObject {
    @Published var index: DriveIndex
    @Published var transfers: TransferQueue
    @Published var lastError: String?

    init() {
        index = SampleData.makeIndex()
        transfers = SampleData.makeTransfers()
    }

    var totalSizeText: String { ByteFormat.string(index.totalSizeBytes) }

    func addFolder(name: String, parentID: UUID?) {
        do { try index.addFolder(name: name, parentID: parentID) }
        catch { lastError = "\(error)" }
    }

    func rename(_ item: DriveItem, to name: String) {
        do { try index.rename(item.id, to: name) }
        catch { lastError = "\(error)" }
    }

    func delete(_ item: DriveItem) {
        do { _ = try index.delete(item.id) }
        catch { lastError = "\(error)" }
    }

    /// Document-picker import (sample): the file joins the upload
    /// queue and the index. No bytes leave the phone in v1 —
    /// Phase 2 uploads the parts to the private channel via TDLib.
    func importPickedFile(name: String, sizeBytes: Int64, parentID: UUID?) {
        let planner = ChunkPlanner()
        let item = DriveItem(
            name: name, kind: .file, parentID: parentID, sizeBytes: sizeBytes,
            parts: planner.partRefs(fileSize: sizeBytes)
        )
        do {
            let added = try index.add(item)
            transfers.enqueue(TransferTask(
                itemID: added.id, fileName: name,
                direction: .upload, totalBytes: sizeBytes
            ))
        } catch {
            lastError = "\(error)"
        }
    }
}

enum SampleData {
    static func makeIndex() -> DriveIndex {
        var index = DriveIndex()
        let planner = ChunkPlanner()
        // DEMO items only — not real Telegram files.
        let weddings = try? index.addFolder(name: "Weddings (Demo)")
        let documents = try? index.addFolder(name: "Documents (Demo)")
        _ = try? index.add(DriveItem(
            name: "sample-highlight.mp4", kind: .file, parentID: weddings?.id,
            sizeBytes: 4_200_000_000, mimeType: "video/mp4",
            parts: planner.partRefs(fileSize: 4_200_000_000)))
        _ = try? index.add(DriveItem(
            name: "sample-photo.jpg", kind: .file, parentID: weddings?.id,
            sizeBytes: 8_400_000, mimeType: "image/jpeg",
            parts: planner.partRefs(fileSize: 8_400_000)))
        _ = try? index.add(DriveItem(
            name: "sample-notes.pdf", kind: .file, parentID: documents?.id,
            sizeBytes: 1_200_000, mimeType: "application/pdf",
            parts: planner.partRefs(fileSize: 1_200_000)))
        _ = try? index.add(DriveItem(
            name: "readme-demo.txt", kind: .file,
            sizeBytes: 2_048, mimeType: "text/plain",
            parts: planner.partRefs(fileSize: 2_048)))
        return index
    }

    static func makeTransfers() -> TransferQueue {
        var queue = TransferQueue()
        queue.enqueue(TransferTask(
            fileName: "sample-highlight.mp4", direction: .upload,
            totalBytes: 4_200_000_000, transferredBytes: 0, state: .queued))
        return queue
    }
}
