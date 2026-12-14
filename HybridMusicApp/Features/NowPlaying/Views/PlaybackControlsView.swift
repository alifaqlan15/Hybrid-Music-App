import SwiftUI

/// Kawalan main: sebelumnya, main/jeda, berikutnya
/// Menggunakan gaya Apple Music dengan butang utama lebih besar
struct PlaybackControlsView: View {
    @EnvironmentObject private var audioPlayer: AudioPlayerService

    var body: some View {
        HStack(spacing: 40) {
            // Butang Sebelumnya
            Button(action: {
                audioPlayer.skipPrevious()
                hapticFeedback(.light)
            }) {
                Image(systemName: "backward.fill")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(audioPlayer.hasPreviousTrack ? .primary : .secondary)
            }
            .disabled(!audioPlayer.hasPreviousTrack)
            .buttonStyle(ScaleButtonStyle())

            // Butang Main/Jeda (Utama - lebih besar)
            Button(action: {
                audioPlayer.togglePlayPause()
                hapticFeedback(.medium)
            }) {
                ZStack {
                    Circle()
                        .fill(Color.pink)
                        .frame(width: 64, height: 64)
                        .shadow(color: .pink.opacity(0.4), radius: 8, x: 0, y: 4)

                    Image(systemName: audioPlayer.playbackState == .playing ? "pause.fill" : "play.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(.white)
                        .offset(x: audioPlayer.playbackState == .playing ? 0 : 2) // Selarai visual untuk ikon main
                }
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel(audioPlayer.playbackState == .playing ? "Jeda" : "Main")

            // Butang Berikutnya
            Button(action: {
                audioPlayer.skipNext()
                hapticFeedback(.light)
            }) {
                Image(systemName: "forward.fill")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(audioPlayer.hasNextTrack ? .primary : .secondary)
            }
            .disabled(!audioPlayer.hasNextTrack)
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.top, 8)
    }

    // Haptic feedback untuk respons sentuhan
    private func hapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }
}

// Gaya butang dengan animasi skala ketika ditekan
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview("Bermain") {
    PlaybackControlsView()
        .environmentObject({
            let player = AudioPlayerService(streamingService: StreamingService())
            player.currentTrack = Track.mockLocal
            player.playbackState = .playing
            player.hasNextTrack = true
            player.hasPreviousTrack = true
            return player
        }())
        .padding()
}

#Preview("Dijeda") {
    PlaybackControlsView()
        .environmentObject({
            let player = AudioPlayerService(streamingService: StreamingService())
            player.currentTrack = Track.mockLocal
            player.playbackState = .paused
            player.hasNextTrack = true
            player.hasPreviousTrack = false
            return player
        }())
        .padding()
}