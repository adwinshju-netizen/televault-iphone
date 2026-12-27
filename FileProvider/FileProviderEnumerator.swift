import FileProvider
import Foundation

// PHASE 2 SKELETON: enumerates nothing yet. Phase 2 reads the
// manifest from the App Group container and reports children of
// `containerIdentifier`, using the manifest's generatedAt (or a
// revision counter) as the sync anchor.
final class FileProviderEnumerator: NSObject, NSFileProviderEnumerator {
    let containerIdentifier: NSFileProviderItemIdentifier

    init(containerIdentifier: NSFileProviderItemIdentifier) {
        self.containerIdentifier = containerIdentifier
    }

    func invalidate() {}

    func enumerateItems(for observer: NSFileProviderEnumerationObserver,
                        startingAt page: NSFileProviderPage) {
        // Phase 2: observer.didEnumerate([...children...])
        observer.finishEnumerating(upTo: nil)
    }

    func enumerateChanges(for observer: NSFileProviderChangeObserver,
                          from syncAnchor: NSFileProviderSyncAnchor) {
        // Phase 2: diff manifest revisions, report updated/deleted IDs.
        observer.finishEnumeratingChanges(upTo: syncAnchor, moreComing: false)
    }

    func currentSyncAnchor(completionHandler: @escaping (NSFileProviderSyncAnchor?) -> Void) {
        completionHandler(NSFileProviderSyncAnchor(Data([1])))
    }
}
