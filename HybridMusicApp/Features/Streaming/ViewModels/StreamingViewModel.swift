import Foundation

/// ViewModel untuk Streaming - logik jelajah katalog streaming
@MainActor
final class StreamingViewModel: ObservableObject {

    // MARK: - Published State

    @Published var recommendations: [Track] = []
    @Published var newReleases: [Track] = []
    @Published var featuredPlaylists: [Playlist] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let streamingService: StreamingServiceProtocol
    private let audioPlayer: AudioPlayerService

    // MARK: - Init

    init(streamingService: StreamingServiceProtocol, audioPlayer: AudioPlayerService) {
        self.streamingService = streamingService
        self.audioPlayer = audioPlayer
    }

    // MARK: - Awam Functions

    /// Muat kandungan utama (rekomendasi, new releases, dll.)
    func loadContent() async {
        guard streamingService.isAuthenticated else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let recs = streamingService.getRecommendations()
            async let releases = streamingService.getNewReleases()
            async let playlists = streamingService.getFeaturedPlaylists()

            let (recResults, releaseResults, playlistResults) = try await (recs, releases, playlists)

            await MainActor.run {
                self.recommendations = recResults
                self.newReleases = releaseResults
                self.featuredPlaylists = playlistResults
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    /// Muat semula kandungan (pull-to-refresh)
    func refresh() async {
        await loadContent()
    }

    /// Main trek
    func playTrack(_ track: Track) {
        Task {
            do {
                try await audioPlayer.play(track: track, source: .streaming)
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    /// Log masuk
    func signIn() async {
        do {
            try await streamingService.authenticate()
            await loadContent()
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    /// Log keluar
    func signOut() {
        streamingService.signOut()
        recommendations = []
        newReleases = []
        featuredPlaylists = []
    }
}

// MARK: - Preview Helper

extension StreamingViewModel {
    static var preview: StreamingViewModel {
        let streaming = StreamingService()
        streaming.isAuthenticated = true

        let player = MockAudioPlayerService()

        let vm = StreamingViewModel(streamingService: streaming, audioPlayer: player)
        vm.recommendations = MockData.streamingTracks
        vm.newReleases = MockData.streamingTracks
        vm.featuredPlaylists = MockData.streamingPlaylists

        return vm
    }

    static var previewUnauthenticated: StreamingViewModel {
        let streaming = StreamingService()
        let player = MockAudioPlayerService()
        return StreamingViewModel(streamingService: streaming, audioPlayer: player)
    }
}