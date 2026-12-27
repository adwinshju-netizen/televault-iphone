import SwiftUI

@main
struct TeleVaultApp: App {
    @StateObject private var state = AppState()
    @AppStorage("hasOnboarded") private var hasOnboarded = false

    var body: some Scene {
        WindowGroup {
            Group {
                if hasOnboarded {
                    ContentView()
                } else {
                    OnboardingView(
                        onFinish: { hasOnboarded = true },
                        onSkipDemo: { hasOnboarded = true }
                    )
                }
            }
            .environmentObject(state)
            .preferredColorScheme(.dark)
            .tint(Theme.accent)
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            FilesView()
                .tabItem { Label("Files", systemImage: "folder.fill") }
            TransfersView()
                .tabItem { Label("Transfers", systemImage: "arrow.up.arrow.down") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
    }
}
