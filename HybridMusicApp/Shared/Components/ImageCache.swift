import SwiftUI

/// Penyangka imej untuk peladangan artwork album/artis
/// Menggunakan NSCache untuk memori + fail sementara untuk ketahanan
final class ImageCache {
    static let shared = ImageCache()

    private let memoryCache = NSCache<NSString, UIImage>()
    private let fileManager = FileManager.default
    private let cacheDirectory: URL

    private init() {
        // Tetapkan had memori (50MB)
        memoryCache.totalCostLimit = 50 * 1024 * 1024
        memoryCache.countLimit = 200

        // Diretori cache fail
        let cachesURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
        cacheDirectory = cachesURL.appendingPathComponent("ImageCache", isDirectory: true)

        // Cipta direktori jika tidak wujud
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)

        // Bersihkan cache lama semasa pelancaran
        cleanupOldCache()
    }

    // MARK: - Public API

    /// Dapatkan imej dari cache (memori → fail → nil)
    func image(for url: URL) -> UIImage? {
        let key = url.absoluteString as NSString

        // 1. Semak cache memori
        if let image = memoryCache.object(forKey: key) {
            return image
        }

        // 2. Semak cache fail
        let fileURL = fileURL(for: url)
        if let data = try? Data(contentsOf: fileURL),
           let image = UIImage(data: data) {
            // Simpan ke cache memori untuk akses cepat
            let cost = data.count
            memoryCache.setObject(image, forKey: key, cost: cost)
            return image
        }

        return nil
    }

    /// Simpan imej ke cache (memori + fail)
    func store(_ image: UIImage, for url: URL) {
        let key = url.absoluteString as NSString

        // Simpan ke memori
        if let data = image.jpegData(compressionQuality: 0.8) {
            memoryCache.setObject(image, forKey: key, cost: data.count)

            // Simpan ke fail secara asinkron
            Task.detached(priority: .background) { [weak self] in
                self?.writeToDisk(image, data: data, for: url)
            }
        }
    }

    /// Muat imej dari rangka (dengan cache)
    /// Mengembalikan UIImage? — nil jika gagal
    func loadImage(from url: URL) async -> UIImage? {
        // Semak cache dahulu
        if let cached = image(for: url) {
            return cached
        }

        // Muat dari rangka
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let image = UIImage(data: data) {
                store(image, for: url)
                return image
            }
        } catch {
            // Log error jika diperlukan
            #if DEBUG
            print("ImageCache: Failed to load \(url) - \(error)")
            #endif
        }

        return nil
    }

    /// Padam imej tertentu dari cache
    func removeImage(for url: URL) {
        let key = url.absoluteString as NSString
        memoryCache.removeObject(forKey: key)

        let fileURL = fileURL(for: url)
        try? fileManager.removeItem(at: fileURL)
    }

    /// Bersihkan semua cache
    func clearAll() {
        memoryCache.removeAllObjects()
        try? fileManager.removeItem(at: cacheDirectory)
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }

    // MARK: - Private Helpers

    private func fileURL(for url: URL) -> URL {
        // Gunakan hash URL sebagai nama fail untuk elakkan nama panjang/tidak sah
        let hash = url.absoluteString.hash
        return cacheDirectory.appendingPathComponent("\(hash).jpg")
    }

    private func writeToDisk(_ image: UIImage, data: Data, for url: URL) {
        let fileURL = fileURL(for: url)
        try? data.write(to: fileURL, options: .atomic)
    }

    private func cleanupOldCache() {
        // Padam fail lebih 7 hari
        let cutoffDate = Date().addingTimeInterval(-7 * 24 * 60 * 60)

        guard let files = try? fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: [.creationDateKey]) else {
            return
        }

        for file in files {
            if let attrs = try? fileManager.attributesOfItem(atPath: file.path),
               let creationDate = attrs[.creationDate] as? Date,
               creationDate < cutoffDate {
                try? fileManager.removeItem(at: file)
            }
        }
    }
}

// MARK: - SwiftUI Integration

/// AsyncImage dengan cache automatik
struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    let url: URL?
    @ViewBuilder let content: (Image) -> Content
    @ViewBuilder let placeholder: () -> Placeholder

    @State private var image: UIImage?
    @State private var isLoading = false

    var body: some View {
        Group {
            if let image = image {
                content(Image(uiImage: image))
            } else {
                placeholder()
                    .task(id: url) { await loadImage() }
            }
        }
    }

    private func loadImage() async {
        guard let url = url, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        // Semak cache dahulu (synchronous)
        if let cached = ImageCache.shared.image(for: url) {
            self.image = cached
            return
        }

        // Muat dari rangka
        self.image = await ImageCache.shared.loadImage(from: url)
    }
}

// Convenience initializer untuk kes biasa
extension CachedAsyncImage where Content == AnyView, Placeholder == AnyView {
    init(
        url: URL?,
        @ViewBuilder content: @escaping (Image) -> some View,
        @ViewBuilder placeholder: @escaping () -> some View
    ) {
        self.url = url
        self.content = { AnyView(content($0)) }
        self.placeholder = { AnyView(placeholder()) }
    }
}

// MARK: - Album Art View (Specialized)

/// View artwork album dengan animasi muatan & placeholder
struct AlbumArtView: View {
    let url: URL?
    let size: CGFloat
    let cornerRadius: CGFloat
    let showBorder: Bool

    init(
        url: URL?,
        size: CGFloat = 100,
        cornerRadius: CGFloat = 12,
        showBorder: Bool = false
    ) {
        self.url = url
        self.size = size
        self.cornerRadius = cornerRadius
        self.showBorder = showBorder
    }

    var body: some View {
        CachedAsyncImage(
            url: url,
            content: { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            },
            placeholder: {
                // Placeholder dengan animasi
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            colors: [Color(.systemGray5), Color(.systemGray4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        Image(systemName: "music.note")
                            .font(.system(size: size * 0.3))
                            .foregroundStyle(.tertiary)
                    }
                    .shimmering()
            }
        )
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay {
            if showBorder {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color(.separator), lineWidth: 0.5)
            }
        }
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Shimmer Effect

private struct ShimmeringModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { geo in
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.3),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width * 0.6)
                    .offset(x: phase * geo.size.width * 1.6 - geo.size.width * 0.8)
                    .mask(content)
                }
            }
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmering() -> some View {
        modifier(ShimmeringModifier())
    }
}

// MARK: - Preview

#Preview("AlbumArtView - Loaded") {
    AlbumArtView(
        url: URL(string: "https://example.com/artwork.jpg"),
        size: 120
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("AlbumArtView - Placeholder") {
    AlbumArtView(url: nil, size: 120)
        .padding()
        .background(Color(.systemGroupedBackground))
}