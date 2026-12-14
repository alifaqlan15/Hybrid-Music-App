import SwiftUI

/// Mini Player - bar terperangkap di bahagian bawah skrin
/// Muncul ketika ada lagu bermain, tap untuk buka NowPlaying penuh
/// Fasa 6: akan gunakan matchedGeometryEffect untuk transisi mulus
struct MiniPlayerView: View {
    @EnvironmentObject private var audioPlayer: AudioPlayerService
    @Binding var showFullPlayer: Bool
    @Namespace private var animationNamespace

    var body: some View {
        HStack(spacing: 12) {
            // Artwork kecik
            AlbumArtView(
                artworkURL: audioPlayer.currentTrack?.displayArtworkURL,
                size: 50,
                isPlaying: audioPlayer.playbackState == .playing,
                namespace: animationNamespace
            )

            // Maklumat lagu
            VStack(alignment: .leading, spacing: 2) {
                Text(audioPlayer.currentTrack?.displayTitle ?? "Tiada Lagu")
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                    .foregroundStyle(.primary)

                Text(audioPlayer.currentTrack?.displayArtist ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            // Kawalan ringkas
            HStack(spacing: 16) {
                // Sebelumnya
                Button {
                    audioPlayer.skipPrevious()
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.primary)
                }
                .disabled(!audioPlayer.hasPreviousTrack)

                // Main/Jeda
                Button {
                    audioPlayer.togglePlayPause()
                } label: {
                    Image(systemName: audioPlayer.playbackState == .playing ? "pause.fill" : "play.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.primary)
                }

                // Berikutnya
                Button {
                    audioPlayer.skipNext()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.primary)
                }
                .disabled(!audioPlayer.hasNextTrack)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            // Latar belakang blur (material)
            .regularMaterial
        )
        .overlay(
            // Garis pemisah atas
            Rectangle()
                .fill(Color.primary.opacity(0.1))
                .frame(height: 0.5),
            alignment: .top
        )
        .contentShape(Rectangle())
        .onTapGesture {
            showFullPlayer = true
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Mini Player - \(audioPlayer.currentTrack?.displayTitle ?? "Tiada Lagu"), \(audioPlayer.playbackState == .playing ? "sedang bermain" : "dijeda")")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Preview

#Preview("Bermain") {
    VStack {
        Spacer()
        MiniPlayerView(showFullPlayer: .constant(false))
            .environmentObject({
                let player = AudioPlayerService(streamingService: StreamingService())
                player.currentTrack = Track.mockLocal
                player.playbackState = .playing
                player.hasNextTrack = true
                player.hasPreviousTrack = true
                return player
            }())
    }
    .background(Color(.systemGroupedBackground))
}

#Preview("Dijeda") {
    VStack {
        Spacer()
        MiniPlayerView(showFullPlayer: .constant(false))
            .environmentObject({
                let player = AudioPlayerService(streamingService: StreamingService())
                player.currentTrack = Track.mockStreaming
                player.playbackState = .paused
                player.hasNextTrack = true
                player.hasPreviousTrack = false
                return player
            }())
    }
    .background(Color(.systemGroupedBackground))
}