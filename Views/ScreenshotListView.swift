import SwiftUI

struct ScreenshotListView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var screenshotManager: ScreenshotManager
    @Binding var selectedScreenshot: ScreenshotItem?
    
    var filteredScreenshots: [ScreenshotItem] {
        screenshotManager.filteredScreenshots(
            searchText: appState.searchText,
            category: appState.selectedCategory,
            dateRange: appState.selectedDateRange
        )
    }
    
    var body: some View {
        List(selection: $selectedScreenshot) {
            if filteredScreenshots.isEmpty {
                ContentUnavailableView(
                    "没有截图",
                    systemImage: "photo.on.rectangle",
                    description: Text("截图会自动从桌面文件夹加载")
                )
            } else {
                ForEach(filteredScreenshots) { screenshot in
                    ScreenshotListItem(screenshot: screenshot, isSelected: isSelected(screenshot.id))
                        .tag(screenshot)
                        .contentShape(Rectangle())
                        .onTapGesture(count: 2) {
                            NSWorkspace.shared.open(screenshot.url)
                        }
                        .onTapGesture {
                            handleSelection(screenshot)
                        }
                        .contextMenu {
                            ContextMenuItems(screenshot: screenshot)
                        }
                }
            }
        }
        .listStyle(.plain)
        .navigationSubtitle("\(filteredScreenshots.count) 张截图")
    }
    
    private func isSelected(_ id: ScreenshotItem.ID) -> Bool {
        appState.selectedScreenshots.contains(id)
    }
    
    private func handleSelection(_ screenshot: ScreenshotItem) {
        if NSEvent.modifierFlags.contains(.command) {
            if appState.selectedScreenshots.contains(screenshot.id) {
                appState.selectedScreenshots.remove(screenshot.id)
            } else {
                appState.selectedScreenshots.insert(screenshot.id)
            }
        } else {
            appState.selectedScreenshots = [screenshot.id]
            selectedScreenshot = screenshot
        }
    }
}

struct ScreenshotListItem: View {
    let screenshot: ScreenshotItem
    let isSelected: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if let thumbnailData = screenshot.thumbnail,
               let nsImage = NSImage(data: thumbnailData) {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 60)
                    .clipped()
                    .cornerRadius(4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
                    )
            } else {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 80, height: 60)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(screenshot.fileName)
                    .font(.subheadline)
                    .lineLimit(1)
                    .truncationMode(.middle)
                
                HStack(spacing: 6) {
                    Image(systemName: screenshot.category.icon)
                        .foregroundColor(screenshot.category.color)
                        .font(.caption)
                    
                    Text(screenshot.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Text(formattedDate(screenshot.creationDate))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                if let text = screenshot.ocrText, !text.isEmpty {
                    Text(text)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.accentColor)
            }
        }
        .padding(.vertical, 4)
        .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
        .cornerRadius(4)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
}

struct ContextMenuItems: View {
    @EnvironmentObject var screenshotManager: ScreenshotManager
    let screenshot: ScreenshotItem
    
    var body: some View {
        Button("在访达中显示") {
            NSWorkspace.shared.activateFileViewerSelecting([screenshot.url])
        }
        
        Button("打开") {
            NSWorkspace.shared.open(screenshot.url)
        }
        
        Divider()
        
        Menu("分类") {
            ForEach(ScreenshotCategory.allCases) { category in
                Button(category.rawValue) {
                    screenshotManager.updateCategory(category, for: screenshot.id)
                }
            }
        }
        
        Divider()
        
        Button("删除", role: .destructive) {
            screenshotManager.delete(screenshotId: screenshot.id)
        }
    }
}
