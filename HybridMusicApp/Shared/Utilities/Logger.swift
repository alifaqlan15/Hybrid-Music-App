import Foundation
import OSLog

/// Penghantar log terstruktur menggunakan OSLog (prestasi terbaik, menyokong Console.app)
/// Menggunakan kategori untuk penapisan dan subsistem untuk pengelompokan
struct AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.hybridmusicapp"

    // MARK: - Kategori Log

    /// Log umum aplikasi (pelancaran, keadaan)
    static let general = Logger(subsystem: subsystem, category: "general")

    /// Log pemutaran audio (play, pause, seek, ralat)
    static let audio = Logger(subsystem: subsystem, category: "audio")

    /// Log library tempatan (imbasan, parsing, artwork)
    static let library = Logger(subsystem: subsystem, category: "library")

    /// Log streaming (autentikasi, carian, API)
    static let streaming = Logger(subsystem: subsystem, category: "streaming")

    /// Log senarai main (CRUD, persistens)
    static let playlists = Logger(subsystem: subsystem, category: "playlists")

    /// Log carian (debounce, hasil, penapisan)
    static let search = Logger(subsystem: subsystem, category: "search")

    /// Log rangka (permintaan, respons, cache)
    static let network = Logger(subsystem: subsystem, category: "network")

    /// Log UI (navigasi, animasi, prestasi)
    static let ui = Logger(subsystem: subsystem, category: "ui")

    /// Log penyimpanan (UserDefaults, CoreData, fail)
    static let persistence = Logger(subsystem: subsystem, category: "persistence")

    // MARK: - Helper Functions

    /// Log mesej debug (hanya dalam DEBUG build)
    static func debug(_ message: String, category: Logger = general, file: String = #file, function: String = #function, line: Int = #line) {
        #if DEBUG
        let filename = (file as NSString).lastPathComponent
        category.debug("\(message) [\(filename):\(line) \(function)]")
        #endif
    }

    /// Log mesej maklumat (sentiasa dicatat)
    static func info(_ message: String, category: Logger = general, file: String = #file, function: String = #function, line: Int = #line) {
        let filename = (file as NSString).lastPathComponent
        category.info("\(message) [\(filename):\(line) \(function)]")
    }

    /// Log mesej amaran (masalah berpotensi)
    static func warning(_ message: String, category: Logger = general, file: String = #file, function: String = #function, line: Int = #line) {
        let filename = (file as NSString).lastPathComponent
        category.warning("\(message) [\(filename):\(line) \(function)]")
    }

    /// Log mesej ralat (kegagalan operasi)
    static func error(_ message: String, error: Error? = nil, category: Logger = general, file: String = #file, function: String = #function, line: Int = #line) {
        let filename = (file as NSString).lastPathComponent
        if let error = error {
            category.error("\(message) - Error: \(error.localizedDescription) [\(filename):\(line) \(function)]")
        } else {
            category.error("\(message) [\(filename):\(line) \(function)]")
        }
    }

    /// Log ralat kritikal (aplikasi mungkin tidak stabil)
    static func critical(_ message: String, error: Error? = nil, category: Logger = general, file: String = #file, function: String = #function, line: Int = #line) {
        let filename = (file as NSString).lastPathComponent
        if let error = error {
            category.critical("\(message) - Error: \(error.localizedDescription) [\(filename):\(line) \(function)]")
        } else {
            category.critical("\(message) [\(filename):\(line) \(function)]")
        }
    }

    // MARK: - Domain-Specific Log Helpers

    /// Log peristiwa pemutaran
    static func playback(_ event: PlaybackEvent, track: String? = nil, details: String? = nil) {
        let trackInfo = track.map { " — \($0)" } ?? ""
        let detailInfo = details.map { " (\($0))" } ?? ""
        audio.info("Playback: \(event.rawValue)\(trackInfo)\(detailInfo)")
    }

    /// Log peristiwa library
    static func libraryEvent(_ event: LibraryEvent, count: Int? = nil, details: String? = nil) {
        let countInfo = count.map { " (\($0) items)" } ?? ""
        let detailInfo = details.map { " — \($0)" } ?? ""
        library.info("Library: \(event.rawValue)\(countInfo)\(detailInfo)")
    }

    /// Log peristiwa streaming
    static func streamingEvent(_ event: StreamingEvent, details: String? = nil) {
        let detailInfo = details.map { " — \($0)" } ?? ""
        streaming.info("Streaming: \(event.rawValue)\(detailInfo)")
    }

    /// Log prestasi (masa eksekusi)
    static func performance(_ label: String, duration: TimeInterval, category: Logger = general) {
        let ms = Int(duration * 1000)
        if ms > 100 {
            category.warning("Performance: \(label) took \(ms)ms")
        } else {
            category.debug("Performance: \(label) took \(ms)ms")
        }
    }
}

// MARK: - Event Enums untuk log terstruktur

enum PlaybackEvent: String {
    case play = "▶️ Play"
    case pause = "⏸️ Pause"
    case stop = "⏹️ Stop"
    case seek = "⏩ Seek"
    case next = "⏭️ Next"
    case previous = "⏮️ Previous"
    case buffering = "⏳ Buffering"
    case error = "❌ Error"
    case completed = "✅ Completed"
    case interrupted = "📞 Interrupted"
    case resumed = "🔄 Resumed"
}

enum LibraryEvent: String {
    case scanStarted = "🔍 Scan Started"
    case scanCompleted = "✅ Scan Completed"
    case scanFailed = "❌ Scan Failed"
    case trackAdded = "➕ Track Added"
    case trackRemoved = "➖ Track Removed"
    case artworkLoaded = "🖼️ Artwork Loaded"
    case artworkFailed = "❌ Artwork Failed"
    case permissionGranted = "✅ Permission Granted"
    case permissionDenied = "❌ Permission Denied"
}

enum StreamingEvent: String {
    case authStarted = "🔐 Auth Started"
    case authSuccess = "✅ Auth Success"
    case authFailed = "❌ Auth Failed"
    case searchStarted = "🔍 Search Started"
    case searchCompleted = "✅ Search Completed"
    case searchFailed = "❌ Search Failed"
    case streamURLResolved = "🔗 Stream URL Resolved"
    case streamFailed = "❌ Stream Failed"
    case playbackStarted = "▶️ Stream Playback Started"
    case tokenRefreshed = "🔄 Token Refreshed"
    case offline = "📴 Offline Mode"
}

// MARK: - Preview & Testing

#if DEBUG
extension AppLogger {
    /// Log contoh untuk pembangunan
    static func logSamples() {
        debug("Debug mesej contoh", category: .general)
        info("Maklumat biasa", category: .audio)
        warning("Amaran: buffer rendah", category: .network)
        error("Ralat sambungan", error: NSError(domain: "test", code: -1), category: .streaming)

        playback(.play, track: "Lagu Kegemaran", details: "pos: 0:00")
        libraryEvent(.scanCompleted, count: 1250, details: "2.3s")
        streamingEvent(.authSuccess, details: "user: johndoe")
        performance("Imbasan library", duration: 2.3, category: .library)
    }
}
#endif