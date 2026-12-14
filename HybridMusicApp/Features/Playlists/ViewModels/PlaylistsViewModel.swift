import Foundation

/// ViewModel untuk mengurus senarai main
/// Menangani logik perniagaan, View hanya papar data
@MainActor
final class PlaylistsViewModel: ObservableObject {

    // MARK: - Published State

    @Published var playlists: [Playlist] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let persistence: PersistenceService

    // MARK: - Init

    init(persistence: PersistenceService) {
        self.persistence = persistence
    }

    // MARK: - Awam Functions

    /// Muat semua senarai main dari storan
    func loadPlaylists() async {
        isLoading = true
        errorMessage = nil

        // Simulasi penangguhan ringan untuk UX
        try? await Task.sleep(nanoseconds: 200_000_000)

        playlists = persistence.loadPlaylists()
        isLoading = false
    }

    /// Cipta senarai main baharu
    func createPlaylist(name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let playlist = Playlist.create(name: trimmedName)
        persistence.addPlaylist(playlist)
        playlists.insert(playlist, at: 0)
    }

    /// Padam senarai main
    func deletePlaylist(_ playlist: Playlist) {
        persistence.deletePlaylist(playlist)
        playlists.removeAll { $0.id == playlist.id }
    }

    /// Tambah trek ke senarai main
    func addTrackToPlaylist(_ playlistID: String, trackID: String) {
        persistence.addTrackToPlaylist(playlistID: playlistID, trackID: trackID)
        // Kemas kini ViewModel
        if let index = playlists.firstIndex(where: { $0.id == playlistID }) {
            playlists[index].addTrack(trackID)
        }
    }

    /// Buang trek dari senarai main
    func removeTrackFromPlaylist(_ playlistID: String, trackID: String) {
        persistence.removeTrackFromPlaylist(playlistID: playlistID, trackID: trackID)
        if let index = playlists.firstIndex(where: { $0.id == playlistID }) {
            playlists[index].removeTrack(trackID)
        }
    }

    /// Susun semula trek dalam senarai main
    func reorderTracksInPlaylist(_ playlistID: String, from: IndexSet, to: Int) {
        persistence.reorderTracksInPlaylist(playlistID: playlistID, from: from, to: to)
        if let index = playlists.firstIndex(where: { $0.id == playlistID }) {
            playlists[index].trackIDs.move(fromOffsets: from, toOffset: to)
            playlists[index].updatedAt = Date()
        }
    }

    /// Ganti nama senarai main
    func renamePlaylist(_ playlist: Playlist, to newName: String) {
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        var updatedPlaylist = playlist
        updatedPlaylist.rename(to: trimmedName)
        persistence.updatePlaylist(updatedPlaylist)

        if let index = playlists.firstIndex(where: { $0.id == playlist.id }) {
            playlists[index] = updatedPlaylist
        }
    }
}

// MARK: - Preview Helper

extension PlaylistsViewModel {
    static var preview: PlaylistsViewModel {
        let vm = PlaylistsViewModel(persistence: .preview)
        vm.playlists = Playlist.mockPlaylists
        return vm
    }
}