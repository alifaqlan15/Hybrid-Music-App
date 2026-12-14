import Foundation

/// Represents the source of a track - either local file or streaming
enum TrackSource: String, Codable, Hashable {
    case local
    case streaming
}

/// Unified track model supporting both local files and streaming content
struct Track: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let artist: String
    let album: String?
    let artworkURL: URL?
    let duration: TimeInterval
    let source: TrackSource
    let fileURL: URL?           // Only for local tracks
    let streamURL: URL?         // Only for streaming tracks (resolved at play time)

    // MARK: - Computed Properties

    /// Fallback artwork URL if none provided
    var displayArtworkURL: URL? {
        artworkURL
    }

    /// Formatted duration string (e.g., "3:45")
    var formattedDuration: String {
        TimeIntervalFormatter.format(duration)
    }

    /// Display title with artist fallback
    var displayTitle: String {
        title.isEmpty ? "Unknown Title" : title
    }

    /// Display artist with fallback
    var displayArtist: String {
        artist.isEmpty ? "Unknown Artist" : artist
    }
}

// MARK: - Mock Data for Previews/Testing

extension Track {
    static let mockLocal = Track(
        id: "local-1",
        title: "Test Song",
        artist: "Test Artist",
        album: "Test Album",
        artworkURL: nil,
        duration: 180,
        source: .local,
        fileURL: Bundle.main.url(forResource: "test-audio", withExtension: "mp3"),
        streamURL: nil
    )

    static let mockStreaming = Track(
        id: "stream-1",
        title: "Streaming Track",
        artist: "Stream Artist",
        album: "Stream Album",
        artworkURL: URL(string: "https://example.com/artwork.jpg"),
        duration: 240,
        source: .streaming,
        fileURL: nil,
        streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/gear2/prog_index.m3u8")
    )

    static let mockTracks: [Track] = [
        Track(id: "1", title: "Song One", artist: "Artist A", album: "Album 1", artworkURL: nil, duration: 180, source: .local, fileURL: nil, streamURL: nil),
        Track(id: "2", title: "Song Two", artist: "Artist B", album: "Album 1", artworkURL: nil, duration: 210, source: .local, fileURL: nil, streamURL: nil),
        Track(id: "3", title: "Song Three", artist: "Artist A", album: "Album 2", artworkURL: nil, duration: 195, source: .local, fileURL: nil, streamURL: nil),
        Track(id: "4", title: "Song Four", artist: "Artist C", album: "Album 3", artworkURL: nil, duration: 225, source: .local, fileURL: nil, streamURL: nil),
        Track(id: "5", title: "Song Five", artist: "Artist B", album: "Album 1", artworkURL: nil, duration: 200, source: .local, fileURL: nil, streamURL: nil),
    ]
}