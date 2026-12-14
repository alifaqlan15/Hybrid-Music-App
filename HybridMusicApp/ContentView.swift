import SwiftUI

/// View utama aplikasi - TabView dengan 4 tab dan MiniPlayer overlay
struct ContentView: View {
    @EnvironmentObject private var audioPlayer: AudioPlayerService
    @EnvironmentObject private var libraryScanner: LibraryScannerService
    @EnvironmentObject private var playlistsVM: PlaylistsViewModel
    @EnvironmentObject private var streamingService: StreamingService

    @State private var selectedTab = 0
    @State private var showFullPlayer = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // TabView Utama
            TabView(selection: $selectedTab) {
                // Tab 1: Library
                NavigationStack {
                    LibraryView()
                }
                .tabItem {
                    Label("Library", systemImage: "music.note.list")
                }
                .tag(0)

                // Tab 2: Search
                NavigationStack {
                    SearchView()
                }
                .tabItem {
                    Label("Cari", systemImage: "magnifyingglass")
                }
                .tag(1)

                // Tab 3: Streaming
                NavigationStack {
                    StreamingBrowseView()
                }
                .tabItem {
                    Label("Streaming", systemImage: "waveform.circle")
                }
                .tag(2)

                // Tab 4: Playlists
                NavigationStack {
                    PlaylistsView()
                }
                .tabItem {
                    Label("Senarai Main", systemImage: "music.note.house")
                }
                .tag(3)
            }
            .accentColor(.pink)
            .onChange(of: selectedTab) { _, newTab in
                HapticsManager.shared.tabChanged()
                AppLogger.info("Tab ditukar ke: \(newTab)", category: .ui)
            }

            // MiniPlayer Overlay (muncul hanya apabila sedang main)
            if audioPlayer.playbackState != .stopped,
               let currentTrack = audioPlayer.currentTrack {
                MiniPlayerView(
                    track: currentTrack,
                    playbackState: audioPlayer.playbackState,
                    progress: audioPlayer.duration > 0 ? audioPlayer.currentTime / audioPlayer.duration : 0,
                    onTap: { showFullPlayer = true },
                    onPlayPause: { togglePlayPause() },
                    onNext: { audioPlayer.skipNext() },
                    onPrevious: { audioPlayer.skipPrevious() }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: audioPlayer.playbackState)
                .zIndex(1)
            }
        }
        .fullScreenCover(isPresented: $showFullPlayer) {
            NowPlayingView()
                .environmentObject(audioPlayer)
        }
        .task {
            // Mulakan imbasan library pada pelancaran
            await loadInitialData()
        }
    }

    private func togglePlayPause() {
        switch audioPlayer.playbackState {
        case .playing:
            audioPlayer.pause()
        case .paused, .stopped:
            if let track = audioPlayer.currentTrack {
                audioPlayer.play(track: track, source: track.source)
            }
        case .buffering, .error:
            break
        }
    }

    private func loadInitialData() async {
        AppLogger.info("Aplikasi dilancarkan - memuatkan data awal", category: .general)

        // Imbas library tempatan
        do {
            try await libraryScanner.scanLocalLibrary()
        } catch {
            AppLogger.error("Gagal imbas library", error: error, category: .library)
        }

        // Muat senarai main
        await playlistsVM.loadPlaylists()

        // Semak status autentikasi streaming
        if streamingService.isAuthenticated {
            AppLogger.info("Pengguna streaming sudah log masuk", category: .streaming)
        }
    }
}

// MARK: - Preview

#Preview("ContentView - Full App") {
    ContentView()
        .withMockEnvironment()
}