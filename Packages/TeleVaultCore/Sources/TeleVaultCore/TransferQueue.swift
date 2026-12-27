import Foundation

public enum TransferDirection: String, Codable, Sendable {
    case upload
    case download
}

public enum TransferState: String, Codable, Sendable {
    case queued
    case active
    case paused
    case failed
    case completed
    case cancelled
}

public struct TransferTask: Codable, Equatable, Sendable, Identifiable {
    public var id: UUID
    public var itemID: UUID?
    public var fileName: String
    public var direction: TransferDirection
    public var totalBytes: Int64
    public var transferredBytes: Int64
    public var state: TransferState
    public var errorMessage: String?
    public var createdAt: Date

    public init(id: UUID = UUID(), itemID: UUID? = nil, fileName: String,
                direction: TransferDirection, totalBytes: Int64,
                transferredBytes: Int64 = 0, state: TransferState = .queued,
                errorMessage: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.itemID = itemID
        self.fileName = fileName
        self.direction = direction
        self.totalBytes = max(0, totalBytes)
        self.transferredBytes = min(max(0, transferredBytes), max(0, totalBytes))
        self.state = state
        self.errorMessage = errorMessage
        self.createdAt = createdAt
    }

    /// 0.0 ... 1.0. A zero-byte file counts as done once active.
    public var progress: Double {
        if state == .completed { return 1 }
        guard totalBytes > 0 else { return state == .active ? 1 : 0 }
        return min(1, max(0, Double(transferredBytes) / Double(totalBytes)))
    }

    public var isFinished: Bool {
        state == .completed || state == .cancelled
    }
}

/// Ordered transfer queue model. Phase 2 drives real TDLib transfers
/// through this same state machine; sample v1 only shows the UI.
public struct TransferQueue: Codable, Equatable, Sendable {
    public private(set) var tasks: [TransferTask]

    public init(tasks: [TransferTask] = []) {
        self.tasks = tasks.sorted { $0.createdAt < $1.createdAt }
    }

    public var activeTasks: [TransferTask] { tasks.filter { $0.state == .active } }
    public var pendingTasks: [TransferTask] { tasks.filter { $0.state == .queued || $0.state == .paused } }
    public var finishedTasks: [TransferTask] { tasks.filter(\.isFinished) }

    /// Next task a worker should start, oldest first.
    public var nextQueued: TransferTask? { tasks.first { $0.state == .queued } }

    @discardableResult
    public mutating func enqueue(_ task: TransferTask) -> TransferTask {
        tasks.append(task)
        tasks.sort { $0.createdAt < $1.createdAt }
        return task
    }

    public mutating func start(_ id: UUID) { update(id) { if $0.state == .queued || $0.state == .paused { $0.state = .active; $0.errorMessage = nil } } }
    public mutating func pause(_ id: UUID) { update(id) { if $0.state == .active || $0.state == .queued { $0.state = .paused } } }
    public mutating func cancel(_ id: UUID) { update(id) { if !$0.isFinished { $0.state = .cancelled } } }

    public mutating func fail(_ id: UUID, message: String) {
        update(id) {
            if !$0.isFinished {
                $0.state = .failed
                $0.errorMessage = message
            }
        }
    }

    /// Failed/paused/cancelled back to queued, progress kept for resume.
    public mutating func retry(_ id: UUID) {
        update(id) {
            if $0.state == .failed || $0.state == .paused || $0.state == .cancelled {
                $0.state = .queued
                $0.errorMessage = nil
            }
        }
    }

    /// Sets absolute progress (clamped). Reaching total completes it.
    public mutating func setProgress(_ id: UUID, transferredBytes: Int64) {
        update(id) {
            guard $0.state == .active || $0.state == .queued else { return }
            $0.transferredBytes = min(max(0, transferredBytes), $0.totalBytes)
            if $0.totalBytes == 0 || $0.transferredBytes >= $0.totalBytes {
                $0.transferredBytes = $0.totalBytes
                $0.state = .completed
            }
        }
    }

    public mutating func removeFinished() {
        tasks.removeAll(where: \.isFinished)
    }

    private mutating func update(_ id: UUID, _ mutate: (inout TransferTask) -> Void) {
        guard let i = tasks.firstIndex(where: { $0.id == id }) else { return }
        mutate(&tasks[i])
    }
}
