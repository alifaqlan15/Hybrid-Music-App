import Foundation

/// Album model for organizing tracks
struct Album: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let artist: String
    let artworkURL: URL?
    let trackCount: Int
    let totalDuration: TimeInterval
    let releaseDate: Date?
    let source: TrackSource

    // MARK: - Computed Properties

    var displayTitle: String {
        title.isEmpty ? "Unknown Album" : title
    }

    var formattedDuration: String {
        TimeIntervalFormatter.format(totalDuration)
    }

    var formattedTrackCount: String {
        "\(trackCount) track\(trackCount == 1 ? "" : "s")"
    }
}

extension Album {
    static let mockAlbums: [Album] = [
        Album(id: "album-1", title: "Album One", artist: "Artist A", artworkURL: nil, trackCount: 10, totalDuration: 1800, releaseDate: nil, source: .local),
        Album(id: "album-2", title: "Album Two", artist: "Artist B", artworkURL: nil, trackCount: 12, totalDuration: 2100, releaseDate: nil, source: .local),
        Album(id: "album-3", title: "Album Three", artist: "Artist A", artworkURL: nil, trackCount: 8, totalDuration: 1500, releaseDate: nil, source: .local),
    ]
}