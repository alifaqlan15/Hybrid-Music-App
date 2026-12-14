import Foundation

/// ViewModel untuk Carian - logik carian tempatan + streaming
@MainActor
final class SearchViewModel: ObservableObject {

    // MARK: - Published State

    @Published var searchText = ""
    @Published var localResults: [Track] = []
    @Published var streamingResults: [Track] = []
    @Published var recentSearches: [String] = []
    @Published var isSearching = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let libraryScanner: LibraryScannerService
    private let streamingService: StreamingServiceProtocol
    private let persistence: PersistenceService
    private let audioPlayer: AudioPlayerService

    private var searchTask: Task<Void, Never>?

    // MARK: - Init

    init(
        libraryScanner: LibraryScannerService,
        streamingService: StreamingServiceProtocol,
        persistence: PersistenceService,
        audioPlayer: AudioPlayerService
    ) {
        self.libraryScanner = libraryScanner
        self.streamingService = streamingService
        self.persistence = persistence
        self.audioPlayer = audioPlayer

        loadRecentSearches()
    }

    // MARK: - Awam Functions

    /// Kemas kini teks carian (dipanggil oleh View onChange)
    func updateSearchText(_ text: String) {
        searchText = text
        debouncedSearch(text)
    }

    /// Carian dengan debounce 300ms
    private func debouncedSearch(_ query: String) {
        searchTask?.cancel()

        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            localResults = []
            streamingResults = []
            isSearching = false
            return
        }

        isSearching = true

        searchTask = Task {
            // Carian tempatan (instan)
            let local = libraryScanner.searchTracks(query: query)
            await MainActor.run {
                self.localResults = local
            }

            // Carian streaming (async)
            do {
                let streaming = try await streamingService.search(query: query)
                if !Task.isCancelled {
                    await MainActor.run {
                        self.streamingResults = streaming
                        self.isSearching = false
                    }
                }
            } catch {
                if !Task.isCancelled {
                    await MainActor.run {
                        self.streamingResults = []
                        self.isSearching = false
                        self.errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }

    /// Main trek dari keputusan
    func playTrack(_ track: Track, source: TrackSource) {
        // Simpan ke carian terkini
        if !searchText.isEmpty {
            saveRecentSearch(searchText)
        }
        audioPlayer.play(track: track, source: source)
    }

    /// Muat carian terkini
    private func loadRecentSearches() {
        recentSearches = persistence.loadRecentSearches()
    }

    /// Simpan carian terkini
    private func saveRecentSearch(_ query: String) {
        persistence.saveRecentSearch(query)
        loadRecentSearches()
    }

    /// Padam carian terkini
    func clearRecentSearches() {
        persistence.clearRecentSearches()
        recentSearches = []
    }
}

// MARK: - Preview Helper

extension SearchViewModel {
    static var preview: SearchViewModel {
        let scanner = LibraryScannerService()
        scanner.tracks = MockData.localTracks

        let streaming = StreamingService()
        streaming.isAuthenticated = true

        let persistence = PersistenceService.preview
        let player = MockAudioPlayerService()

        return SearchViewModel(
            libraryScanner: scanner,
            streamingService: streaming,
            persistence: persistence,
            audioPlayer: player
        )
    }
}