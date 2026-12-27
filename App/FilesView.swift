import SwiftUI
import TeleVaultCore

struct FilesView: View {
    @EnvironmentObject private var state: AppState
    @State private var searchText = ""
    @State private var showingPicker = false
    @State private var showingNewFolder = false
    @State private var newFolderName = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                List {
                    storageCard
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                    Section {
                        ForEach(displayedItems) { item in
                            row(for: item)
                        }
                    } header: {
                        Text(searchText.isEmpty ? "My Drive (Demo data)" : "Search results")
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .searchable(text: $searchText, prompt: "Search files")
            }
            .navigationTitle("TeleVault")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showingPicker = true
                        } label: { Label("Upload file", systemImage: "arrow.up.doc") }
                        Button {
                            showingNewFolder = true
                        } label: { Label("New folder", systemImage: "folder.badge.plus") }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Theme.accent)
                    }
                }
            }
            .sheet(isPresented: $showingPicker) {
                DocumentPicker { name, size in
                    state.importPickedFile(name: name, sizeBytes: size, parentID: nil)
                }
            }
            .alert("New folder", isPresented: $showingNewFolder) {
                TextField("Folder name", text: $newFolderName)
                Button("Create") {
                    state.addFolder(name: newFolderName, parentID: nil)
                    newFolderName = ""
                }
                Button("Cancel", role: .cancel) { newFolderName = "" }
            }
        }
    }

    private var displayedItems: [DriveItem] {
        searchText.isEmpty
            ? state.index.children(of: nil)
            : state.index.search(searchText)
    }

    private var storageCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Telegram drive", systemImage: "externaldrive.fill")
                    .font(.headline).foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("DEMO")
                    .font(.caption.bold()).foregroundStyle(Theme.warning)
            }
            Text("\(state.totalSizeText) in \(state.index.fileCount) files · "
                 + "\(state.index.folderCount) folders")
                .font(.subheadline).foregroundStyle(Theme.textSecondary)
            Text("Files will live in a private Telegram channel (Phase 2). "
                 + "No fixed quota is promised by Telegram.")
                .font(.caption).foregroundStyle(Theme.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    @ViewBuilder
    private func row(for item: DriveItem) -> some View {
        if item.isFolder {
            NavigationLink {
                FolderView(folder: item)
            } label: {
                itemLabel(item)
            }
            .listRowBackground(Theme.background)
            .swipeActions { deleteButton(item) }
        } else {
            itemLabel(item)
                .listRowBackground(Theme.background)
                .swipeActions { deleteButton(item) }
        }
    }

    private func deleteButton(_ item: DriveItem) -> some View {
        Button(role: .destructive) {
            state.delete(item)
        } label: { Label("Delete", systemImage: "trash") }
    }

    private func itemLabel(_ item: DriveItem) -> some View {
        HStack(spacing: 12) {
            Image(systemName: iconName(for: item))
                .font(.title3)
                .foregroundStyle(item.isFolder ? Theme.accent : Theme.textSecondary)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Text(subtitle(for: item))
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func subtitle(for item: DriveItem) -> String {
        if item.isFolder {
            let count = state.index.children(of: item.id).count
            return "\(count) item\(count == 1 ? "" : "s")"
        }
        let parts = item.parts.count
        let partText = parts > 1 ? " · \(parts) parts" : ""
        return ByteFormat.string(item.sizeBytes) + partText
    }

    private func iconName(for item: DriveItem) -> String {
        if item.isFolder { return "folder.fill" }
        switch item.fileExtension {
        case "mp4", "mov", "mkv": return "film.fill"
        case "jpg", "jpeg", "png", "heic": return "photo.fill"
        case "pdf": return "doc.richtext.fill"
        case "zip", "rar", "7z": return "archivebox.fill"
        case "mp3", "m4a", "wav": return "music.note"
        default: return "doc.fill"
        }
    }
}

struct FolderView: View {
    @EnvironmentObject private var state: AppState
    let folder: DriveItem

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            List(state.index.children(of: folder.id)) { item in
                HStack(spacing: 12) {
                    Image(systemName: item.isFolder ? "folder.fill" : "doc.fill")
                        .foregroundStyle(item.isFolder ? Theme.accent : Theme.textSecondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name).foregroundStyle(Theme.textPrimary)
                        if !item.isFolder {
                            Text(ByteFormat.string(item.sizeBytes)
                                 + (item.parts.count > 1 ? " · \(item.parts.count) parts" : ""))
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
                .listRowBackground(Theme.background)
                .swipeActions {
                    Button(role: .destructive) { state.delete(item) } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(folder.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
