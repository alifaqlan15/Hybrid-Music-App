import SwiftUI

/// Paparan imej albam dengan animasi putaran ketika bermain
/// Menggunakan matchedGeometryEffect untuk transisi mulus dari MiniPlayer (Fasa 6)
struct AlbumArtView: View {
    let artworkURL: URL?
    let size: CGFloat
    let isPlaying: Bool
    let namespace: Namespace.ID?

    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            // Imej albam atau placeholder
            AsyncImage(url: artworkURL) { phase in
                switch phase {
                case .empty:
                    // Semak imej
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.3))
                        .overlay {
                            ProgressView()
                                .scaleEffect(1.2)
                        }
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    // Gagal muat - tunjuk ikon muzik
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.3))
                        .overlay {
                            Image(systemName: "music.note")
                                .font(.system(size: size * 0.3))
                                .foregroundStyle(.secondary)
                        }
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)

            // Overlay gelap ketika dijeda (opsional)
            if !isPlaying {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black.opacity(0.15))
            }
        }
        // Animasi putaran ketika bermain
        .rotationEffect(.degrees(rotation))
        .onAppear {
            if isPlaying {
                startRotation()
            }
        }
        .onChange(of: isPlaying) { _, newValue in
            if newValue {
                startRotation()
            } else {
                stopRotation()
            }
        }
        // matchedGeometryEffect untuk transisi MiniPlayer (Fasa 6)
        .ifLet(namespace) { view, namespace in
            view.matchedGeometryEffect(id: "albumArt", in: namespace)
        }
    }

    private func startRotation() {
        withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
            rotation = 360
        }
    }

    private func stopRotation() {
        withAnimation(.linear(duration: 0.5)) {
            rotation = 0
        }
    }
}

// Helper untuk conditional modifier
extension View {
    @ViewBuilder
    func ifLet<T>(_ value: T?, transform: (Self, T) -> some View) -> some View {
        if let value = value {
            transform(self, value)
        } else {
            self
        }
    }
}

// MARK: - Preview

#Preview("Bermain") {
    AlbumArtView(
        artworkURL: URL(string: "https://example.com/artwork.jpg"),
        size: 280,
        isPlaying: true,
        namespace: nil
    )
    .padding()
}

#Preview("Dijeda") {
    AlbumArtView(
        artworkURL: nil,
        size: 280,
        isPlaying: false,
        namespace: nil
    )
    .padding()
}