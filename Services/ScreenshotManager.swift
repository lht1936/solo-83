import Foundation
import Combine
import AppKit

class ScreenshotManager: ObservableObject {
    @Published var screenshots: [ScreenshotItem] = []
    @Published var isProcessing: Bool = false
    @Published var processingProgress: Double = 0
    
    private var folderMonitor: FolderMonitor?
    private var cancellables = Set<AnyCancellable>()
    private let storage = ScreenshotStorage()
    
    var defaultScreenshotsFolder: URL {
        FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0]
    }
    
    init() {
        self.screenshots = storage.load()
        setupFolderMonitor()
    }
    
    private func setupFolderMonitor() {
        folderMonitor = FolderMonitor(url: defaultScreenshotsFolder)
        
        folderMonitor?.$changedURLs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] urls in
                self?.syncScreenshots(with: urls)
            }
            .store(in: &cancellables)
    }
    
    func startMonitoring() {
        folderMonitor?.startMonitoring()
        scanFolder()
    }
    
    func stopMonitoring() {
        folderMonitor?.stopMonitoring()
    }
    
    func scanFolder() {
        guard let urls = folderMonitor?.scanFolder() else { return }
        syncScreenshots(with: urls)
    }
    
    private func syncScreenshots(with urls: [URL]) {
        let existingURLs = Set(screenshots.map { $0.url })
        let newURLs = urls.filter { !existingURLs.contains($0) }
        
        let validURLs = Set(urls)
        screenshots.removeAll { !validURLs.contains($0.url) }
        
        if !newURLs.isEmpty {
            processNewScreenshots(urls: newURLs)
        }
        
        save()
    }
    
    private func processNewScreenshots(urls: [URL]) {
        isProcessing = true
        processingProgress = 0
        
        Task {
            for (index, url) in urls.enumerated() {
                await processScreenshot(at: url)
                
                await MainActor.run {
                    processingProgress = Double(index + 1) / Double(urls.count)
                }
            }
            
            await MainActor.run {
                isProcessing = false
                processingProgress = 1.0
            }
        }
    }
    
    private func processScreenshot(at url: URL) async {
        var item = ScreenshotItem(url: url)
        
        item.thumbnail = MetadataExtractor.shared.generateThumbnail(for: url)
        item.sourceApplication = MetadataExtractor.shared.extractSourceApplication(from: url)
        
        let ocrText = await OCRManager.shared.recognizeText(in: url)
        item.ocrText = ocrText
        
        if let text = ocrText {
            item.keywords = MetadataExtractor.shared.extractKeywords(from: text)
            item.category = MetadataExtractor.shared.autoCategorize(text: text, sourceApp: item.sourceApplication)
        }
        
        await MainActor.run {
            screenshots.insert(item, at: 0)
        }
    }
    
    func updateCategory(_ category: ScreenshotCategory, for screenshotId: ScreenshotItem.ID) {
        guard let index = screenshots.firstIndex(where: { $0.id == screenshotId }) else { return }
        screenshots[index].category = category
        save()
    }
    
    func delete(screenshotId: ScreenshotItem.ID) {
        guard let index = screenshots.firstIndex(where: { $0.id == screenshotId }) else { return }
        let screenshot = screenshots[index]
        
        try? FileManager.default.removeItem(at: screenshot.url)
        screenshots.remove(at: index)
        save()
    }
    
    func save() {
        storage.save(screenshots)
    }
    
    func filteredScreenshots(searchText: String, category: ScreenshotCategory?, dateRange: DateRange) -> [ScreenshotItem] {
        screenshots.filter { item in
            if let startDate = dateRange.startDate {
                guard item.creationDate >= startDate else { return false }
            }
            
            if let category = category {
                guard item.category == category else { return false }
            }
            
            if !searchText.isEmpty {
                let searchLowercased = searchText.lowercased()
                let fileNameMatch = item.fileName.lowercased().contains(searchLowercased)
                let textMatch = item.ocrText?.lowercased().contains(searchLowercased) ?? false
                let keywordMatch = item.keywords.contains { $0.contains(searchLowercased) }
                let sourceMatch = item.sourceApplication?.lowercased().contains(searchLowercased) ?? false
                
                guard fileNameMatch || textMatch || keywordMatch || sourceMatch else { return false }
            }
            
            return true
        }
    }
}
