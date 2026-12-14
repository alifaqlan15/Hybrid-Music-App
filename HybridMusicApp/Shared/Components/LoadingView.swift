import SwiftUI

/// Paparan memuatkan seragam untuk seluruh aplikasi
struct LoadingView: View {
    let message: String
    let showProgress: Bool
    @State private var isAnimating = false

    init(_ message: String = "Memuatkan...", showProgress: Bool = false) {
        self.message = message
        self.showProgress = showProgress
    }

    var body: some View {
        VStack(spacing: 16) {
            // Animasi spinner
            ProgressView()
                .scaleEffect(1.5)
                .progressViewStyle(CircularProgressViewStyle(tint: .pink))

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// Overlay loading untuk full screen
struct FullScreenLoadingView: View {
    let message: String

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            LoadingView(message)
        }
    }
}

// Loading inline untuk dalam senarai
struct InlineLoadingView: View {
    var body: some View {
        HStack {
            Spacer()
            ProgressView()
                .scaleEffect(0.8)
                .padding()
            Spacer()
        }
    }
}

// MARK: - Preview

#Preview("Standard") {
    LoadingView("Memuatkan library...")
        .padding()
}

#Preview("Full Screen") {
    FullScreenLoadingView("Menyediakan pemutaran...")
}