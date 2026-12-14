import SwiftUI
import AVFoundation

/// Titik masuk aplikasi HybridMusicApp
/// Menyediakan Dependency Injection melalui EnvironmentObject
@main
struct HybridMusicAppApp: App {
    // StateObject untuk servis yang perlu hidup sepanjang hayat aplikasi
    @StateObject private var audioPlayer: AudioPlayerService
    @StateObject private var libraryScanner: LibraryScannerService
    @StateObject private var streamingService: StreamingService
    @StateObject private var playlistsVM: PlaylistsViewModel
    @StateObject private var networkMonitor = NetworkMonitor()

    // Inisialisasi servis dengan Dependency Injection
    init() {
        // Cipta servis streaming dahulu (diperlukan oleh AudioPlayerService)
        let streaming = StreamingService()
        _streamingService = StateObject(wrappedValue: streaming)

        // Cipta AudioPlayerService dengan streaming service
        let player = AudioPlayerService(streamingService: streaming)
        _audioPlayer = StateObject(wrappedValue: player)

        // Servis lain
        _libraryScanner = StateObject(wrappedValue: LibraryScannerService())
        _playlistsVM = StateObject(wrappedValue: PlaylistsViewModel(persistence: PersistenceService()))

        // Konfigurasi sesi audio awal
        configureAudioSession()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                // Suntik servis sebagai EnvironmentObject untuk akses global
                .environmentObject(audioPlayer)
                .environmentObject(libraryScanner)
                .environmentObject(streamingService)
                .environmentObject(playlistsVM)
                .environmentObject(networkMonitor)
                // Tangani interupsi sistem (panggilan telefon, Siri, dll)
                .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { notification in
                    handleAudioInterruption(notification)
                }
                // Tangani perubahan ruta audio (headphone dicabut, dll)
                .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)) { notification in
                    handleRouteChange(notification)
                }
        }
    }

    // MARK: - Audio Session Configuration

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.allowAirPlay, .allowBluetooth])
            try session.setActive(true)
            AppLogger.info("Sesi audio dikonfigurasi: playback + AirPlay + Bluetooth", category: .audio)
        } catch {
            AppLogger.critical("Gagal konfigurasi sesi audio", error: error, category: .audio)
        }
    }

    // MARK: - System Interruption Handling

    private func handleAudioInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

        switch type {
        case .began:
            // Interupsi bermula (panggilan telefon, alarm, Siri)
            AppLogger.warning("Interupsi audio bermula - jeda pemutaran", category: .audio)
            if audioPlayer.playbackState == .playing {
                audioPlayer.pause()
                // Tanda untuk resume automatik kemudian
                audioPlayer.shouldAutoResume = true
            }

        case .ended:
            // Interupsi tamat
            guard let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)

            if options.contains(.shouldResume) && audioPlayer.shouldAutoResume {
                AppLogger.info("Interupsi tamat - resume automatik pemutaran", category: .audio)
                if let track = audioPlayer.currentTrack {
                    audioPlayer.play(track: track, source: track.source)
                }
                audioPlayer.shouldAutoResume = false
            } else {
                AppLogger.info("Interupsi tamat - tidak resume automatik", category: .audio)
            }

        @unknown default:
            break
        }
    }

    private func handleRouteChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else { return }

        AppLogger.info("Perubahan ruta audio: \(reason.rawValue)", category: .audio)

        // Headphone dicabut - jeda pemutaran (kelakuan iOS standard)
        if reason == .oldDeviceUnavailable {
            if let previousRoute = userInfo[AVAudioSessionRouteChangePreviousRouteKey] as? AVAudioSessionRouteDescription {
                let hadHeadphones = previousRoute.outputs.contains { $0.portType == .headphones }
                if hadHeadphones && audioPlayer.playbackState == .playing {
                    AppLogger.warning("Headphone dicabut - jeda pemutaran", category: .audio)
                    audioPlayer.pause()
                }
            }
        }
    }
}

// MARK: - Tambahan Property untuk AudioPlayerService

// Extension ini perlu ditambah ke AudioPlayerService.swift
// Disertakan di sini untuk rujukan:
/*
extension AudioPlayerService {
    var shouldAutoResume: Bool {
        get { objc_getAssociatedObject(self, &AssociatedKeys.shouldAutoResume) as? Bool ?? false }
        set { objc_setAssociatedObject(self, &AssociatedKeys.shouldAutoResume, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

private struct AssociatedKeys {
    static var shouldAutoResume = "shouldAutoResume"
}
*/

// MARK: - Preview

#Preview("App Entry Point") {
    // Preview tidak boleh mempunyai @main, gunakan ContentView terus
    ContentView()
        .withMockEnvironment()
}