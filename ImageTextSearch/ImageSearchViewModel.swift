import Foundation
import AppKit
import Vision
import Combine

class ImageSearchViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedDirectory: String?
    @Published var includeSubdirectories = true
    @Published var searchResults: [ImageResult] = []
    @Published var isSearching = false
    @Published var processedCount = 0
    @Published var totalCount = 0
    @Published var selectedImage: ImageResult?
    
    private let fileManager = FileManager.default
    private let imageExtensions: Set<String> = ["jpg", "jpeg", "png", "gif", "bmp", "tiff", "tif", "heic", "webp"]
    private let ocrTimeout: TimeInterval = 10.0
    private var searchTask: Task<Void, Never>?
    
    init() {
        if let picturesDir = NSSearchPathForDirectoriesInDomains(.picturesDirectory, .userDomainMask, true).first {
            selectedDirectory = picturesDir
        }
    }
    
    func selectDirectory() {
        let openPanel = NSOpenPanel()
        openPanel.canChooseDirectories = true
        openPanel.canChooseFiles = false
        openPanel.allowsMultipleSelection = false
        openPanel.message = "选择要搜索的图片目录"
        
        if openPanel.runModal() == .OK, let url = openPanel.url {
            selectedDirectory = url.path
        }
    }
    
    func startSearch() async {
        guard !searchText.isEmpty else { return }
        
        searchTask?.cancel()
        
        await MainActor.run {
            isSearching = true
            searchResults = []
            processedCount = 0
            totalCount = 0
        }
        
        searchTask = Task {
            let searchDir = selectedDirectory ?? NSSearchPathForDirectoriesInDomains(.picturesDirectory, .userDomainMask, true).first ?? NSHomeDirectory()
            
            let imageFiles = await findImageFiles(in: searchDir)
            
            await MainActor.run {
                totalCount = imageFiles.count
            }
            
            let searchTerm = searchText.lowercased()
            
            await withTaskGroup(of: ImageResult?.self) { group in
                for fileURL in imageFiles {
                    if Task.isCancelled { break }
                    
                    group.addTask {
                        if Task.isCancelled { return nil }
                        let result = await self.processImageWithTimeout(fileURL, searchTerm: searchTerm)
                        await MainActor.run {
                            self.processedCount += 1
                        }
                        return result
                    }
                }
                
                for await result in group {
                    if Task.isCancelled { break }
                    if let result = result {
                        await MainActor.run {
                            self.searchResults.append(result)
                        }
                    }
                }
            }
            
            await MainActor.run {
                isSearching = false
            }
        }
        
        await searchTask?.value
    }
    
    func stopSearch() {
        searchTask?.cancel()
        searchTask = nil
        Task { @MainActor in
            isSearching = false
        }
    }
    
    private func findImageFiles(in directoryPath: String) async -> [URL] {
        let directoryURL = URL(fileURLWithPath: directoryPath)
        var imageFiles: [URL] = []
        
        let enumerator = fileManager.enumerator(
            at: directoryURL,
            includingPropertiesForKeys: [.isDirectoryKey, .pathKey],
            options: includeSubdirectories ? [] : [.skipsSubdirectoryDescendants]
        )
        
        while let fileURL = enumerator?.nextObject() as? URL {
            if let isDirectory = try? fileURL.resourceValues(forKeys: [.isDirectoryKey]).isDirectory,
               !isDirectory,
               imageExtensions.contains(fileURL.pathExtension.lowercased()) {
                imageFiles.append(fileURL)
            }
        }
        
        return imageFiles
    }
    
    private func processImageWithTimeout(_ imageURL: URL, searchTerm: String) async -> ImageResult? {
        return await withTaskGroup(of: ImageResult?.self) { group in
            group.addTask {
                let result = await self.processImage(imageURL, searchTerm: searchTerm)
                return result
            }
            
            group.addTask {
                do {
                    try await Task.sleep(nanoseconds: UInt64(self.ocrTimeout * 1_000_000_000))
                    print("⏱️ 超时跳过: \(imageURL.lastPathComponent)")
                    return nil
                } catch {
                    return nil
                }
            }
            
            for await result in group {
                group.cancelAll()
                return result
            }
            
            return nil
        }
    }
    
    private func processImage(_ imageURL: URL, searchTerm: String) async -> ImageResult? {
        let fileName = imageURL.lastPathComponent
        
        guard let cgImage = loadCGImage(from: imageURL) else {
            print("⚠️ 无法加载图片: \(fileName)")
            return nil
        }
        
        let recognizedText = await recognizeText(in: cgImage)
        
        if recognizedText.lowercased().contains(searchTerm) {
            return ImageResult(
                url: imageURL,
                fileName: fileName,
                filePath: imageURL.path,
                recognizedText: recognizedText
            )
        }
        
        return nil
    }
    
    private func loadCGImage(from url: URL) -> CGImage? {
        guard let imageSource = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }
        
        let options: [CFString: Any] = [
            kCGImageSourceShouldAllowFloat: false,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: 2048
        ]
        
        return CGImageSourceCreateThumbnailAtIndex(imageSource, 0, options as CFDictionary)
    }
    
    private func recognizeText(in cgImage: CGImage) async -> String {
        return await withCheckedContinuation { continuation in
            let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [
                VNImageOption.doNotToneMap: true
            ])
            
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    print("OCR Error: \(error.localizedDescription)")
                    continuation.resume(returning: "")
                    return
                }
                
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: "")
                    return
                }
                
                let recognizedStrings = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }
                
                let fullText = recognizedStrings.joined(separator: "\n")
                continuation.resume(returning: fullText)
            }
            
            request.recognitionLevel = .fast
            request.recognitionLanguages = ["zh-Hans", "en-US"]
            request.usesLanguageCorrection = false
            
            do {
                try requestHandler.perform([request])
            } catch {
                print("OCR Request Error: \(error.localizedDescription)")
                continuation.resume(returning: "")
            }
        }
    }
    
    func showInFinder(_ result: ImageResult) {
        NSWorkspace.shared.activateFileViewerSelecting([result.url])
    }
    
    func openImage(_ result: ImageResult) {
        NSWorkspace.shared.open(result.url)
    }
}

struct ImageResult: Identifiable {
    let id = UUID()
    let url: URL
    let fileName: String
    let filePath: String
    let recognizedText: String
}