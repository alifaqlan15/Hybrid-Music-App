import Foundation

/// User-created playlist containing ordered tracks
struct Playlist: Identifiable, Hashable, Codable {
    let id: String
    var name: String
    var trackIDs: [String]  // Ordered track IDs
    let createdAt: Date
    var updatedAt: Date
    var artworkURL: URL?    // Optional custom artwork

    // MARK: - Computed Properties

    var trackCount: Int {
        trackIDs.count
    }

    var formattedTrackCount: String {
        "\(trackCount) track\(trackCount == 1 ? "" : "s")"
    }

    var displayName: String {
        name.isEmpty ? "Untitled Playlist" : name
    }

    // MARK: - Mutating Methods

    mutating func addTrack(_ trackID: String) {
        guard !trackIDs.contains(trackID) else { return }
        trackIDs.append(trackID)
        updatedAt = Date()
    }

    mutating func removeTrack(_ trackID: String) {
        trackIDs.removeAll { $0 == trackID }
        updatedAt = Date()
    }

    mutating func moveTrack(from sourceIndex: Int, to destinationIndex: Int) {
        guard sourceIndex != destinationIndex,
              trackIDs.indices.contains(sourceIndex),
              trackIDs.indices.contains(destinationIndex) else { return }
        let track = trackIDs.remove(at: sourceIndex)
        trackIDs.insert(track, at: destinationIndex)
        updatedAt = Date()
    }

    mutating func rename(to newName: String) {
        name = newName
        updatedAt = Date()
    }
}

extension Playlist {
    static func create(name: String, trackIDs: [String] = []) -> Playlist {
        let now = Date()
        return Playlist(
            id: UUID().uuidString,
            name: name,
            trackIDs: trackIDs,
            createdAt: now,
            updatedAt: now,
            artworkURL: nil
        )
    }

    static let mockPlaylists: [Playlist] = [
        Playlist(id: "playlist-1", name: "Favorites", trackIDs: ["1", "3", "5"], createdAt: Date().addingTimeInterval(-86400 * 7), updatedAt: Date(), artworkURL: nil),
        Playlist(id: "playlist-2", name: "Workout", trackIDs: ["2", "4"], createdAt: Date().addingTimeInterval(-86400 * 3), updatedAt: Date(), artworkURL: nil),
        Playlist(id: "playlist-3", name: "Chill", trackIDs: ["1", "2"], createdAt: Date().addingTimeInterval(-86400), updatedAt: Date(), artworkURL: nil),
    ]
}