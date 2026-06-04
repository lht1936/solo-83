import Foundation

class ScreenshotStorage {
    private let storageFileName = "screenshots.json"
    
    private var storageURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let bundleIdentifier = Bundle.main.bundleIdentifier ?? "com.screenshot.organizer"
        let appDirectory = appSupport.appendingPathComponent(bundleIdentifier)
        
        if !FileManager.default.fileExists(atPath: appDirectory.path) {
            try? FileManager.default.createDirectory(at: appDirectory, withIntermediateDirectories: true)
        }
        
        return appDirectory.appendingPathComponent(storageFileName)
    }
    
    func save(_ screenshots: [ScreenshotItem]) {
        let codableScreenshots = screenshots.map { CodableScreenshotItem(from: $0) }
        
        do {
            let data = try JSONEncoder().encode(codableScreenshots)
            try data.write(to: storageURL, options: .atomic)
        } catch {
            print("Failed to save screenshots: \(error)")
        }
    }
    
    func load() -> [ScreenshotItem] {
        guard FileManager.default.fileExists(atPath: storageURL.path) else {
            return []
        }
        
        do {
            let data = try Data(contentsOf: storageURL)
            let codableItems = try JSONDecoder().decode([CodableScreenshotItem].self, from: data)
            return codableItems.compactMap { $0.toScreenshotItem() }
        } catch {
            print("Failed to load screenshots: \(error)")
            return []
        }
    }
}

struct CodableScreenshotItem: Codable {
    let id: UUID
    let urlPath: String
    let fileName: String
    let creationDate: Date
    let fileSize: Int64
    let ocrText: String?
    let sourceApplication: String?
    let category: ScreenshotCategory
    let keywords: [String]
    let thumbnail: Data?
    
    init(from item: ScreenshotItem) {
        self.id = item.id
        self.urlPath = item.url.path
        self.fileName = item.fileName
        self.creationDate = item.creationDate
        self.fileSize = item.fileSize
        self.ocrText = item.ocrText
        self.sourceApplication = item.sourceApplication
        self.category = item.category
        self.keywords = item.keywords
        self.thumbnail = item.thumbnail
    }
    
    func toScreenshotItem() -> ScreenshotItem? {
        let url = URL(fileURLWithPath: urlPath)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return nil
        }
        
        var item = ScreenshotItem(url: url)
        return item
    }
}
