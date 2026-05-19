import SwiftUI
import AppKit
import Vision

struct ContentView: View {
    @StateObject private var viewModel = ImageSearchViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider()
            searchBarView
            Divider()
            directorySelectionView
            Divider()
            statusView
            Divider()
            resultsView
        }
        .background(Color(NSColor.windowBackgroundColor))
        .sheet(item: $viewModel.selectedImage) { imageResult in
            ImageDetailView(imageResult: imageResult)
        }
    }
    
    private var headerView: some View {
        HStack {
            Image(systemName: "text.magnifyingglass")
                .font(.title)
                .foregroundColor(.accentColor)
            Text("图片文字搜索")
                .font(.title)
                .fontWeight(.bold)
            Spacer()
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
    }
    
    private var searchBarView: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("输入要搜索的文字（如：身份证、房产证）", text: $viewModel.searchText, onCommit: {
                Task {
                    await viewModel.startSearch()
                }
            })
            .textFieldStyle(.roundedBorder)
            .disabled(viewModel.isSearching)
            
            if viewModel.isSearching {
                Button(action: {
                    viewModel.stopSearch()
                }) {
                    Text("停止")
                        .frame(width: 80)
                }
                .keyboardShortcut(.escape, modifiers: [])
            } else {
                Button(action: {
                    Task {
                        await viewModel.startSearch()
                    }
                }) {
                    Text("搜索")
                        .frame(width: 80)
                }
                .disabled(viewModel.searchText.isEmpty)
                .keyboardShortcut(.return, modifiers: [])
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private var directorySelectionView: some View {
        HStack(spacing: 12) {
            Button(action: {
                viewModel.selectDirectory()
            }) {
                HStack {
                    Image(systemName: "folder")
                    Text("选择搜索目录")
                }
            }
            .disabled(viewModel.isSearching)
            
            Text(viewModel.selectedDirectory ?? "未选择（默认搜索图片文件夹）")
                .lineLimit(1)
                .truncationMode(.middle)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Toggle("包含子目录", isOn: $viewModel.includeSubdirectories)
                .disabled(viewModel.isSearching)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private var statusView: some View {
        HStack {
            if viewModel.isSearching {
                ProgressView()
                    .scaleEffect(0.8)
                Text("正在搜索... \(viewModel.processedCount)/\(viewModel.totalCount) 张图片")
                    .foregroundColor(.secondary)
                Text("(按ESC可停止)")
                    .foregroundColor(.secondary.opacity(0.7))
                    .font(.caption)
            } else if !viewModel.searchText.isEmpty && viewModel.totalCount > 0 {
                if viewModel.searchResults.isEmpty {
                    Text("已扫描 \(viewModel.totalCount) 张图片，未找到包含 '\(viewModel.searchText)' 的图片")
                        .foregroundColor(.secondary)
                } else {
                    Text("已扫描 \(viewModel.totalCount) 张图片，找到 \(viewModel.searchResults.count) 张匹配")
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
    
    private var resultsView: some View {
        ScrollView {
            if viewModel.searchResults.isEmpty {
                emptyStateView
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 200, maximum: 300))], spacing: 16) {
                    ForEach(viewModel.searchResults) { result in
                        ImageResultCard(result: result)
                            .onTapGesture {
                                viewModel.selectedImage = result
                            }
                            .contextMenu {
                                Button("在访达中显示") {
                                    viewModel.showInFinder(result)
                                }
                                Button("打开图片") {
                                    viewModel.openImage(result)
                                }
                            }
                    }
                }
                .padding()
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            if viewModel.searchText.isEmpty {
                Text("输入文字开始搜索")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("在上方输入框中输入要查找的文字")
                    .foregroundColor(.secondary)
            } else {
                Text("未找到匹配的图片")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("尝试使用其他关键词或选择其他目录")
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct ImageResultCard: View {
    let result: ImageResult
    @State private var thumbnail: NSImage?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let thumbnail = thumbnail {
                Image(nsImage: thumbnail)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 150)
                    .clipped()
                    .cornerRadius(8)
            } else {
                Color.gray.opacity(0.2)
                    .frame(height: 150)
                    .cornerRadius(8)
                    .overlay(ProgressView())
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(result.fileName)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(result.filePath)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .shadow(radius: 2)
        .onAppear {
            loadThumbnail()
        }
    }
    
    private func loadThumbnail() {
        DispatchQueue.global(qos: .userInitiated).async {
            let image = NSImage(contentsOf: result.url)
            DispatchQueue.main.async {
                self.thumbnail = image
            }
        }
    }
}

struct ImageDetailView: View {
    let imageResult: ImageResult
    @Environment(\.dismiss) private var dismiss
    @State private var image: NSImage?
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(imageResult.fileName)
                    .font(.headline)
                Spacer()
                Button("关闭") {
                    dismiss()
                }
                .keyboardShortcut(.escape, modifiers: [])
            }
            .padding()
            
            Divider()
            
            ScrollView([.horizontal, .vertical]) {
                if let image = image {
                    Image(nsImage: image)
                        .resizable()
                        .scaledToFit()
                        .padding()
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 8) {
                Text("识别的文字：")
                    .font(.headline)
                
                ScrollView {
                    Text(imageResult.recognizedText)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(Color(NSColor.textBackgroundColor))
                        .cornerRadius(8)
                }
                .frame(maxHeight: 150)
                
                HStack {
                    Button("在访达中显示") {
                        NSWorkspace.shared.activateFileViewerSelecting([imageResult.url])
                    }
                    Button("打开图片") {
                        NSWorkspace.shared.open(imageResult.url)
                    }
                    Spacer()
                    Text(imageResult.filePath)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
        }
        .frame(width: 700, height: 600)
        .onAppear {
            loadImage()
        }
    }
    
    private func loadImage() {
        DispatchQueue.global(qos: .userInitiated).async {
            let loadedImage = NSImage(contentsOf: imageResult.url)
            DispatchQueue.main.async {
                self.image = loadedImage
            }
        }
    }
}