import SwiftUI

/// Paparan Senarai Main - Tab 4
/// Senarai main pengguna, buat baharu, edit
struct PlaylistsView: View {
    @EnvironmentObject private var playlistsVM: PlaylistsViewModel
    @EnvironmentObject private var audioPlayer: AudioPlayerService
    @EnvironmentObject private var libraryScanner: LibraryScannerService
    @State private var showCreatePlaylist = false

    var body: some View {
        NavigationStack {
            Group {
                if playlistsVM.playlists.isEmpty {
                    // Keadaan kosong
                    ContentUnavailableView {
                        Label("Tiada Senarai Main", systemImage: "music.note.house")
                    } description: {
                        Text("Cipta senarai main pertama anda untuk mengumpulkan lagu kegemaran.")
                    } actions: {
                        Button("Cipta Senarai Main") {
                            showCreatePlaylist = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    // Senarai senarai main
                    List {
                        ForEach(playlistsVM.playlists) { playlist in
                            NavigationLink {
                                PlaylistDetailView(playlist: playlist)
                            } label: {
                                PlaylistRowView(playlist: playlist)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    playlistsVM.deletePlaylist(playlist)
                                } label: {
                                    Label("Padam", systemImage: "trash")
                                }

                                Button {
                                    // TODO: Edit nama
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.orange)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                playlistsVM.deletePlaylist(playlistsVM.playlists[index])
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Senarai Main")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreatePlaylist = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showCreatePlaylist) {
                CreatePlaylistView()
            }
            .task {
                await playlistsVM.loadPlaylists()
            }
        }
    }
}

// Baris senarai main
struct PlaylistRowView: View {
    let playlist: Playlist

    var body: some View {
        HStack(spacing: 12) {
            // Artwork / Ikon
            if let artworkURL = playlist.artworkURL {
                AsyncImage(url: artworkURL) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.pink.opacity(0.2))
                    .overlay {
                        Image(systemName: "music.note.list")
                            .font(.title2)
                            .foregroundStyle(.pink)
                    }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            // Maklumat
            VStack(alignment: .leading, spacing: 2) {
                Text(playlist.displayName)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)

                Text(playlist.formattedTrackCount)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Butang main
            Button {
                // TODO: Main senarai main
            } label: {
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.pink)
            }
        }
        .padding(.vertical, 4)
    }
}

// Paparan detail senarai main
struct PlaylistDetailView: View {
    let playlist: Playlist
    @EnvironmentObject private var playlistsVM: PlaylistsViewModel
    @EnvironmentObject private var libraryScanner: LibraryScannerService
    @EnvironmentObject private var audioPlayer: AudioPlayerService
    @State private var showAddTracks = false

    // Dapatkan trek berdasarkan ID
    private var tracks: [Track] {
        playlist.trackIDs.compactMap { id in
            libraryScanner.tracks.first { $0.id == id }
        }
    }

    var body: some View {
        List {
            if tracks.isEmpty {
                ContentUnavailableView {
                    Label("Senarai Main Kosong", systemImage: "music.note.list")
                } description: {
                    Text("Tambah lagu untuk memulakan.")
                } actions: {
                    Button("Tambah Lagu") {
                        showAddTracks = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(tracks) { track in
                    TrackRowView(track: track)
                        .onTapGesture {
                            audioPlayer.play(track: track, source: track.source)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                playlistsVM.removeTrackFromPlaylist(playlist.id, trackID: track.id)
                            } label: {
                                Label("Buang", systemImage: "minus.circle")
                            }
                        }
                }
                .onMove { from, to in
                    playlistsVM.reorderTracksInPlaylist(playlist.id, from: from, to: to)
                }
            }
        }
        .navigationTitle(playlist.displayName)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("Tambah Lagu", systemImage: "plus") {
                        showAddTracks = true
                    }
                    Button("Main Semua", systemImage: "play.fill") {
                        if let firstTrack = tracks.first {
                            audioPlayer.setQueue(tracks, startingAt: 0)
                        }
                    }
                    Button("Acak Main", systemImage: "shuffle") {
                        let shuffled = tracks.shuffled()
                        if let firstTrack = shuffled.first {
                            audioPlayer.setQueue(shuffled, startingAt: 0)
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showAddTracks) {
            AddToPlaylistSheet(playlist: playlist)
        }
    }
}

// Borang cipta senarai main
struct CreatePlaylistView: View {
    @EnvironmentObject private var playlistsVM: PlaylistsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Maklumat Senarai Main") {
                    TextField("Nama Senarai Main", text: $name)
                }
            }
            .navigationTitle("Senarai Main Baharu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Cipta") {
                        playlistsVM.createPlaylist(name: name)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// Sheet tambah trek ke senarai main
struct AddToPlaylistSheet: View {
    let playlist: Playlist
    @EnvironmentObject private var playlistsVM: PlaylistsViewModel
    @EnvironmentObject private var libraryScanner: LibraryScannerService
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    // Trek yang belum dalam senarai main
    private var availableTracks: [Track] {
        let existingIDs = Set(playlist.trackIDs)
        return libraryScanner.tracks
            .filter { !existingIDs.contains($0.id) }
            .filter { searchText.isEmpty || $0.title.localizedCaseInsensitiveContains(searchText) || $0.artist.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                if availableTracks.isEmpty {
                    ContentUnavailableView("Tiada Lagu Tersedia", systemImage: "music.note")
                } else {
                    ForEach(availableTracks) { track in
                        TrackRowView(track: track)
                            .onTapGesture {
                                playlistsVM.addTrackToPlaylist(playlist.id, trackID: track.id)
                                dismiss()
                            }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Cari lagu...")
            .navigationTitle("Tambah ke \"\(playlist.displayName)\"")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Preview

#Preview("Kosong") {
    PlaylistsView()
        .environmentObject(PlaylistsViewModel(persistence: PersistenceService()))
        .environmentObject(AudioPlayerService(streamingService: StreamingService()))
        .environmentObject(LibraryScannerService())
}

#Preview("Dengan Data") {
    PlaylistsView()
        .environmentObject({
            let vm = PlaylistsViewModel(persistence: PersistenceService())
            vm.playlists = Playlist.mockPlaylists
            return vm
        }())
        .environmentObject(AudioPlayerService(streamingService: StreamingService()))
        .environmentObject({
            let scanner = LibraryScannerService()
            scanner.tracks = Track.mockTracks
            return scanner
        }())
}