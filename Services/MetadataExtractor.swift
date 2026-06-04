import Foundation
import AppKit
import CoreServices

class MetadataExtractor {
    static let shared = MetadataExtractor()
    
    private init() {}
    
    func extractSourceApplication(from url: URL) -> String? {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        
        if let mdItem = MDItemCreateWithURL(kCFAllocatorDefault, url as CFURL) {
            if let creator = MDItemCopyAttribute(mdItem, kMDItemCreator) as? String {
                return creator
            }
            if let owner = MDItemCopyAttribute(mdItem, kMDItemOwner) as? String {
                return owner
            }
        }
        
        let fileName = url.lastPathComponent.lowercased()
        if fileName.contains("screenshot") || fileName.contains("屏幕快照") {
            return "系统截图"
        }
        if fileName.contains("skitch") {
            return "Skitch"
        }
        if fileName.contains("clean") || fileName.contains("shottr") {
            return "CleanShot"
        }
        if fileName.contains("snip") {
            return "Snipaste"
        }
        
        return nil
    }
    
    func generateThumbnail(for url: URL, maxSize: CGFloat = 200) -> Data? {
        guard let image = NSImage(contentsOf: url) else { return nil }
        
        let originalSize = image.size
        let aspectRatio = originalSize.width / originalSize.height
        var newSize: NSSize
        
        if originalSize.width > originalSize.height {
            newSize = NSSize(width: maxSize, height: maxSize / aspectRatio)
        } else {
            newSize = NSSize(width: maxSize * aspectRatio, height: maxSize)
        }
        
        let resizedImage = NSImage(size: newSize)
        resizedImage.lockFocus()
        image.draw(in: NSRect(origin: .zero, size: newSize),
                   from: NSRect(origin: .zero, size: originalSize),
                   operation: .sourceOver,
                   fraction: 1.0)
        resizedImage.unlockFocus()
        
        guard let tiffData = resizedImage.tiffRepresentation,
              let bitmapRep = NSBitmapImageRep(data: tiffData) else {
            return nil
        }
        
        return bitmapRep.representation(using: .jpeg, properties: [.compressionFactor: 0.7])
    }
    
    func extractKeywords(from text: String, maxCount: Int = 5) -> [String] {
        let stopWords: Set<String> = [
            "the", "a", "an", "and", "or", "but", "in", "on", "at", "to", "for",
            "of", "with", "is", "are", "was", "were", "be", "been", "being",
            "我", "你", "他", "她", "它", "们", "的", "是", "在", "有", "和"
        ]
        
        let words = text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count > 1 && !stopWords.contains($0) }
        
        let wordCounts = words.reduce(into: [:]) { counts, word in
            counts[word, default: 0] += 1
        }
        
        return Array(wordCounts.sorted { $0.value > $1.value }.prefix(maxCount).map { $0.key })
    }
    
    func autoCategorize(text: String?, sourceApp: String?) -> ScreenshotCategory {
        let text = text?.lowercased() ?? ""
        let source = sourceApp?.lowercased() ?? ""
        
        let codeKeywords = ["func", "class", "import", "var", "let", "const", "function", "def", "代码", "编程"]
        let chatKeywords = ["wechat", "微信", "message", "消息", "chat", "slack", "discord", "qq", "钉钉"]
        let designKeywords = ["figma", "sketch", "photoshop", "design", "设计", "ui", "ux", "图标"]
        let documentKeywords = ["pdf", "word", "excel", "文档", "document", "page", "pages", "numbers", "keynote"]
        let workKeywords = ["meeting", "会议", "project", "项目", "task", "任务", "todo", "待办"]
        
        if codeKeywords.contains(where: { text.contains($0) }) {
            return .code
        }
        if chatKeywords.contains(where: { text.contains($0) || source.contains($0) }) {
            return .chat
        }
        if designKeywords.contains(where: { text.contains($0) || source.contains($0) }) {
            return .design
        }
        if documentKeywords.contains(where: { text.contains($0) || source.contains($0) }) {
            return .document
        }
        if workKeywords.contains(where: { text.contains($0) }) {
            return .work
        }
        
        return .uncategorized
    }
}
