import SwiftUI
import UniformTypeIdentifiers

/// Picks a file from the iPhone Files app for the upload queue.
/// Sample v1 reads only name + size. Phase 2 copies the bytes and
/// uploads them in 1.9 GB parts via TDLib.
struct DocumentPicker: UIViewControllerRepresentable {
    var onPick: (_ name: String, _ sizeBytes: Int64) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ controller: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (String, Int64) -> Void
        init(onPick: @escaping (String, Int64) -> Void) { self.onPick = onPick }

        func documentPicker(_ controller: UIDocumentPickerViewController,
                            didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
            onPick(url.lastPathComponent, Int64(size))
        }
    }
}
