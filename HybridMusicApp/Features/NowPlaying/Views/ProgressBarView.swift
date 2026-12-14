import SwiftUI

/// Bar kemajuan interaktif - boleh diseret untuk melompat ke masa tertentu
/// Menggunakan DragGesture untuk scrubbing yang halus
struct ProgressBarView: View {
    @EnvironmentObject private var audioPlayer: AudioPlayerService
    @State private var isDragging = false
    @State private var dragPosition: CGFloat = 0

    let geometry: GeometryProxy

    // Lebar bar kemajuan (kurangkan padding)
    private var barWidth: CGFloat {
        geometry.size.width - 40 // 20 padding kiri + 20 padding kanan
    }

    // Posisi penunjuk berdasarkan masa semasa atau seretan
    private var indicatorPosition: CGFloat {
        if isDragging {
            return max(0, min(dragPosition, barWidth))
        }
        return barWidth * audioPlayer.progress
    }

    // Masa pada posisi seretan (untuk paparan masa ketika menyeret)
    private var dragTime: TimeInterval {
        guard audioPlayer.duration > 0 else { return 0 }
        let ratio = dragPosition / barWidth
        return audioPlayer.duration * Double(ratio)
    }

    var body: some View {
        VStack(spacing: 8) {
            // Bar kemajuan
            ZStack(alignment: .leading) {
                // Track latar belakang
                Capsule()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 4)

                // Track kemajuan
                Capsule()
                    .fill(Color.pink)
                    .frame(width: indicatorPosition, height: 4)

                // Penunjuk lingkaran (thumb)
                Circle()
                    .fill(Color.pink)
                    .frame(width: isDragging ? 16 : 12, height: isDragging ? 16 : 12)
                    .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 2)
                    .offset(x: indicatorPosition - (isDragging ? 8 : 6))
                    .scaleEffect(isDragging ? 1.2 : 1.0)
                    .animation(.spring(response: 0.2, dampingFraction: 0.7), value: isDragging)
            }
            .frame(width: barWidth)
            .contentShape(Rectangle()) // Membolehkan sentuhan di seluruh bar
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        isDragging = true
                        // Hadkan posisi dalam julat bar
                        dragPosition = max(0, min(value.location.x, barWidth))
                    }
                    .onEnded { _ in
                        isDragging = false
                        // Lompat ke masa baharu
                        audioPlayer.seek(to: dragTime)
                    }
            )

            // Label masa (masa semasa / jumlah masa)
            HStack {
                Text(isDragging ? dragTime.formattedShort : audioPlayer.currentTime.formattedShort)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(width: 50, alignment: .leading)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.1), value: isDragging)

                Spacer()

                Text(audioPlayer.duration.formattedShort)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(width: 50, alignment: .trailing)
            }
            .frame(width: barWidth)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Preview

#Preview {
    GeometryReader { geometry in
        ProgressBarView(geometry: geometry)
            .environmentObject({
                let player = AudioPlayerService(streamingService: StreamingService())
                player.currentTrack = Track.mockLocal
                player.playbackState = .playing
                player.currentTime = 90
                player.duration = 180
                return player
            }())
            .padding(.vertical, 50)
    }
    .frame(height: 100)
}