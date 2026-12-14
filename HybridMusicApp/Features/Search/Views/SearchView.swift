import SwiftUI

/// Paparan Carian - Tab 2
/// Carian serentak library tempatan + streaming (Fasa 4/5)
struct SearchView: View {
    @EnvironmentObject private var libraryScanner: LibraryScannerService
    @EnvironmentObject private var streamingService: StreamingService
    @EnvironmentObject private var audioPlayer: AudioPlayerService

    @State private var searchText = ""
    @State private var localResults: [Track] = []
    @State private var streamingResults: [Track] = []
    @State private var isSearching = false
    @State private var searchTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Medan carian
                SearchBar(text: $searchText, placeholder: "Cari lagu, artis, album...")
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .onChange(of: searchText) { _, newValue in
                        debouncedSearch(newValue)
                    }

                // Keputusan carian
                if searchText.isEmpty {
                    // Paparan kosong - cadangan terbaru
                    recentSearchesView
                } else if isSearching {
                    ProgressView("Mencari...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if localResults.isEmpty && streamingResults.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    resultsList
                }
            }
            .navigationTitle("Carian")
        }
    }

    // Cadangan carian terbaru
    private var recentSearchesView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if !libraryScanner.tracks.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Lagu Terkini")
                            .font(.headline)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(libraryScanner.tracks.prefix(10)) { track in
                                    TrackRowView(track: track)
                                        .frame(width: 200)
                                        .onTapGesture {
                                            audioPlayer.play(track: track, source: track.source)
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
        }
    }

    // Senarai keputusan
    private var resultsList: some View {
        List {
            if !localResults.isEmpty {
                Section("Library Tempatan") {
                    ForEach(localResults) { track in
                        TrackRowView(track: track)
                            .onTapGesture {
                                audioPlayer.play(track: track, source: track.source)
                            }
                    }
                }
            }

            if !streamingResults.isEmpty {
                Section("Streaming") {
                    ForEach(streamingResults) { track in
                        TrackRowView(track: track)
                            .onTapGesture {
                                Task {
                                    try? await audioPlayer.play(track: track, source: .streaming)
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.plain)
    }

    // Carian dengan debounce (300ms)
    private func debouncedSearch(_ query: String) {
        searchTask?.cancel()

        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            localResults = []
            streamingResults = []
            return
        }

        isSearching = true

        searchTask = Task {
            // Carian tempatan (instan)
            let local = libraryScanner.searchTracks(query: query)
            await MainActor.run {
                localResults = local
            }

            // Carian streaming (async)
            do {
                let streaming = try await streamingService.search(query: query)
                if !Task.isCancelled {
                    await MainActor.run {
                        streamingResults = streaming
                        isSearching = false
                    }
                }
            } catch {
                if !Task.isCancelled {
                    await MainActor.run {
                        streamingResults = []
                        isSearching = false
                    }
                }
            }
        }
    }
}

// Komponen SearchBar boleh guna semula
struct SearchBar: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Preview

#Preview {
    SearchView()
        .environmentObject(LibraryScannerService())
        .environmentObject(StreamingService())
        .environmentObject(AudioPlayerService(streamingService: StreamingService()))
}