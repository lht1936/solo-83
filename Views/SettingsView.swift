import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var screenshotManager: ScreenshotManager
    @AppStorage("autoOCR") private var autoOCR = true
    @AppStorage("autoCategorize") private var autoCategorize = true
    @AppStorage("thumbnailCache") private var thumbnailCache = true
    @State private var selectedFolder: URL?
    
    var body: some View {
        TabView {
            generalSettings
                .tabItem {
                    Label("通用", systemImage: "gear")
                }
            
            aboutSettings
                .tabItem {
                    Label("关于", systemImage: "info.circle")
                }
        }
        .frame(width: 450, height: 350)
        .padding()
    }
    
    private var generalSettings: some View {
        Form {
            Section("监视设置") {
                HStack {
                    Text("截图文件夹")
                    Spacer()
                    Text(selectedFolder?.path ?? screenshotManager.defaultScreenshotsFolder.path)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Button("选择...") {
                        chooseFolder()
                    }
                }
            }
            
            Section("处理设置") {
                Toggle("自动 OCR 识别", isOn: $autoOCR)
                Toggle("自动分类", isOn: $autoCategorize)
                Toggle("缩略图缓存", isOn: $thumbnailCache)
            }
            
            Section("数据管理") {
                HStack {
                    Text("已缓存截图数")
                    Spacer()
                    Text("\(screenshotManager.screenshots.count)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Button("清除缓存") {
                        clearCache()
                    }
                    .foregroundColor(.red)
                    
                    Spacer()
                    
                    Button("重新扫描") {
                        screenshotManager.scanFolder()
                    }
                }
            }
        }
    }
    
    private var aboutSettings: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 64))
                .foregroundColor(.accentColor)
            
            Text("截图整理工具")
                .font(.title)
                .fontWeight(.semibold)
            
            Text("版本 1.0")
                .foregroundColor(.secondary)
            
            Text("自动整理 macOS 截图，OCR 文字识别，智能分类，快速搜索")
                .font(.callout)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Link("查看源码", destination: URL(string: "https://github.com")!)
                .font(.callout)
        }
        .padding()
    }
    
    private func chooseFolder() {
        let openPanel = NSOpenPanel()
        openPanel.canChooseFiles = false
        openPanel.canChooseDirectories = true
        openPanel.canCreateDirectories = true
        openPanel.title = "选择截图文件夹"
        
        if openPanel.runModal() == .OK {
            selectedFolder = openPanel.url
        }
    }
    
    private func clearCache() {
        let alert = NSAlert()
        alert.messageText = "确认清除缓存？"
        alert.informativeText = "这将清除所有截图的 OCR 和分类数据。"
        alert.addButton(withTitle: "确定")
        alert.addButton(withTitle: "取消")
        alert.alertStyle = .warning
        
        if alert.runModal() == .alertFirstButtonReturn {
            screenshotManager.screenshots.removeAll()
            screenshotManager.save()
        }
    }
}
