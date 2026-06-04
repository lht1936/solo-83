import Foundation
import SwiftUI

struct ScreenshotItem: Identifiable, Codable, Equatable {
    let id: UUID
    let url: URL
    let fileName: String
    let creationDate: Date
    let fileSize: Int64
    var ocrText: String?
    var sourceApplication: String?
    var category: ScreenshotCategory
    var keywords: [String]
    var thumbnail: Data?
    
    init(url: URL) {
        self.id = UUID()
        self.url = url
        self.fileName = url.lastPathComponent
        self.creationDate = (try? url.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? Date()
        self.fileSize = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        self.ocrText = nil
        self.sourceApplication = nil
        self.category = .uncategorized
        self.keywords = []
        self.thumbnail = nil
    }
    
    static func == (lhs: ScreenshotItem, rhs: ScreenshotItem) -> Bool {
        lhs.id == rhs.id
    }
}

enum ScreenshotCategory: String, Codable, CaseIterable, Identifiable {
    case uncategorized = "未分类"
    case work = "工作"
    case personal = "个人"
    case code = "代码"
    case document = "文档"
    case chat = "聊天"
    case design = "设计"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .uncategorized: return "folder"
        case .work: return "briefcase"
        case .personal: return "person"
        case .code: return "chevron.left.forwardslash.chevron.right"
        case .document: return "doc.text"
        case .chat: return "message"
        case .design: return "paintpalette"
        }
    }
    
    var color: Color {
        switch self {
        case .uncategorized: return .gray
        case .work: return .blue
        case .personal: return .green
        case .code: return .purple
        case .document: return .orange
        case .chat: return .pink
        case .design: return .yellow
        }
    }
}
