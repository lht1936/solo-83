// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ScreenshotOrganizer",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "ScreenshotOrganizer",
            targets: ["ScreenshotOrganizer"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "ScreenshotOrganizer",
            path: ".",
            sources: [
                "ScreenshotOrganizerApp.swift",
                "Models/AppState.swift",
                "Models/ScreenshotItem.swift",
                "Services/FolderMonitor.swift",
                "Services/OCRManager.swift",
                "Services/MetadataExtractor.swift",
                "Services/ScreenshotManager.swift",
                "Services/ScreenshotStorage.swift",
                "Services/ExportManager.swift",
                "Views/ContentView.swift",
                "Views/ScreenshotListView.swift",
                "Views/DetailView.swift",
                "Views/ExportSheet.swift",
                "Views/SettingsView.swift"
            ]
        )
    ]
)
