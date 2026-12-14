import Foundation
import SwiftUI

/// ViewModel untuk NowPlaying - logik paparan pemutaran penuh
@MainActor
final class NowPlayingViewModel: ObservableObject {

    // MARK: - Published State

    @Published var showLyrics = false
    @Published var showQueue = false
    @Published var dragOffset: CGFloat = 0

    // MARK: - Dependencies

    let audioPlayer: AudioPlayerService

    // MARK: - Init

    init(audioPlayer: AudioPlayerService) {
        self.audioPlayer = audioPlayer
    }

    // MARK: - Computed Properties

    var currentTrack: Track? { audioPlayer.currentTrack }
    var playbackState: PlaybackState { audioPlayer.playbackState }
    var currentTime: TimeInterval { audioPlayer.currentTime }
    var duration: TimeInterval { audioPlayer.duration }
    var progress: Double { audioPlayer.progress }
    var isPlaying: Bool { audioPlayer.playbackState == .playing }
    var hasNextTrack: Bool { audioPlayer.hasNextTrack }
    var hasPreviousTrack: Bool { audioPlayer.hasPreviousTrack }

    // MARK: - Awam Functions

    func togglePlayPause() {
        audioPlayer.togglePlayPause()
    }

    func skipNext() {
        audioPlayer.skipNext()
    }

    func skipPrevious() {
        audioPlayer.skipPrevious()
    }

    func seek(to time: TimeInterval) {
        audioPlayer.seek(to: time)
    }

    func dismiss() {
        // Ditangani oleh View (Environment dismiss)
    }

    // MARK: - Antaramuka

    /// Format masa untuk paparan (MM:SS / HH:MM:SS)
    func formatTime(_ time: TimeInterval) -> String {
        time.formattedShort
    }

    /// Warna latar berdasarkan artwork (untuk gradien dinamik - Fasa 6)
    var backgroundColors: [Color] {
        // TODO: Ekstrak warna dominan dari artwork
        [Color.pink.opacity(0.3), Color.purple.opacity(0.2), Color(.systemBackground)]
    }
}

// MARK: - Preview Helper

extension NowPlayingViewModel {
    static var preview: NowPlayingViewModel {
        let player = MockAudioPlayerService(playing: true)
        return NowPlayingViewModel(audioPlayer: player)
    }

    static var previewPaused: NowPlayingViewModel {
        let player = MockAudioPlayerService(playing: false)
        return NowPlayingViewModel(audioPlayer: player)
    }
}