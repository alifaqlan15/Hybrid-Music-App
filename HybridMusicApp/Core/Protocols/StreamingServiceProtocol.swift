import Foundation

/// Protocol for streaming service integration
/// Allows mocking for tests and previews
protocol StreamingServiceProtocol: AnyObject, ObservableObject {
    // MARK: - Published State

    /// Whether user is authenticated
    var isAuthenticated: Bool { get }

    /// Current user info (if authenticated)
    var currentUser: User? { get }

    /// Whether an auth operation is in progress
    var isAuthenticating: Bool { get }

    /// Any authentication error
    var authError: Error? { get }

    // MARK: - Authentication

    /// Authenticate with the streaming service
    func authenticate() async throws

    /// Sign out the current user
    func signOut()

    /// Refresh authentication token
    func refreshToken() async throws

    // MARK: - Content

    /// Search the streaming catalog
    func search(query: String) async throws -> [Track]

    /// Get personalized recommendations
    func getRecommendations() async throws -> [Track]

    /// Get new releases
    func getNewReleases() async throws -> [Track]

    /// Get featured playlists
    func getFeaturedPlaylists() async throws -> [Playlist]

    /// Get track details
    func getTrack(id: String) async throws -> Track?

    /// Get album details
    func getAlbum(id: String) async throws -> Album?

    /// Get artist details
    func getArtist(id: String) async throws -> Artist?

    // MARK: - Playback

    /// Get a playable stream URL for a track
    /// This resolves the actual audio stream URL
    func getStreamURL(for track: Track) async throws -> URL

    /// Get stream URL by track ID
    func getStreamURL(forTrackID trackID: String) async throws -> URL

    // MARK: - User Library

    /// Get user's saved tracks
    func getSavedTracks() async throws -> [Track]

    /// Get user's saved albums
    func getSavedAlbums() async throws -> [Album]

    /// Get user's playlists
    func getUserPlaylists() async throws -> [Playlist]

    /// Save a track to user's library
    func saveTrack(_ track: Track) async throws

    /// Remove a track from user's library
    func removeTrack(_ track: Track) async throws
}

/// Basic user model for streaming service
struct User: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let email: String?
    let profileImageURL: URL?
    let subscriptionTier: SubscriptionTier

    enum SubscriptionTier: String, Codable {
        case free
        case premium
        case family
        case student
    }
}