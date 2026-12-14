import Foundation

/// Artist model for organizing tracks and albums
struct Artist: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let trackCount: Int
    let albumCount: Int
    let source: TrackSource

    var displayName: String {
        name.isEmpty ? "Unknown Artist" : name
    }

    var formattedTrackCount: String {
        "\(trackCount) track\(trackCount == 1 ? "" : "s")"
    }

    var formattedAlbumCount: String {
        "\(albumCount) album\(albumCount == 1 ? "" : "s")"
    }
}

extension Artist {
    static let mockArtists: [Artist] = [
        Artist(id: "artist-1", name: "Artist A", trackCount: 15, albumCount: 2, source: .local),
        Artist(id: "artist-2", name: "Artist B", trackCount: 12, albumCount: 2, source: .local),
        Artist(id: "artist-3", name: "Artist C", trackCount: 8, albumCount: 1, source: .local),
    ]
}