import SwiftUI

/// Paparan NowPlaying penuh skrin - pemutaran utama
/// Termasuk artwork albam, bar kemajuan, kawalan main, dan maklumat lagu
struct NowPlayingView: View {
    @EnvironmentObject private var audioPlayer: AudioPlayerService
    @Environment(\.dismiss) private var dismiss
    @Namespace private var animationNamespace

    var body: some View {
        ZStack {
            // Latar belakang gradien berdasarkan warna artwork (boleh diperbaiki nanti)
            backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Butang tutup (atas)
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.secondary)
                            .background(.regularMaterial, in: Circle())
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 10)
                }

                Spacer()

                // Artwork Albam (Besar)
                AlbumArtView(
                    artworkURL: audioPlayer.currentTrack?.displayArtworkURL,
                    size: 280,
                    isPlaying: audioPlayer.playbackState == .playing,
                    namespace: animationNamespace
                )
                .padding(.bottom, 40)

                // Maklumat Lagu
                VStack(spacing: 6) {
                    Text(audioPlayer.currentTrack?.displayTitle ?? "Tiada Lagu")
                        .font(.title.weight(.bold))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .foregroundStyle(.primary)

                    Text(audioPlayer.currentTrack?.displayArtist ?? "")
                        .font(.title3)
                        .foregroundStyle(.secondary)

                    if let album = audioPlayer.currentTrack?.album {
                        Text(album)
                            .font(.subheadline)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 30)

                // Bar Kemajuan
                GeometryReader { geometry in
                    ProgressBarView(geometry: geometry)
                }
                .frame(height: 60)
                .padding(.bottom, 20)

                // Kawalan Main
                PlaybackControlsView()
                    .padding(.bottom, 30)

                // Kawalan Tambahan (Shuffle, Repeat, AirPlay)
                additionalControls
                    .padding(.bottom, 40)
            }
        }
        .statusBarHidden()
    }

    // Gradien latar belakang - boleh diperbaiki untuk ekstrak warna artwork
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.pink.opacity(0.3),
                Color.purple.opacity(0.2),
                Color(.systemBackground)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // Kawalan tambahan: Shuffle, Repeat, AirPlay
    private var additionalControls: some View {
        HStack(spacing: 35) {
            // Shuffle
            Button {
                // TODO: Implement shuffle
            } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            // Repeat
            Button {
                // TODO: Implement repeat
            } label: {
                Image(systemName: "repeat")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            // AirPlay
            Button {
                // TODO: Present AirPlay picker
            } label: {
                Image(systemName: "airplayaudio")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Preview

#Preview("Bermain - Lagu Tempatan") {
    NowPlayingView()
        .environmentObject({
            let player = AudioPlayerService(streamingService: StreamingService())
            player.currentTrack = Track.mockLocal
            player.playbackState = .playing
            player.currentTime = 90
            player.duration = 180
            player.hasNextTrack = true
            player.hasPreviousTrack = true
            return player
        }())
}

#Preview("Dijeda - Streaming") {
    NowPlayingView()
        .environmentObject({
            let player = AudioPlayerService(streamingService: StreamingService())
            player.currentTrack = Track.mockStreaming
            player.playbackState = .paused
            player.currentTime = 120
            player.duration = 240
            player.hasNextTrack = true
            player.hasPreviousTrack = false
            return player
        }())
}

#Preview("Buffering") {
    NowPlayingView()
        .environmentObject({
            let player = AudioPlayerService(streamingService: StreamingService())
            player.currentTrack = Track.mockLocal
            player.playbackState = .buffering(progress: 0.6)
            return player
        }())
}