import SwiftUI

/// Paparan Library - Tab 1
/// Menunjukkan senarai lagu, album, artis tempatan
struct LibraryView: View {
    @EnvironmentObject private var libraryScanner: LibraryScannerService
    @EnvironmentObject private var audioPlayer: AudioPlayerService
    @State private var selectedSection = 0

    private let sections = ["Lagu", "Album", "Artis"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Picker bahagian
                Picker("Bahagian", selection: $selectedSection) {
                    ForEach(0..<sections.count, id: \.self) { index in
                        Text(sections[index]).tag(index)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                // Kandungan mengikut bahagian dipilih
                Group {
                    switch selectedSection {
                    case 0:
                        TracksListView()
                    case 1:
                        AlbumsGridView()
                    case 2:
                        ArtistsListView()
                    default:
                        TracksListView()
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: selectedSection)
            }
            .navigationTitle("Library")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { try? await libraryScanner.scanLocalLibrary() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(libraryScanner.isScanning)
                }
            }
            .overlay {
                if libraryScanner.isScanning {
                    ProgressView("Mengimbas Library...")
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                } else if libraryScanner.tracks.isEmpty {
                    ContentUnavailableView(
                        "Library Kosong",
                        systemImage: "music.note.list",
                        description: Text("Tiada lagu ditemui. Tambah fail muzik ke peranti atau gunakan simulator dengan fail ujian.")
                    )
                }
            }
            .task {
                if libraryScanner.tracks.isEmpty {
                    try? await libraryScanner.scanLocalLibrary()
                }
            }
        }
    }
}

// MARK: - Sub Views (Placeholder untuk Fasa 2)

struct TracksListView: View {
    @EnvironmentObject private var libraryScanner: LibraryScannerService
    @EnvironmentObject private var audioPlayer: AudioPlayerService

    var body: some View {
        List(libraryScanner.tracks) { track in
            TrackRowView(track: track)
                .contentShape(Rectangle())
                .onTapGesture {
                    audioPlayer.play(track: track, source: track.source)
                }
                .swipeActions(edge: .trailing) {
                    Button("Tambah ke Senarai Main") {
                        // TODO: Implement
                    }
                    .tint(.pink)
                }
        }
        .listStyle(.plain)
    }
}

struct AlbumsGridView: View {
    @EnvironmentObject private var libraryScanner: LibraryScannerService

    let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 16)
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(libraryScanner.albums) { album in
                    AlbumGridItemView(album: album)
                }
            }
            .padding()
        }
    }
}

struct ArtistsListView: View {
    @EnvironmentObject private var libraryScanner: LibraryScannerService

    var body: some View {
        List(libraryScanner.artists) { artist in
            NavigationLink {
                // TODO: ArtistDetailView
                Text(artist.displayName)
            } label: {
                HStack {
                    Circle()
                        .fill(Color.pink.opacity(0.2))
                        .frame(width: 50, height: 50)
                        .overlay {
                            Image(systemName: "person.fill")
                                .foregroundStyle(.pink)
                        }

                    VStack(alignment: .leading) {
                        Text(artist.displayName)
                            .font(.headline)
                        Text("\(artist.formattedTrackCount) · \(artist.formattedAlbumCount)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.plain)
    }
}

struct TrackRowView: View {
    let track: Track

    var body: some View {
        HStack(spacing: 12) {
            // Artwork / Nombor
            if let artworkURL = track.artworkURL {
                AsyncImage(url: artworkURL) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 6))
            } else {
                Circle()
                    .fill(Color.pink.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay {
                        Image(systemName: "music.note")
                            .foregroundStyle(.pink)
                    }
            }

            // Maklumat lagu
            VStack(alignment: .leading, spacing: 2) {
                Text(track.displayTitle)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                Text(track.displayArtist)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            // Masa
            Text(track.formattedDuration)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}

struct AlbumGridItemView: View {
    let album: Album

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let artworkURL = album.artworkURL {
                AsyncImage(url: artworkURL) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.pink.opacity(0.2))
                    .overlay {
                        Image(systemName: "music.note")
                            .font(.largeTitle)
                            .foregroundStyle(.pink)
                    }
            }
            .frame(height: 160)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(album.displayTitle)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)

            Text(album.artist)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

// MARK: - Preview

#Preview {
    LibraryView()
        .environmentObject(LibraryScannerService())
        .environmentObject(AudioPlayerService(streamingService: StreamingService()))
}