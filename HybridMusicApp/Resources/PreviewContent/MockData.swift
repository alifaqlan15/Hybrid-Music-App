import Foundation
import SwiftUI

/// Data tiruan untuk SwiftUI Previews dan pengujian simulator
/// Mengandungi data tempatan, streaming, senarai main, dan servis tiruan
enum MockData {
    // MARK: - Track Mocks

    static let localTracks: [Track] = [
        Track(
            id: "local-1",
            title: "Midnight Dreams",
            artist: "Luna Wave",
            album: "Nocturnal",
            artworkURL: nil,
            duration: 218,
            source: .local,
            fileURL: Bundle.main.url(forResource: "test-audio-1", withExtension: "mp3"),
            streamURL: nil
        ),
        Track(
            id: "local-2",
            title: "Electric Pulse",
            artist: "Neon Runner",
            album: "Synth City",
            artworkURL: nil,
            duration: 195,
            source: .local,
            fileURL: Bundle.main.url(forResource: "test-audio-2", withExtension: "mp3"),
            streamURL: nil
        ),
        Track(
            id: "local-3",
            title: "Ocean Breeze",
            artist: "Coastal Vibes",
            album: "Summer Memories",
            artworkURL: nil,
            duration: 243,
            source: .local,
            fileURL: Bundle.main.url(forResource: "test-audio-3", withExtension: "mp3"),
            streamURL: nil
        ),
        Track(
            id: "local-4",
            title: "Mountain High",
            artist: "Alpine Echo",
            album: "Peak Sounds",
            artworkURL: nil,
            duration: 167,
            source: .local,
            fileURL: Bundle.main.url(forResource: "test-audio-4", withExtension: "mp3"),
            streamURL: nil
        ),
        Track(
            id: "local-5",
            title: "Desert Wind",
            artist: "Sahara Sounds",
            album: "Dunes",
            artworkURL: nil,
            duration: 201,
            source: .local,
            fileURL: Bundle.main.url(forResource: "test-audio-5", withExtension: "mp3"),
            streamURL: nil
        )
    ]

    static let streamingTracks: [Track] = [
        Track(
            id: "stream-1",
            title: "Starlight Symphony",
            artist: "Orion Orchestra",
            album: "Cosmic Journey",
            artworkURL: URL(string: "https://picsum.photos/seed/stream1/300/300"),
            duration: 312,
            source: .streaming,
            fileURL: nil,
            streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/gear2/prog_index.m3u8")
        ),
        Track(
            id: "stream-2",
            title: "Neon Nights",
            artist: "City Lights",
            album: "Urban Dreams",
            artworkURL: URL(string: "https://picsum.photos/seed/stream2/300/300"),
            duration: 278,
            source: .streaming,
            fileURL: nil,
            streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/gear3/prog_index.m3u8")
        ),
        Track(
            id: "stream-3",
            title: "Golden Hour",
            artist: "Sunset Collective",
            album: "Warmth",
            artworkURL: URL(string: "https://picsum.photos/seed/stream3/300/300"),
            duration: 234,
            source: .streaming,
            fileURL: nil,
            streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/gear4/prog_index.m3u8")
        ),
        Track(
            id: "stream-4",
            title: "Arctic Lights",
            artist: "Nordic Aurora",
            album: "Polar Nights",
            artworkURL: URL(string: "https://picsum.photos/seed/stream4/300/300"),
            duration: 289,
            source: .streaming,
            fileURL: nil,
            streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/gear5/prog_index.m3u8")
        ),
        Track(
            id: "stream-5",
            title: "Tropical Escape",
            artist: "Island Breeze",
            album: "Paradise Found",
            artworkURL: URL(string: "https://picsum.photos/seed/stream5/300/300"),
            duration: 198,
            source: .streaming,
            fileURL: nil,
            streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/gear6/prog_index.m3u8")
        )
    ]

    // Semua lagu untuk carian seragam
    static let allTracks: [Track] = localTracks + streamingTracks

    // MARK: - Album Mocks

    static let albums: [Album] = [
        Album(
            id: "album-1",
            title: "Nocturnal",
            artist: "Luna Wave",
            artworkURL: URL(string: "https://picsum.photos/seed/album1/300/300"),
            trackCount: 12,
            releaseDate: Date(timeIntervalSince1970: 1672531200), // 2023-01-01
            tracks: Array(localTracks.prefix(3))
        ),
        Album(
            id: "album-2",
            title: "Synth City",
            artist: "Neon Runner",
            artworkURL: URL(string: "https://picsum.photos/seed/album2/300/300"),
            trackCount: 10,
            releaseDate: Date(timeIntervalSince1970: 1688169600), // 2023-07-01
            tracks: Array(localTracks.dropFirst(3).prefix(2))
        ),
        Album(
            id: "album-3",
            title: "Cosmic Journey",
            artist: "Orion Orchestra",
            artworkURL: URL(string: "https://picsum.photos/seed/album3/300/300"),
            trackCount: 8,
            releaseDate: Date(timeIntervalSince1970: 1704067200), // 2024-01-01
            tracks: Array(streamingTracks.prefix(2))
        ),
        Album(
            id: "album-4",
            title: "Urban Dreams",
            artist: "City Lights",
            artworkURL: URL(string: "https://picsum.photos/seed/album4/300/300"),
            trackCount: 14,
            releaseDate: Date(timeIntervalSince1970: 1719792000), // 2024-07-01
            tracks: Array(streamingTracks.dropFirst(2).prefix(2))
        )
    ]

    // MARK: - Artist Mocks

    static let artists: [Artist] = [
        Artist(
            id: "artist-1",
            name: "Luna Wave",
            artworkURL: URL(string: "https://picsum.photos/seed/artist1/300/300"),
            genres: ["Ambient", "Electronic", "Downtempo"],
            trackCount: 25,
            albumCount: 3
        ),
        Artist(
            id: "artist-2",
            name: "Neon Runner",
            artworkURL: URL(string: "https://picsum.photos/seed/artist2/300/300"),
            genres: ["Synthwave", "Retrowave", "Electronic"],
            trackCount: 18,
            albumCount: 2
        ),
        Artist(
            id: "artist-3",
            name: "Coastal Vibes",
            artworkURL: URL(string: "https://picsum.photos/seed/artist3/300/300"),
            genres: ["Chill", "Lo-fi", "Ambient"],
            trackCount: 32,
            albumCount: 4
        ),
        Artist(
            id: "artist-4",
            name: "Orion Orchestra",
            artworkURL: URL(string: "https://picsum.photos/seed/artist4/300/300"),
            genres: ["Classical", "Cinematic", "Ambient"],
            trackCount: 45,
            albumCount: 6
        )
    ]

    // MARK: - Playlist Mocks

    static let playlists: [Playlist] = [
        Playlist(
            id: "playlist-1",
            name: "Kegemaran Saya",
            description: "Lagu-lagu paling kerap dimainkan",
            artworkURL: nil,
            tracks: Array(allTracks.prefix(5)),
            createdAt: Date().addingTimeInterval(-86400 * 30),
            updatedAt: Date().addingTimeInterval(-86400),
            isSmartPlaylist: false
        ),
        Playlist(
            id: "playlist-2",
            name: "Chill Vibes",
            description: "Untuk masa santai dan belajar",
            artworkURL: URL(string: "https://picsum.photos/seed/playlist1/300/300"),
            tracks: Array(allTracks.filter { $0.duration < 250 }.prefix(4)),
            createdAt: Date().addingTimeInterval(-86400 * 14),
            updatedAt: Date().addingTimeInterval(-86400 * 2),
            isSmartPlaylist: false
        ),
        Playlist(
            id: "playlist-3",
            name: "Lagu Baru",
            description: "Tambahan terbaru ke library",
            artworkURL: nil,
            tracks: Array(streamingTracks.prefix(3)),
            createdAt: Date().addingTimeInterval(-86400 * 7),
            updatedAt: Date().addingTimeInterval(-86400),
            isSmartPlaylist: true
        ),
        Playlist(
            id: "playlist-4",
            name: "Workout Mix",
            description: "Tempo tinggi untuk bersenam",
            artworkURL: URL(string: "https://picsum.photos/seed/playlist2/300/300"),
            tracks: Array(localTracks.suffix(3)),
            createdAt: Date().addingTimeInterval(-86400 * 3),
            updatedAt: Date(),
            isSmartPlaylist: false
        )
    ]

    // MARK: - User Mock

    static let currentUser = User(
        id: "user-1",
        name: "Pengguna Simulator",
        email: "simulator@example.com",
        artworkURL: URL(string: "https://picsum.photos/seed/user1/200/200"),
        isSubscribed: true,
        subscriptionTier: .premium
    )

    // MARK: - Mock Services

    /// AudioPlayerService tiruan untuk previews
    @MainActor
    final class MockAudioPlayerService: ObservableObject, AudioPlayerProtocol {
        @Published var currentTrack: Track?
        @Published var playbackState: PlaybackState = .stopped
        @Published var currentTime: TimeInterval = 0
        @Published var duration: TimeInterval = 0
        @Published var queue: [Track] = []

        var onStateChange: ((PlaybackState) -> Void)?
        var onTimeUpdate: ((TimeInterval) -> Void)?

        private var timer: Timer?
        private var progressTimer: Timer?

        init() {
            // Tetapkan ke negara bermain untuk demo
            currentTrack = localTracks.first
            duration = localTracks.first?.duration ?? 0
            playbackState = .playing
            startProgressSimulation()
        }

        func play(track: Track, source: TrackSource) {
            currentTrack = track
            duration = track.duration
            currentTime = 0
            playbackState = .playing
            onStateChange?(.playing)
            startProgressSimulation()
            AppLogger.playback(.play, track: track.title)
        }

        func pause() {
            playbackState = .paused
            onStateChange?(.paused)
            stopProgressSimulation()
            AppLogger.playback(.pause, track: currentTrack?.title)
        }

        func resume() {
            playbackState = .playing
            onStateChange?(.playing)
            startProgressSimulation()
            AppLogger.playback(.resumed, track: currentTrack?.title)
        }

        func stop() {
            playbackState = .stopped
            currentTime = 0
            onStateChange?(.stopped)
            stopProgressSimulation()
        }

        func seek(to time: TimeInterval) {
            currentTime = min(max(time, 0), duration)
            onTimeUpdate?(currentTime)
            AppLogger.playback(.seek, track: currentTrack?.title, details: "to \(Int(currentTime))s")
        }

        func skipNext() {
            guard let current = currentTrack,
                  let index = allTracks.firstIndex(of: current),
                  index + 1 < allTracks.count else { return }
            let nextTrack = allTracks[index + 1]
            play(track: nextTrack, source: nextTrack.source)
            AppLogger.playback(.next, track: nextTrack.title)
        }

        func skipPrevious() {
            guard let current = currentTrack,
                  let index = allTracks.firstIndex(of: current),
                  index > 0 else { return }
            let prevTrack = allTracks[index - 1]
            play(track: prevTrack, source: prevTrack.source)
            AppLogger.playback(.previous, track: prevTrack.title)
        }

        func setQueue(_ tracks: [Track], startIndex: Int) {
            queue = tracks
            if startIndex < tracks.count {
                play(track: tracks[startIndex], source: tracks[startIndex].source)
            }
        }

        func addToQueue(_ track: Track) {
            queue.append(track)
        }

        func removeFromQueue(at index: Int) {
            guard index < queue.count else { return }
            queue.remove(at: index)
        }

        private func startProgressSimulation() {
            stopProgressSimulation()
            progressTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self = self else { return }
                    guard self.playbackState == .playing else { return }
                    self.currentTime += 0.5
                    if self.currentTime >= self.duration {
                        self.currentTime = self.duration
                        self.playbackState = .completed
                        self.onStateChange?(.completed)
                        self.stopProgressSimulation()
                        // Auto next
                        self.skipNext()
                    } else {
                        self.onTimeUpdate?(self.currentTime)
                    }
                }
            }
        }

        private func stopProgressSimulation() {
            progressTimer?.invalidate()
            progressTimer = nil
        }

        deinit {
            stopProgressSimulation()
        }
    }

    /// LibraryScannerService tiruan untuk previews
    @MainActor
    final class MockLibraryScannerService: ObservableObject, LibraryScannerProtocol {
        @Published var tracks: [Track] = localTracks
        @Published var albums: [Album] = albums
        @Published var artists: [Artist] = artists
        @Published var isScanning = false

        func scanLocalLibrary() async throws -> [Track] {
            isScanning = true
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5s delay
            isScanning = false
            AppLogger.libraryEvent(.scanCompleted, count: tracks.count)
            return tracks
        }

        func getAlbums() async -> [Album] {
            albums
        }

        func getArtists() async -> [Artist] {
            artists
        }
    }

    /// StreamingService tiruan untuk previews
    @MainActor
    final class MockStreamingService: ObservableObject, StreamingServiceProtocol {
        @Published var isAuthenticated = true
        @Published var currentUser: User? = currentUser

        func authenticate() async throws {
            try await Task.sleep(nanoseconds: 500_000_000)
            isAuthenticated = true
            currentUser = MockData.currentUser
            AppLogger.streamingEvent(.authSuccess)
        }

        func search(query: String) async throws -> [Track] {
            try await Task.sleep(nanoseconds: 300_000_000)
            let results = streamingTracks.filter {
                $0.title.localizedCaseInsensitiveContains(query) ||
                $0.artist.localizedCaseInsensitiveContains(query)
            }
            AppLogger.streamingEvent(.searchCompleted, details: "query: \"\(query)\", results: \(results.count)")
            return results
        }

        func getRecommendations() async throws -> [Track] {
            try await Task.sleep(nanoseconds: 500_000_000)
            return Array(streamingTracks.shuffled().prefix(5))
        }

        func getStreamURL(for track: Track) async throws -> URL {
            try await Task.sleep(nanoseconds: 200_000_000)
            guard let url = track.streamURL else {
                throw StreamingError.streamURLUnavailable
            }
            AppLogger.streamingEvent(.streamURLResolved, details: track.title)
            return url
        }
    }

    /// PersistenceService tiruan untuk previews
    final class MockPersistenceService: PersistenceServiceProtocol {
        private var playlists: [Playlist] = playlists
        private var recentSearches: [String] = ["luna", "neon", "chill", "workout"]

        func savePlaylists(_ playlists: [Playlist]) throws {
            self.playlists = playlists
            AppLogger.info("MockPersistence: Saved \(playlists.count) playlists", category: .persistence)
        }

        func loadPlaylists() throws -> [Playlist] {
            AppLogger.info("MockPersistence: Loaded \(playlists.count) playlists", category: .persistence)
            return playlists
        }

        func saveRecentSearches(_ searches: [String]) throws {
            recentSearches = searches
        }

        func loadRecentSearches() throws -> [String] {
            recentSearches
        }

        func clearRecentSearches() throws {
            recentSearches = []
        }
    }
}

// MARK: - Ralat Streaming Tiruan

enum StreamingError: LocalizedError {
    case streamURLUnavailable
    case authenticationRequired
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .streamURLUnavailable: return "URL streaming tidak tersedia"
        case .authenticationRequired: return "Perlu log masuk untuk streaming"
        case .networkError(let error): return "Ralat rangka: \(error.localizedDescription)"
        }
    }
}

// MARK: - Preview Helpers

extension MockData {
    /// Cipta environment lengkap untuk previews
    @MainActor
    static func previewEnvironment() -> (
        audioPlayer: MockAudioPlayerService,
        library: MockLibraryScannerService,
        streaming: MockStreamingService,
        persistence: MockPersistenceService
    ) {
        let audioPlayer = MockAudioPlayerService()
        let library = MockLibraryScannerService()
        let streaming = MockStreamingService()
        let persistence = MockPersistenceService()

        return (audioPlayer, library, streaming, persistence)
    }

    /// View modifier untuk memasang semua mock environment objects
    struct PreviewEnvironment: ViewModifier {
        let audioPlayer = MockAudioPlayerService()
        let library = MockLibraryScannerService()
        let streaming = MockStreamingService()
        let persistence = MockPersistenceService()

        func body(content: Content) -> some View {
            content
                .environmentObject(audioPlayer)
                .environmentObject(library)
                .environmentObject(streaming)
                .environmentObject(persistence)
        }
    }
}

extension View {
    func withMockEnvironment() -> some View {
        modifier(MockData.PreviewEnvironment())
    }
}

// MARK: - Preview

#Preview("MockData Sample") {
    List {
        Section("Lagu Tempatan") {
            ForEach(MockData.localTracks) { track in
                HStack {
                    Text(track.title)
                    Spacer()
                    Text(track.formattedDuration)
                        .foregroundStyle(.secondary)
                }
            }
        }

        Section("Lagu Streaming") {
            ForEach(MockData.streamingTracks) { track in
                HStack {
                    Text(track.title)
                    Spacer()
                    Text(track.formattedDuration)
                        .foregroundStyle(.secondary)
                }
            }
        }

        Section("Album") {
            ForEach(MockData.albums) { album in
                HStack {
                    Text(album.title)
                    Spacer()
                    Text("\(album.trackCount) lagu")
                        .foregroundStyle(.secondary)
                }
            }
        }

        Section("Artis") {
            ForEach(MockData.artists) { artist in
                HStack {
                    Text(artist.name)
                    Spacer()
                    Text("\(artist.trackCount) lagu")
                        .foregroundStyle(.secondary)
                }
            }
        }

        Section("Senarai Main") {
            ForEach(MockData.playlists) { playlist in
                HStack {
                    Text(playlist.name)
                    Spacer()
                    Text("\(playlist.tracks.count) lagu")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    .withMockEnvironment()
}