import SwiftUI

@main
struct ScreenshotOrganizerApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var screenshotManager = ScreenshotManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(screenshotManager)
                .onAppear {
                    screenshotManager.startMonitoring()
                }
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        
        Settings {
            SettingsView()
                .environmentObject(appState)
                .environmentObject(screenshotManager)
        }
    }
}
