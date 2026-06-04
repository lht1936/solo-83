import Foundation
import Combine

class FolderMonitor {
    private let url: URL
    private var fileDescriptor: CInt = -1
    private var source: DispatchSourceFileSystemObject?
    private let queue = DispatchQueue(label: "FolderMonitorQueue", attributes: .concurrent)
    
    @Published private(set) var changedURLs: [URL] = []
    
    init(url: URL) {
        self.url = url
    }
    
    func startMonitoring() {
        guard fileDescriptor == -1 else { return }
        
        fileDescriptor = open(url.path, O_EVTONLY)
        guard fileDescriptor != -1 else { return }
        
        source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fileDescriptor,
            eventMask: [.write, .rename, .delete],
            queue: queue
        )
        
        source?.setEventHandler { [weak self] in
            self?.folderDidChange()
        }
        
        source?.setCancelHandler { [weak self] in
            guard let self = self else { return }
            close(self.fileDescriptor)
            self.fileDescriptor = -1
            self.source = nil
        }
        
        source?.resume()
    }
    
    func stopMonitoring() {
        source?.cancel()
    }
    
    private func folderDidChange() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.changedURLs = self.scanFolder()
        }
    }
    
    func scanFolder() -> [URL] {
        let fileManager = FileManager.default
        guard let files = try? fileManager.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: [.creationDateKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }
        
        let imageExtensions = ["png", "jpg", "jpeg", "tiff", "bmp", "gif"]
        return files.filter { url in
            imageExtensions.contains(url.pathExtension.lowercased())
        }.sorted { (url1, url2) -> Bool in
            let date1 = (try? url1.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? Date()
            let date2 = (try? url2.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? Date()
            return date1 > date2
        }
    }
}
