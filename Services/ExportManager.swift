import Foundation
import AppKit

class ExportManager {
    static let shared = ExportManager()
    
    private init() {}
    
    func exportScreenshots(_ screenshots: [ScreenshotItem], to destinationURL: URL, as format: ExportFormat) async throws -> URL {
        switch format {
        case .individual:
            return try await exportIndividual(screenshots: screenshots, to: destinationURL)
        case .ocrText:
            return try await exportOCRText(screenshots: screenshots, to: destinationURL)
        }
    }
    
    private func exportIndividual(screenshots: [ScreenshotItem], to destinationURL: URL) async throws -> URL {
        let fileManager = FileManager.default
        
        if !fileManager.fileExists(atPath: destinationURL.path) {
            try fileManager.createDirectory(at: destinationURL, withIntermediateDirectories: true)
        }
        
        for screenshot in screenshots {
            let destinationFile = destinationURL.appendingPathComponent(screenshot.fileName)
            if fileManager.fileExists(atPath: destinationFile.path) {
                let uniqueName = generateUniqueFileName(for: screenshot.fileName, in: destinationURL)
                try fileManager.copyItem(at: screenshot.url, to: destinationURL.appendingPathComponent(uniqueName))
            } else {
                try fileManager.copyItem(at: screenshot.url, to: destinationFile)
            }
        }
        
        return destinationURL
    }
    
    private func exportOCRText(screenshots: [ScreenshotItem], to destinationURL: URL) async throws -> URL {
        var textContent = ""
        
        for (index, screenshot) in screenshots.enumerated() {
            textContent += "=== \(screenshot.fileName) ===\n"
            textContent += "日期: \(formattedDate(screenshot.creationDate))\n"
            if let source = screenshot.sourceApplication {
                textContent += "来源: \(source)\n"
            }
            textContent += "分类: \(screenshot.category.rawValue)\n"
            if !screenshot.keywords.isEmpty {
                textContent += "关键词: \(screenshot.keywords.joined(separator: ", "))\n"
            }
            textContent += "\n\(screenshot.ocrText ?? "无文本内容")\n"
            textContent += "\n\(String(repeating: "-", count: 50))\n\n"
        }
        
        let fileURL = destinationURL.appendingPathComponent("screenshots_ocr.txt")
        try textContent.write(to: fileURL, atomically: true, encoding: .utf8)
        
        return fileURL
    }
    
    private func generateUniqueFileName(for fileName: String, in directory: URL) -> String {
        let fileManager = FileManager.default
        let name = (fileName as NSString).deletingPathExtension
        let ext = (fileName as NSString).pathExtension
        var counter = 1
        
        while true {
            let newName = "\(name)_\(counter).\(ext)"
            if !fileManager.fileExists(atPath: directory.appendingPathComponent(newName).path) {
                return newName
            }
            counter += 1
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    func showSavePanel() -> URL? {
        let savePanel = NSOpenPanel()
        savePanel.canChooseFiles = false
        savePanel.canChooseDirectories = true
        savePanel.canCreateDirectories = true
        savePanel.title = "选择导出目录"
        savePanel.prompt = "选择"
        
        if savePanel.runModal() == .OK {
            return savePanel.url
        }
        return nil
    }
}

enum ExportFormat: String, CaseIterable, Identifiable {
    case individual = "单独文件"
    case ocrText = "OCR 文本"
    
    var id: String { rawValue }
}
