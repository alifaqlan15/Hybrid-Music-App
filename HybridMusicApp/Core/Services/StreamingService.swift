import Foundation
import Combine

/// Mock streaming service for simulator testing and previews
/// In Phase 5, this will be replaced with a real API integration
@MainActor
final class StreamingService: ObservableObject, StreamingServiceProtocol {

    // MARK: - Published State

    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    @Published var isAuthenticating: Bool = false
    @Published var authError: Error?

    // MARK: - Mock Data

    private let mockTracks: [Track] = MockData.streamingTracks
    private let mockAlbums: [Album] = MockData.streamingAlbums
    private let mockArtists: [Artist] = MockData.streamingArtists
    private let mockPlaylists: [Playlist] = MockData.streamingPlaylists

    // MARK: - Authentication

    func authenticate() async throws {
        isAuthenticating = true
        authError = nil
        defer { isAuthenticating = false }

        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000)

        // Simulate successful auth
        isAuthenticated = true
        currentUser = User(
            id: "user-1",
            name: "Simulator User",
            email: "user@example.com",
            profileImageURL: nil,
            subscriptionTier: .premium
        )
    }

    func signOut() {
        isAuthenticated = false
        currentUser = nil
        authError = nil
    }

    func refreshToken() async throws {
        // Mock implementation - just succeed
        try await Task.sleep(nanoseconds: 500_000_000)
    }

    // MARK: - Content

    func search(query: String) async throws -> [Track] {
        try await Task.sleep(nanoseconds: 500_000_000)

        let lowercaseQuery = query.lowercased()
        return mockTracks.filter { track in
            track.title.lowercased().contains(lowercaseQuery) ||
            track.artist.lowercased().contains(lowercaseQuery) ||
            track.album?.lowercased().contains(lowercaseQuery) == true
        }
    }

    func getRecommendations() async throws -> [Track] {
        try await Task.sleep(nanoseconds: 500_000_000)
        return Array(mockTracks.shuffled().prefix(10))
    }

    func getNewReleases() async throws -> [Track] {
        try await Task.sleep(nanoseconds: 500_000_000)
        return Array(mockTracks.shuffled().prefix(10))
    }

    func getFeaturedPlaylists() async throws -> [Playlist] {
        try await Task.sleep(nanoseconds: 500_000_000)
        return mockPlaylists
    }

    func getTrack(id: String) async throws -> Track? {
        try await Task.sleep(nanoseconds: 300_000_000)
        return mockTracks.first { $0.id == id }
    }

    func getAlbum(id: String) async throws -> Album? {
        try await Task.sleep(nanoseconds: 300_000_000)
        return mockAlbums.first { $0.id == id }
    }

    func getArtist(id: String) async throws -> Artist? {
        try await Task.sleep(nanoseconds: 300_000_000)
        return mockArtists.first { $0.id == id }
    }

    // MARK: - Playback

    func getStreamURL(for track: Track) async throws -> URL {
        try await Task.sleep(nanoseconds: 300_000_000)

        // Return Apple's public test HLS stream for simulator testing
        // This is a real working stream from Apple's developer CDN
        return URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/gear2/prog_index.m3u8")!
    }

    func getStreamURL(forTrackID trackID: String) async throws -> URL {
        guard let track = mockTracks.first(where: { $0.id == trackID }) else {
            throw AudioPlayerError.noStreamURL
        }
        return try await getStreamURL(for: track)
    }

    // MARK: - User Library (Mock)

    func getSavedTracks() async throws -> [Track] {
        try await Task.sleep(nanoseconds: 300_000_000)
        return Array(mockTracks.shuffled().prefix(20))
    }

    func getSavedAlbums() async throws -> [Album] {
        try await Task.sleep(nanoseconds: 300_000_000)
        return Array(mockAlbums.shuffled().prefix(10))
    }

    func getUserPlaylists() async throws -> [Playlist] {
        try await Task.sleep(nanoseconds: 300_000_000)
        return mockPlaylists
    }

    func saveTrack(_ track: Track) async throws {
        try await Task.sleep(nanoseconds: 300_000_000)
        // Mock - just succeed
    }

    func removeTrack(_ track: Track) async throws {
        try await Task.sleep(nanoseconds: 300_000_000)
        // Mock - just succeed
    }
}