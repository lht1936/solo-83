import SwiftUI

struct DetailView: View {
    let screenshot: ScreenshotItem?
    @EnvironmentObject var screenshotManager: ScreenshotManager
    @State private var isHovered = false
    
    var body: some View {
        Group {
            if let screenshot = screenshot {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        imagePreview(for: screenshot)
                        
                        screenshotInfo(for: screenshot)
                        
                        ocrTextView(for: screenshot)
                    }
                    .padding()
                }
            } else {
                ContentUnavailableView(
                    "选择截图",
                    systemImage: "photo",
                    description: Text("从列表中选择一张截图查看详情")
                )
            }
        }
    }
    
    @ViewBuilder
    private func imagePreview(for screenshot: ScreenshotItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("预览")
                .font(.headline)
            
            if let nsImage = NSImage(contentsOf: screenshot.url) {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .cornerRadius(8)
                    .shadow(radius: 4)
                    .onTapGesture(count: 2) {
                        NSWorkspace.shared.open(screenshot.url)
                    }
                    .onHover { hovering in
                        isHovered = hovering
                    }
                    .overlay(
                        isHovered ?
                            VStack {
                                Spacer()
                                HStack {
                                    Spacer()
                                    Button("在访达中显示") {
                                        NSWorkspace.shared.activateFileViewerSelecting([screenshot.url])
                                    }
                                    .buttonStyle(.borderedProminent)
                                    Spacer()
                                }
                                .padding(.bottom, 8)
                            }
                            .background(Color.black.opacity(0.3))
                            .cornerRadius(8)
                            : nil
                    )
            }
        }
    }
    
    @ViewBuilder
    private func screenshotInfo(for screenshot: ScreenshotItem) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("信息")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                InfoRow(label: "文件名", value: screenshot.fileName)
                InfoRow(label: "创建日期", value: formattedDate(screenshot.creationDate))
                InfoRow(label: "文件大小", value: formattedFileSize(screenshot.fileSize))
                InfoRow(label: "来源应用", value: screenshot.sourceApplication ?? "未知")
                
                HStack {
                    Text("分类")
                        .foregroundColor(.secondary)
                        .frame(width: 80, alignment: .trailing)
                    
                    Menu {
                        ForEach(ScreenshotCategory.allCases) { category in
                            Button(category.rawValue) {
                                screenshotManager.updateCategory(category, for: screenshot.id)
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: screenshot.category.icon)
                                .foregroundColor(screenshot.category.color)
                            Text(screenshot.category.rawValue)
                        }
                        .padding(6)
                        .background(screenshot.category.color.opacity(0.1))
                        .cornerRadius(6)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                }
                
                if !screenshot.keywords.isEmpty {
                    HStack(alignment: .top) {
                        Text("关键词")
                            .foregroundColor(.secondary)
                            .frame(width: 80, alignment: .trailing)
                        
                        FlowLayout(spacing: 6) {
                            ForEach(screenshot.keywords, id: \.self) { keyword in
                                Text(keyword)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .cornerRadius(4)
                            }
                        }
                    }
                }
            }
            .padding()
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(8)
        }
    }
    
    @ViewBuilder
    private func ocrTextView(for screenshot: ScreenshotItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("OCR 文本")
                .font(.headline)
            
            if let ocrText = screenshot.ocrText, !ocrText.isEmpty {
                TextEditor(text: .constant(ocrText))
                    .font(.system(.body, design: .monospaced))
                    .frame(minHeight: 150)
                    .padding(8)
                    .background(Color.secondary.opacity(0.05))
                    .cornerRadius(8)
                    .scrollContentBackground(.hidden)
            } else {
                Text("未识别到文本")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
                    .background(Color.secondary.opacity(0.05))
                    .cornerRadius(8)
            }
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .medium
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    private func formattedFileSize(_ size: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .trailing)
            
            Text(value)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var height: CGFloat = 0
        for row in rows {
            height += row.height + spacing
        }
        return CGSize(width: proposal.width ?? 0, height: max(0, height - spacing))
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            for item in row.items {
                item.view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(item.size))
                x += item.size.width + spacing
            }
            y += row.height + spacing
        }
    }
    
    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var currentRow: Row = Row()
        let maxWidth = proposal.width ?? .infinity
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentRow.width + size.width + spacing > maxWidth && !currentRow.items.isEmpty {
                rows.append(currentRow)
                currentRow = Row()
            }
            
            currentRow.items.append((view: subview, size: size))
            currentRow.width += size.width + spacing
            currentRow.height = max(currentRow.height, size.height)
        }
        
        if !currentRow.items.isEmpty {
            rows.append(currentRow)
        }
        
        return rows
    }
    
    private struct Row {
        var items: [(view: Subviews.Element, size: CGSize)] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }
}
