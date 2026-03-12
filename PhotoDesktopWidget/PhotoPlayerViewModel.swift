import SwiftUI
import Combine

class PhotoPlayerViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var photos: [URL] = []
    @Published var currentIndex: Int = 0
    @Published var isPlaying: Bool = false
    @Published var currentImage: NSImage?
    @Published var imageSize: CGSize = CGSize(width: 400, height: 400)
    @Published var folderPath: String = ""
    @Published var interval: TimeInterval = 5.0

    // MARK: - Private
    private var timer: AnyCancellable?
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let folderPath = "selectedFolderPath"
        static let interval = "playbackInterval"
    }

    // MARK: - Computed
    var totalCount: Int { photos.count }
    var displayIndex: Int { photos.isEmpty ? 0 : currentIndex + 1 }
    var hasPhotos: Bool { !photos.isEmpty }

    // MARK: - Init
    init() {
        loadSettings()
    }

    // MARK: - 文件夹选择
    func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.message = "请选择包含照片的文件夹"
        panel.prompt = "选择"

        guard panel.runModal() == .OK, let url = panel.url else { return }

        folderPath = url.path
        defaults.set(folderPath, forKey: Keys.folderPath)
        loadPhotos(from: url)
    }

    // MARK: - 加载照片
    func loadPhotos(from url: URL) {
        photos = PhotoScanner.scan(directory: url)
        currentIndex = 0
        loadCurrentImage()
        // 加载完照片后自动开始播放
        if hasPhotos {
            isPlaying = true
            startTimer()
        }
    }

    private func loadCurrentImage() {
        guard hasPhotos else {
            currentImage = nil
            imageSize = CGSize(width: 400, height: 400)
            return
        }
        let img = PhotoScanner.loadImage(from: photos[currentIndex])
        currentImage = img
        if let img = img {
            imageSize = img.size
        }
    }

    // MARK: - 播放控制
    func togglePlayPause() {
        isPlaying.toggle()
        isPlaying ? startTimer() : stopTimer()
    }

    func next() {
        guard hasPhotos else { return }
        currentIndex = (currentIndex + 1) % photos.count
        loadCurrentImage()
    }

    func previous() {
        guard hasPhotos else { return }
        currentIndex = (currentIndex - 1 + photos.count) % photos.count
        loadCurrentImage()
    }

    func updateInterval(_ newInterval: TimeInterval) {
        interval = max(1, newInterval)
        defaults.set(interval, forKey: Keys.interval)
        if isPlaying {
            startTimer()
        }
    }

    // MARK: - Timer
    private func startTimer() {
        stopTimer()
        timer = Timer.publish(every: interval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.next()
            }
    }

    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }

    // MARK: - 持久化
    private func loadSettings() {
        let savedInterval = defaults.double(forKey: Keys.interval)
        interval = savedInterval > 0 ? savedInterval : 5.0

        let savedPath = defaults.string(forKey: Keys.folderPath) ?? ""
        if !savedPath.isEmpty {
            folderPath = savedPath
            let url = URL(fileURLWithPath: savedPath)
            if FileManager.default.fileExists(atPath: savedPath) {
                loadPhotos(from: url)
            }
        }
    }
}
