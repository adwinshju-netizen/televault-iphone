import XCTest
@testable import TeleVaultCore

final class ChunkPlannerTests: XCTestCase {
    let planner = ChunkPlanner() // 1.9 GB parts

    func testSmallFileIsOnePart() {
        let chunks = planner.plan(fileSize: 500_000_000)
        XCTAssertEqual(chunks.count, 1)
        XCTAssertEqual(chunks[0].byteCount, 500_000_000)
        XCTAssertFalse(planner.needsSplit(fileSize: 500_000_000))
    }

    func testExactlyAtLimitIsOnePart() {
        XCTAssertEqual(planner.partCount(fileSize: 1_900_000_000), 1)
        XCTAssertFalse(planner.needsSplit(fileSize: 1_900_000_000))
    }

    func testFourGBSplitsIntoThreeParts() {
        let size: Int64 = 4_000_000_000
        let chunks = planner.plan(fileSize: size)
        XCTAssertEqual(chunks.count, 3)
        XCTAssertEqual(chunks.map(\.byteCount), [1_900_000_000, 1_900_000_000, 200_000_000])
        XCTAssertEqual(chunks.map(\.offset), [0, 1_900_000_000, 3_800_000_000])
        XCTAssertEqual(chunks.reduce(0) { $0 + $1.byteCount }, size)
        XCTAssertTrue(planner.needsSplit(fileSize: size))
    }

    func testEmptyFileIsOneZeroBytePart() {
        let chunks = planner.plan(fileSize: 0)
        XCTAssertEqual(chunks.count, 1)
        XCTAssertEqual(chunks[0].byteCount, 0)
    }

    func testPartRefsHaveNoMessageIDsYet() {
        let refs = planner.partRefs(fileSize: 4_000_000_000)
        XCTAssertEqual(refs.count, 3)
        XCTAssertTrue(refs.allSatisfy { $0.messageID == nil && $0.channelID == nil })
    }
}

final class DriveIndexTests: XCTestCase {
    func testAddListSearchRename() throws {
        var index = DriveIndex()
        let folder = try index.addFolder(name: "Weddings")
        let file = try index.add(DriveItem(name: "clip.mp4", kind: .file,
                                           parentID: folder.id, sizeBytes: 123))
        try index.add(DriveItem(name: "notes.txt", kind: .file, sizeBytes: 10))

        XCTAssertEqual(index.children(of: nil).map(\.name), ["Weddings", "notes.txt"])
        XCTAssertEqual(index.children(of: folder.id).map(\.name), ["clip.mp4"])
        XCTAssertEqual(index.search("CLIP").map(\.id), [file.id])
        XCTAssertEqual(index.pathNames(for: file.id), ["Weddings", "clip.mp4"])
        XCTAssertEqual(index.totalSizeBytes, 133)

        try index.rename(file.id, to: "final.mp4")
        XCTAssertEqual(index.item(file.id)?.name, "final.mp4")
    }

    func testDuplicateNameRejected() throws {
        var index = DriveIndex()
        try index.addFolder(name: "Photos")
        XCTAssertThrowsError(try index.addFolder(name: "photos")) { error in
            XCTAssertEqual(error as? DriveIndexError, .duplicateNameInFolder("photos"))
        }
    }

    func testMoveAndCycleProtection() throws {
        var index = DriveIndex()
        let a = try index.addFolder(name: "A")
        let b = try index.addFolder(name: "B", parentID: a.id)
        let file = try index.add(DriveItem(name: "x.pdf", kind: .file))

        try index.move(file.id, to: b.id)
        XCTAssertEqual(index.item(file.id)?.parentID, b.id)
        XCTAssertThrowsError(try index.move(a.id, to: b.id)) { error in
            XCTAssertEqual(error as? DriveIndexError, .cannotMoveIntoSelfOrDescendant)
        }
        XCTAssertThrowsError(try index.move(file.id, to: file.id))
    }

    func testDeleteFolderRemovesChildren() throws {
        var index = DriveIndex()
        let folder = try index.addFolder(name: "Temp")
        try index.add(DriveItem(name: "a.bin", kind: .file, parentID: folder.id))
        try index.add(DriveItem(name: "keep.bin", kind: .file))

        let removed = try index.delete(folder.id)
        XCTAssertEqual(removed.count, 2)
        XCTAssertEqual(index.children(of: nil).map(\.name), ["keep.bin"])
    }

    func testAddIntoFileRejected() throws {
        var index = DriveIndex()
        let file = try index.add(DriveItem(name: "a.txt", kind: .file))
        XCTAssertThrowsError(try index.addFolder(name: "Nope", parentID: file.id)) { error in
            XCTAssertEqual(error as? DriveIndexError, .parentIsNotFolder)
        }
    }
}

final class ManifestTests: XCTestCase {
    func testRoundTrip() throws {
        var index = DriveIndex()
        let folder = try index.addFolder(name: "Docs")
        let parts = ChunkPlanner().partRefs(fileSize: 4_000_000_000)
        try index.add(DriveItem(name: "big.zip", kind: .file, parentID: folder.id,
                                sizeBytes: 4_000_000_000, parts: parts))

        let manifest = DriveManifest(index: index, channelID: nil)
        let data = try ManifestCodec.encode(manifest)
        let decoded = try ManifestCodec.decode(data)

        XCTAssertEqual(decoded.version, 1)
        XCTAssertNil(decoded.channelID)
        XCTAssertEqual(decoded.index.fileCount, 1)
        XCTAssertEqual(decoded.index.search("big").first?.parts.count, 3)
    }

    func testUnsupportedVersionRejected() throws {
        var manifest = DriveManifest(items: [])
        manifest.version = 99
        let data = try ManifestCodec.encode(manifest)
        XCTAssertThrowsError(try ManifestCodec.decode(data)) { error in
            XCTAssertEqual(error as? ManifestError, .unsupportedVersion(99))
        }
    }
}

final class TransferQueueTests: XCTestCase {
    func testProgressAndCompletion() {
        var queue = TransferQueue()
        let task = queue.enqueue(TransferTask(fileName: "a.mp4", direction: .upload, totalBytes: 1000))
        XCTAssertEqual(queue.nextQueued?.id, task.id)

        queue.start(task.id)
        queue.setProgress(task.id, transferredBytes: 250)
        XCTAssertEqual(queue.tasks[0].progress, 0.25, accuracy: 0.0001)
        XCTAssertEqual(queue.tasks[0].state, .active)

        queue.setProgress(task.id, transferredBytes: 5000) // clamped
        XCTAssertEqual(queue.tasks[0].state, .completed)
        XCTAssertEqual(queue.tasks[0].progress, 1)
        XCTAssertEqual(queue.tasks[0].transferredBytes, 1000)
    }

    func testPauseFailRetryCancel() {
        var queue = TransferQueue()
        let task = queue.enqueue(TransferTask(fileName: "b.zip", direction: .download, totalBytes: 100))
        queue.start(task.id)
        queue.pause(task.id)
        XCTAssertEqual(queue.tasks[0].state, .paused)

        queue.retry(task.id)
        XCTAssertEqual(queue.tasks[0].state, .queued)

        queue.start(task.id)
        queue.fail(task.id, message: "network")
        XCTAssertEqual(queue.tasks[0].state, .failed)
        XCTAssertEqual(queue.tasks[0].errorMessage, "network")

        queue.retry(task.id)
        queue.cancel(task.id)
        XCTAssertEqual(queue.tasks[0].state, .cancelled)
        queue.removeFinished()
        XCTAssertTrue(queue.tasks.isEmpty)
    }
}
