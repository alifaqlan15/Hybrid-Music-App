import Foundation

/// Servis persistens untuk menyimpan senarai main
/// Menggunakan UserDefaults untuk kesederhanaan (boleh ditukar ke CoreData nanti)
@MainActor
final class PersistenceService: ObservableObject {

    private let playlistsKey = "saved_playlists"
    private let recentSearchesKey = "recent_searches"

    // MARK: - Senarai Main

    /// Muat semua senarai main
    func loadPlaylists() -> [Playlist] {
        guard let data = UserDefaults.standard.data(forKey: playlistsKey) else {
            return []
        }

        do {
            let playlists = try JSONDecoder().decode([Playlist].self, from: data)
            return playlists.sorted { $0.updatedAt > $1.updatedAt }
        } catch {
            print("❌ Ralat muat senarai main: \(error)")
            return []
        }
    }

    /// Simpan senarai main
    func savePlaylists(_ playlists: [Playlist]) {
        do {
            let data = try JSONEncoder().encode(playlists)
            UserDefaults.standard.set(data, forKey: playlistsKey)
        } catch {
            print("❌ Ralat simpan senarai main: \(error)")
        }
    }

    /// Tambah senarai main baharu
    func addPlaylist(_ playlist: Playlist) {
        var playlists = loadPlaylists()
        playlists.append(playlist)
        savePlaylists(playlists)
    }

    /// Kemas kini senarai main
    func updatePlaylist(_ playlist: Playlist) {
        var playlists = loadPlaylists()
        if let index = playlists.firstIndex(where: { $0.id == playlist.id }) {
            playlists[index] = playlist
            savePlaylists(playlists)
        }
    }

    /// Padam senarai main
    func deletePlaylist(_ playlist: Playlist) {
        var playlists = loadPlaylists()
        playlists.removeAll { $0.id == playlist.id }
        savePlaylists(playlists)
    }

    /// Tambah trek ke senarai main
    func addTrackToPlaylist(playlistID: String, trackID: String) {
        var playlists = loadPlaylists()
        if let index = playlists.firstIndex(where: { $0.id == playlistID }) {
            playlists[index].addTrack(trackID)
            savePlaylists(playlists)
        }
    }

    /// Buang trek dari senarai main
    func removeTrackFromPlaylist(playlistID: String, trackID: String) {
        var playlists = loadPlaylists()
        if let index = playlists.firstIndex(where: { $0.id == playlistID }) {
            playlists[index].removeTrack(trackID)
            savePlaylists(playlists)
        }
    }

    /// Susun semula trek dalam senarai main
    func reorderTracksInPlaylist(playlistID: String, from: IndexSet, to: Int) {
        var playlists = loadPlaylists()
        if let index = playlists.firstIndex(where: { $0.id == playlistID }) {
            playlists[index].trackIDs.move(fromOffsets: from, toOffset: to)
            playlists[index].updatedAt = Date()
            savePlaylists(playlists)
        }
    }

    // MARK: - Carian Terkini

    /// Muat carian terkini (maks 10)
    func loadRecentSearches() -> [String] {
        UserDefaults.standard.stringArray(forKey: recentSearchesKey) ?? []
    }

    /// Simpan carian terkini
    func saveRecentSearch(_ query: String) {
        var searches = loadRecentSearches()
        searches.removeAll { $0.lowercased() == query.lowercased() }
        searches.insert(query, at: 0)
        if searches.count > 10 { searches = Array(searches.prefix(10)) }
        UserDefaults.standard.set(searches, forKey: recentSearchesKey)
    }

    /// Padam carian terkini
    func clearRecentSearches() {
        UserDefaults.standard.removeObject(forKey: recentSearchesKey)
    }
}

// MARK: - Preview Helper

extension PersistenceService {
    static var preview: PersistenceService {
        let service = PersistenceService()
        // Simpan data ujian
        service.savePlaylists(Playlist.mockPlaylists)
        return service
    }
}