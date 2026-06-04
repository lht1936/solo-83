import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var screenshotManager: ScreenshotManager
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    @State private var selectedScreenshot: ScreenshotItem?
    @State private var showingExportPanel = false
    @State private var exportFormat: ExportFormat = .individual
    
    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 200, ideal: 250, max: 300)
        } content: {
            ScreenshotListView(selectedScreenshot: $selectedScreenshot)
                .navigationSplitViewColumnWidth(min: 300, ideal: 400, max: 500)
        } detail: {
            DetailView(screenshot: selectedScreenshot)
        }
        .navigationTitle("截图整理工具")
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(action: {
                    screenshotManager.scanFolder()
                }) {
                    Label("刷新", systemImage: "arrow.clockwise")
                }
                .disabled(screenshotManager.isProcessing)
                
                Button(action: {
                    showingExportPanel = true
                }) {
                    Label("导出选中", systemImage: "square.and.arrow.up")
                }
                .disabled(appState.selectedScreenshots.isEmpty)
                
                if screenshotManager.isProcessing {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .scaleEffect(0.6)
                }
            }
        }
        .sheet(isPresented: $showingExportPanel) {
            ExportSheet(
                isPresented: $showingExportPanel,
                exportFormat: $exportFormat,
                selectedCount: appState.selectedScreenshots.count
            ) {
                exportSelected()
            }
        }
    }
    
    private func exportSelected() {
        let selected = screenshotManager.screenshots.filter {
            appState.selectedScreenshots.contains($0.id)
        }
        
        guard let destination = ExportManager.shared.showSavePanel() else { return }
        
        Task {
            do {
                let exportedURL = try await ExportManager.shared.exportScreenshots(
                    selected,
                    to: destination,
                    as: exportFormat
                )
                NSWorkspace.shared.open(exportedURL)
            } catch {
                print("Export failed: \(error)")
            }
        }
        
        showingExportPanel = false
    }
}

struct SidebarView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var screenshotManager: ScreenshotManager
    
    var body: some View {
        List(selection: $appState.selectedCategory) {
            Section("时间范围") {
                ForEach(DateRange.allCases) { range in
                    Button(action: {
                        appState.selectedDateRange = range
                    }) {
                        Label(range.rawValue, systemImage: iconForDateRange(range))
                            .foregroundColor(appState.selectedDateRange == range ? .accentColor : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Section("分类") {
                Button(action: {
                    appState.selectedCategory = nil
                }) {
                    Label("全部", systemImage: "tray.full")
                        .foregroundColor(appState.selectedCategory == nil ? .accentColor : .primary)
                }
                .buttonStyle(.plain)
                
                ForEach(ScreenshotCategory.allCases) { category in
                    Button(action: {
                        appState.selectedCategory = category
                    }) {
                        Label(category.rawValue, systemImage: category.icon)
                            .foregroundColor(appState.selectedCategory == category ? category.color : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Section("统计") {
                VStack(alignment: .leading, spacing: 8) {
                    StatRow(title: "总截图数", value: "\(screenshotManager.screenshots.count)")
                    StatRow(title: "已分类", value: "\(screenshotManager.screenshots.filter { $0.category != .uncategorized }.count)")
                    StatRow(title: "已选中", value: "\(appState.selectedScreenshots.count)")
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.sidebar)
        .searchable(text: $appState.searchText, placement: .sidebar, prompt: "搜索截图...")
    }
    
    private func iconForDateRange(_ range: DateRange) -> String {
        switch range {
        case .today: return "sun.max"
        case .week: return "calendar"
        case .month: return "calendar.circle"
        case .all: return "tray.full"
        }
    }
}

struct StatRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
        }
    }
}
