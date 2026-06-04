# 截图整理工具 (Screenshot Organizer)

一个基于 SwiftUI 的 macOS 截图整理工具，支持自动监听截图文件夹、OCR 文字识别、智能分类和全文搜索。

## 功能特性

- 🔍 **自动监听**：实时监控桌面截图文件夹变化
- 📝 **OCR 识别**：使用 Apple Vision 框架识别截图中的文字（支持中英文）
- 🏷️ **智能分类**：根据 OCR 内容和来源应用自动分类
- 🔎 **全文搜索**：支持按文件名、OCR 文本、关键词、来源应用搜索
- 📊 **时间筛选**：按今天、本周、本月、全部时间筛选
- 📁 **批量导出**：支持导出单独文件或 OCR 文本
- 🖼️ **缩略图预览**：快速浏览截图内容
- 💾 **数据持久化**：自动保存元数据到本地

## 项目结构

```
.
├── ScreenshotOrganizerApp.swift    # 应用入口
├── Package.swift                   # Swift Package 配置
├── Models/
│   ├── AppState.swift             # 应用状态管理
│   └── ScreenshotItem.swift       # 截图数据模型
├── Services/
│   ├── FolderMonitor.swift        # 文件夹监听
│   ├── OCRManager.swift           # OCR 文字识别
│   ├── MetadataExtractor.swift    # 元数据提取
│   ├── ScreenshotManager.swift    # 截图管理器
│   ├── ScreenshotStorage.swift    # 数据持久化
│   └── ExportManager.swift        # 导出管理
└── Views/
    ├── ContentView.swift          # 主界面
    ├── ScreenshotListView.swift   # 截图列表
    ├── DetailView.swift           # 详情视图
    ├── ExportSheet.swift          # 导出面板
    └── SettingsView.swift         # 设置界面
```

## 系统要求

- macOS 13.0+
- Swift 5.9+
- Xcode 15.0+

## 构建运行

### 方法一：使用 Swift Package Manager

```bash
# 进入项目目录
cd /path/to/solo-83

# 构建项目
swift build

# 运行项目
swift run
```

### 方法二：使用 Xcode

```bash
# 生成 Xcode 项目
swift package generate-xcodeproj

# 打开 Xcode 项目
open ScreenshotOrganizer.xcodeproj
```

然后在 Xcode 中按 `Cmd+R` 运行。

## 使用说明

1. **启动应用**：应用启动后会自动扫描桌面上的截图
2. **查看截图**：左侧边栏选择分类或时间范围，中间列表查看截图
3. **查看详情**：点击截图在右侧查看大图、OCR 文本和详细信息
4. **搜索截图**：在侧边栏搜索框输入关键词搜索
5. **修改分类**：在详情视图或右键菜单中修改截图分类
6. **批量导出**：按住 Command 多选截图，点击工具栏的"导出选中"
7. **打开文件**：双击截图或右键选择"在访达中显示"

## 支持的分类

- 📁 未分类
- 💼 工作
- 👤 个人
- 💻 代码
- 📄 文档
- 💬 聊天
- 🎨 设计

## 技术栈

- **SwiftUI** - 现代声明式 UI 框架
- **Vision** - Apple 官方 OCR 文字识别
- **Combine** - 响应式编程框架
- **File Coordination** - 文件系统监听
- **CoreServices** - 元数据提取

## 注意事项

- 应用默认监听桌面文件夹，可在设置中修改
- OCR 识别需要联网吗？不，Vision 框架是本地处理
- 首次启动时会扫描所有现有截图，可能需要一些时间
- 截图文件删除后会自动从列表中移除
