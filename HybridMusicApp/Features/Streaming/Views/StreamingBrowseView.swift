import SwiftUI

/// Paparan Streaming - Tab 3 (Fasa 5)
/// Jelajah katalog streaming, rekomendasi, new releases
struct StreamingBrowseView: View {
    @EnvironmentObject private var streamingService: StreamingService
    @EnvironmentObject private var audioPlayer: AudioPlayerService
    @State private var recommendations: [Track] = []
    @State private var newReleases: [Track] = []
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header autentikasi
                    if !streamingService.isAuthenticated {
                        authPromptView
                    }

                    // Rekomendasi
                    if !recommendations.isEmpty {
                        sectionView(title: "Rekomendasi Untuk Anda", tracks: recommendations)
                    }

                    // New Releases
                    if !newReleases.isEmpty {
                        sectionView(title: "Rilis Baru", tracks: newReleases)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Streaming")
            .refreshable {
                await loadContent()
            }
            .task {
                await loadContent()
            }
            .overlay {
                if isLoading && recommendations.isEmpty {
                    ProgressView("Memuatkan...")
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    // Prompt log masuk
    private var authPromptView: some View {
        VStack(spacing: 16) {
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 50))
                .foregroundStyle(.pink)

            Text("Sedia untuk Streaming?")
                .font(.title2.weight(.bold))

            Text("Log masuk untuk mengakses jutaan lagu, senarai main persendirian, dan rekomendasi peribadi.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button {
                Task {
                    try? await streamingService.authenticate()
                    await loadContent()
                }
            } label: {
                Text("Log Masuk")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: 200)
                    .padding(.vertical, 14)
                    .background(Color.pink, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }

    // Bahagian senarai trek
    private func sectionView(title: String, tracks: [Track]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                NavigationLink("Lihat Semua") {
                    // TODO: AllTracksView
                    Text(title)
                }
                .font(.subheadline)
                .foregroundStyle(.pink)
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(tracks) { track in
                        StreamingTrackCard(track: track)
                            .onTapGesture {
                                Task {
                                    try? await audioPlayer.play(track: track, source: .streaming)
                                }
                            }
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    // Muat kandungan
    private func loadContent() async {
        guard streamingService.isAuthenticated else { return }

        isLoading = true
        defer { isLoading = false }

        async let recs = streamingService.getRecommendations()
        async let releases = streamingService.getNewReleases()

        do {
            let (recResults, releaseResults) = try await (recs, releases)
            await MainActor.run {
                recommendations = recResults
                newReleases = releaseResults
            }
        } catch {
            // Log error
        }
    }
}

// Kad trek untuk streaming
struct StreamingTrackCard: View {
    let track: Track

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let artworkURL = track.artworkURL {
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
            .frame(width: 160, height: 160)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(track.displayTitle)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
                .frame(width: 160, alignment: .leading)

            Text(track.displayArtist)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(width: 160, alignment: .leading)
        }
    }
}

// MARK: - Preview

#Preview("Belum Log Masuk") {
    StreamingBrowseView()
        .environmentObject(StreamingService())
        .environmentObject(AudioPlayerService(streamingService: StreamingService()))
}

#Preview("Sudah Log Masuk") {
    StreamingBrowseView()
        .environmentObject({
            let service = StreamingService()
            service.isAuthenticated = true
            return service
        }())
        .environmentObject(AudioPlayerService(streamingService: StreamingService()))
}