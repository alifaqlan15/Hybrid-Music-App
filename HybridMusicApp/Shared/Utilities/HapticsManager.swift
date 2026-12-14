import UIKit

/// Pengurus haptik untuk maklum balas sentuhan yang konsisten
/// Menggunakan UIFeedbackGenerator untuk prestasi terbaik
@MainActor
final class HapticsManager {
    static let shared = HapticsManager()

    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let selection = UISelectionFeedbackGenerator()
    private let notification = UINotificationFeedbackGenerator()

    private init() {
        // Sediakan generator untuk mengurangkan latensi
        prepareAll()
    }

    // MARK: - Public API

    /// Haptik ringan - untuk butang biasa, toggle
    func lightImpact() {
        impactLight.impactOccurred()
        impactLight.prepare()
    }

    /// Haptik sederhana - untuk tindakan utama, pemilihan item
    func mediumImpact() {
        impactMedium.impactOccurred()
        impactMedium.prepare()
    }

    /// Haptik berat - untuk tindakan destruktif, konfirmasi penting
    func heavyImpact() {
        impactHeavy.impactOccurred()
        impactHeavy.prepare()
    }

    /// Haptik pemilihan - untuk picker, segmented control, tab
    func selectionChanged() {
        selection.selectionChanged()
        selection.prepare()
    }

    /// Haptik notifikasi kejayaan
    func success() {
        notification.notificationOccurred(.success)
    }

    /// Haptik notifikasi amaran
    func warning() {
        notification.notificationOccurred(.warning)
    }

    /// Haptik notifikasi ralat
    func error() {
        notification.notificationOccurred(.error)
    }

    // MARK: - Semantik Aplikasi

    /// Mainkan haptik untuk kawalan pemutaran (play/pause/next/prev)
    func playbackControl() {
        lightImpact()
    }

    /// Mainkan haptik untuk scrubbing progress bar (mulai/tamat)
    func scrubbingStarted() {
        mediumImpact()
    }

    func scrubbingEnded() {
        lightImpact()
    }

    /// Mainkan haptik untuk navigasi tab
    func tabChanged() {
        selectionChanged()
    }

    /// Mainkan haptik untuk menambah ke senarai main
    func addedToPlaylist() {
        success()
    }

    /// Mainkan haptik untuk menambah/menghapus kegemaran
    func favoriteToggled(isFavorite: Bool) {
        isFavorite ? success() : lightImpact()
    }

    /// Mainkan haptik untuk ralat (gagal muat, tiada sambungan)
    func errorOccurred() {
        error()
    }

    // MARK: - Private

    private func prepareAll() {
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        selection.prepare()
        notification.prepare()
    }
}

// MARK: - View Extension untuk kegunaan mudah

extension View {
    /// Tambah haptik ringan pada tap
    func onTapHapticLight(_ action: @escaping () -> Void) -> some View {
        onTapGesture {
            HapticsManager.shared.lightImpact()
            action()
        }
    }

    /// Tambah haptik sederhana pada tap
    func onTapHapticMedium(_ action: @escaping () -> Void) -> some View {
        onTapGesture {
            HapticsManager.shared.mediumImpact()
            action()
        }
    }

    /// Tambah haptik pemilihan (untuk TabView, Picker)
    func onSelectionHaptic(_ action: @escaping () -> Void) -> some View {
        onTapGesture {
            HapticsManager.shared.selectionChanged()
            action()
        }
    }
}

// MARK: - Preview

#Preview("Haptics Demo") {
    VStack(spacing: 20) {
        Text("Haptics Demo")
            .font(.title)

        VStack(spacing: 12) {
            Button("Light Impact") { HapticsManager.shared.lightImpact() }
                .buttonStyle(.borderedProminent)

            Button("Medium Impact") { HapticsManager.shared.mediumImpact() }
                .buttonStyle(.borderedProminent)

            Button("Heavy Impact") { HapticsManager.shared.heavyImpact() }
                .buttonStyle(.borderedProminent)

            Button("Selection") { HapticsManager.shared.selectionChanged() }
                .buttonStyle(.bordered)

            Button("Success") { HapticsManager.shared.success() }
                .buttonStyle(.borderedProminent)
                .tint(.green)

            Button("Error") { HapticsManager.shared.error() }
                .buttonStyle(.borderedProminent)
                .tint(.red)
        }
    }
    .padding()
}