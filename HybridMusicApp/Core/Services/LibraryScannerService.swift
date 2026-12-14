import Foundation
import MediaPlayer

/// Mock library scanner for simulator testing and previews
/// In Phase 2, this will be replaced with real MPMediaQuery integration
@MainActor
final class LibraryScannerService: ObservableObject, LibraryScannerProtocol {

    // MARK: - Published State

    @Published var tracks: [Track] = []
    @Published var albums: [Album] = []
    @Published var artists: [Artist] = []
    @Published var isScanning: Bool = false
    @Published var scanError: Error?

    // MARK: - Permissions

    var hasLibraryPermission: Bool {
        MPMediaLibrary.authorizationStatus() == .authorized
    }

    func requestLibraryPermission() async -> Bool {
        let status = MPMediaLibrary.authorizationStatus()
        if status == .notDetermined {
            return await withCheckedContinuation { continuation in
                MPMediaLibrary.requestAuthorization { newStatus in
                    continuation.resume(returning: newStatus == .authorized)
                }
            }
        }
        return status == .authorized
    }

    // MARK: - Scanning (Mock Implementation)

    func scanLocalLibrary() async throws -> [Track] {
        isScanning = true
        scanError = nil
        defer { isScanning = false }

        // Simulate scanning delay
        try await Task.sleep(nanoseconds: 1_000_000_000)

        // Return mock data for simulator testing
        tracks = MockData.localTracks
        albums = computeAlbums(from: tracks)
        artists = computeArtists(from: tracks)

        return tracks
    }

    func refreshLibrary() async throws {
        _ = try await scanLocalLibrary()
    }

    // MARK: - Queries

    func getAlbums() async -> [Album] {
        if albums.isEmpty {
            _ = try? await scanLocalLibrary()
        }
        return albums
    }

    func getArtists() async -> [Artist] {
        if artists.isEmpty {
            _ = try? await scanLocalLibrary()
        }
        return artists
    }

    func getTracks(for album: Album) -> [Track] {
        tracks.filter { $0.album == album.title }
    }

    func getTracks(for artist: Artist) -> [Track] {
        tracks.filter { $0.artist == artist.name }
    }

    func searchTracks(query: String) -> [Track] {
        let lowercaseQuery = query.lowercased()
        return tracks.filter { track in
            track.title.lowercased().contains(lowercaseQuery) ||
            track.artist.lowercased().contains(lowercaseQuery) ||
            track.album?.lowercased().contains(lowercaseQuery) == true
        }
    }

    // MARK: - Helpers

    private func computeAlbums(from tracks: [Track]) -> [Album] {
        let grouped = Dictionary(grouping: tracks) { $0.album ?? "Unknown Album" }
        return grouped.map { (title, albumTracks) in
            let artist = albumTracks.first?.artist ?? "Unknown Artist"
            let totalDuration = albumTracks.reduce(0) { $0 + $1.duration }
            return Album(
                id: "album-\(title.lowercased().replacingOccurrences(of: " ", with: "-"))",
                title: title,
                artist: artist,
                artworkURL: albumTracks.first?.artworkURL,
                trackCount: albumTracks.count,
                totalDuration: totalDuration,
                releaseDate: nil,
                source: .local
            )
        }.sorted { $0.title < $1.title }
    }

    private func computeArtists(from tracks: [Track]) -> [Artist] {
        let grouped = Dictionary(grouping: tracks) { $0.artist }
        return grouped.map { (name, artistTracks) in
            let albums = Set(artistTracks.compactMap { $0.album })
            return Artist(
                id: "artist-\(name.lowercased().replacingOccurrences(of: " ", with: "-"))",
                name: name,
                trackCount: artistTracks.count,
                albumCount: albums.count,
                source: .local
            )
        }.sorted { $0.name < $1.name }
    }
}