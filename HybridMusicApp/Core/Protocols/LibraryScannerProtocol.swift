import Foundation

/// Protocol for scanning and accessing the local music library
protocol LibraryScannerProtocol: AnyObject, ObservableObject {
    // MARK: - Published State

    /// All tracks in the library
    var tracks: [Track] { get }

    /// All albums in the library
    var albums: [Album] { get }

    /// All artists in the library
    var artists: [Artist] { get }

    /// Whether a scan is currently in progress
    var isScanning: Bool { get }

    /// Any error that occurred during scanning
    var scanError: Error? { get }

    // MARK: - Scanning

    /// Scan the local music library
    /// Returns all tracks found
    func scanLocalLibrary() async throws -> [Track]

    /// Refresh the library (re-scan)
    func refreshLibrary() async throws

    // MARK: - Queries

    /// Get all albums (computed from tracks)
    func getAlbums() async -> [Album]

    /// Get all artists (computed from tracks)
    func getArtists() async -> [Artist]

    /// Get tracks for a specific album
    func getTracks(for album: Album) -> [Track]

    /// Get tracks for a specific artist
    func getTracks(for artist: Artist) -> [Track]

    /// Search tracks locally
    func searchTracks(query: String) -> [Track]

    // MARK: - Permissions

    /// Check if we have permission to access the media library
    var hasLibraryPermission: Bool { get }

    /// Request permission to access the media library
    func requestLibraryPermission() async -> Bool
}