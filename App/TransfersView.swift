import SwiftUI
import TeleVaultCore

struct TransfersView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                if state.transfers.tasks.isEmpty {
                    ContentUnavailableView(
                        "No transfers",
                        systemImage: "arrow.up.arrow.down",
                        description: Text("Uploads and downloads will appear here.")
                    )
                } else {
                    List {
                        Section {
                            ForEach(state.transfers.tasks) { task in
                                taskRow(task)
                            }
                        } footer: {
                            Text("Sample v1: queue UI only. Real upload/download "
                                 + "starts in Phase 2 (TDLib).")
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Transfers")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear finished") { state.transfers.removeFinished() }
                        .foregroundStyle(Theme.accent)
                }
            }
        }
    }

    private func taskRow(_ task: TransferTask) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: task.direction == .upload
                      ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                    .foregroundStyle(Theme.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.fileName)
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Text("\(ByteFormat.string(task.transferredBytes)) of "
                         + "\(ByteFormat.string(task.totalBytes)) · \(task.state.rawValue)")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                controls(task)
            }
            ProgressView(value: task.progress)
                .tint(task.state == .failed ? Theme.danger : Theme.accent)
            if let error = task.errorMessage {
                Text(error).font(.caption).foregroundStyle(Theme.danger)
            }
        }
        .padding(.vertical, 6)
        .listRowBackground(Theme.background)
    }

    @ViewBuilder
    private func controls(_ task: TransferTask) -> some View {
        switch task.state {
        case .queued, .paused, .failed:
            Button { state.transfers.retry(task.id); state.transfers.start(task.id) } label: {
                Image(systemName: "play.circle")
            }
            .foregroundStyle(Theme.accent)
        case .active:
            Button { state.transfers.pause(task.id) } label: {
                Image(systemName: "pause.circle")
            }
            .foregroundStyle(Theme.accent)
        case .completed:
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.success)
        case .cancelled:
            Image(systemName: "xmark.circle").foregroundStyle(Theme.textSecondary)
        }
    }
}
