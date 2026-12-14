import SwiftUI

/// Paparan keadaan kosong seragam
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?

    init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        VStack(spacing: 20) {
            // Ikon
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundStyle(.tertiary)
                .symbolRenderingMode(.hierarchical)

            // Teks
            VStack(spacing: 8) {
                Text(title)
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            // Butang tindakan
            if let actionTitle = actionTitle, let action = action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// Preset keadaan kosong biasa

extension EmptyStateView {
    // Library kosong
    static func emptyLibrary(onAddMusic: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            icon: "music.note.list",
            title: "Library Kosong",
            message: "Tiada lagu ditemui dalam library tempatan. Tambah fail muzik ke peranti atau sincronkan dari komputer.",
            actionTitle: "Cara Menambah Muzik",
            action: onAddMusic
        )
    }

    // Tiada hasil carian
    static func noSearchResults(query: String) -> EmptyStateView {
        EmptyStateView(
            icon: "magnifyingglass",
            title: "Tiada Hasil",
            message: "Tiada lagu yang sepadan dengan \"\(query)\". Cuba kata kunci lain."
        )
    }

    // Tiada senarai main
    static func emptyPlaylists(onCreate: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            icon: "music.note.house",
            title: "Tiada Senarai Main",
            message: "Cipta senarai main pertama anda untuk mengumpulkan lagu kegemaran.",
            actionTitle: "Cipta Senarai Main",
            action: onCreate
        )
    }

    // Belum log masuk streaming
    static func notSignedIn(onSignIn: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            icon: "person.crop.circle.badge.exclamationmark",
            title: "Belum Log Masuk",
            message: "Log masuk untuk mengakses jutaan lagu, senarai main persendirian, dan rekomendasi peribadi.",
            actionTitle: "Log Masuk",
            action: onSignIn
        )
    }

    // Offline
    static func offline(onRetry: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            icon: "wifi.slash",
            title: "Anda Luar Talian",
            message: "Periksa sambungan internet anda untuk memuatkan kandungan streaming.",
            actionTitle: "Cuba Lagi",
            action: onRetry
        )
    }

    // Senarai main kosong
    static func emptyPlaylist(onAddTracks: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            icon: "music.note.list",
            title: "Senarai Main Kosong",
            message: "Tambah lagu untuk memulakan senarai main ini.",
            actionTitle: "Tambah Lagu",
            action: onAddTracks
        )
    }
}

// MARK: - Preview

#Preview("Library Kosong") {
    EmptyStateView.emptyLibrary(onAddMusic: {})
        .background(Color(.systemGroupedBackground))
}

#Preview("Tiada Hasil Carian") {
    EmptyStateView.noSearchResults(query: "abc123")
        .background(Color(.systemGroupedBackground))
}

#Preview("Belum Log Masuk") {
    EmptyStateView.notSignedIn(onSignIn: {})
        .background(Color(.systemGroupedBackground))
}