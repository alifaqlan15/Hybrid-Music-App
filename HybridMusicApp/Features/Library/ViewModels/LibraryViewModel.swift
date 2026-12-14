import Foundation

/// ViewModel untuk Library - menangani logik library tempatan
@MainActor
final class LibraryViewModel: ObservableObject {

    // MARK: - Published State

    @Published var selectedSection = 0  // 0: Lagu, 1: Album, 2: Artis
    @Published var searchText = ""
    @Published var filteredTracks: [Track] = []

    // MARK: - Dependencies

    private let libraryScanner: LibraryScannerService
    private let audioPlayer: AudioPlayerService

    // MARK: - Init

    init(libraryScanner: LibraryScannerService, audioPlayer: AudioPlayerService) {
        self.libraryScanner = libraryScanner
        self.audioPlayer = audioPlayer
    }

    // MARK: - Awam Functions

    /// Mulakan imbasan library
    func scanLibrary() async {
        do {
            try await libraryScanner.scanLocalLibrary()
        } catch {
            print("❌ Ralat imbas library: \(error)")
        }
    }

    /// Segarkan library
    func refreshLibrary() async {
        try? await libraryScanner.refreshLibrary()
    }

    /// Carian tempatan
    func searchLocal(query: String) {
        searchText = query
        if query.isEmpty {
            filteredTracks = []
        } else {
            filteredTracks = libraryScanner.searchTracks(query: query)
        }
    }

    /// Main trek
    func playTrack(_ track: Track) {
        audioPlayer.play(track: track, source: track.source)
    }

    /// Dapatkan trek untuk album
    func tracksForAlbum(_ album: Album) -> [Track] {
        libraryScanner.getTracks(for: album)
    }

    /// Dapatkan trek untuk artis
    func tracksForArtist(_ artist: Artist) -> [Track] {
        libraryScanner.getTracks(for: artist)
    }
}

// MARK: - Preview Helper

extension LibraryViewModel {
    static var preview: LibraryViewModel {
        let scanner = LibraryScannerService()
        scanner.tracks = MockData.localTracks
        scanner.albums = MockData.streamingAlbums.map { Album(id: $0.id, title: $0.title, artist: $0.artist, artworkURL: $0.artworkURL, trackCount: $0.trackCount, totalDuration: $0.totalDuration, releaseDate: $0.releaseDate, source: .local) }
        scanner.artists = MockData.streamingArtists.map { Artist(id: $0.id, name: $0.name, trackCount: $0.trackCount, albumCount: $0.albumCount, source: .local) }

        let player = MockAudioPlayerService()

        return LibraryViewModel(libraryScanner: scanner, audioPlayer: player)
    }
}