import Foundation

/// Represents the current state of audio playback
enum PlaybackState: Equatable {
    case stopped
    case playing
    case paused
    case buffering(progress: Double)  // 0.0 to 1.0
    case error(Error)

    // MARK: - Equatable Conformance

    static func == (lhs: PlaybackState, rhs: PlaybackState) -> Bool {
        switch (lhs, rhs) {
        case (.stopped, .stopped), (.playing, .playing), (.paused, .paused):
            return true
        case (.buffering(let a), .buffering(let b)):
            return a == b
        case (.error, .error):
            // Consider all errors equal for UI purposes
            return true
        default:
            return false
        }
    }

    // MARK: - Computed Properties

    var isPlaying: Bool {
        if case .playing = self { return true }
        return false
    }

    var isPaused: Bool {
        if case .paused = self { return true }
        return false
    }

    var isBuffering: Bool {
        if case .buffering = self { return true }
        return false
    }

    var isStopped: Bool {
        if case .stopped = self { return true }
        return false
    }

    var hasError: Bool {
        if case .error = self { return true }
        return false
    }

    var bufferingProgress: Double? {
        if case .buffering(let progress) = self { return progress }
        return nil
    }

    var error: Error? {
        if case .error(let error) = self { return error }
        return nil
    }

    // MARK: - Display Strings

    var displayString: String {
        switch self {
        case .stopped: return "Stopped"
        case .playing: return "Playing"
        case .paused: return "Paused"
        case .buffering(let progress): return "Buffering \(Int(progress * 100))%"
        case .error(let error): return "Error: \(error.localizedDescription)"
        }
    }

    var systemImageName: String {
        switch self {
        case .stopped: return "stop.circle"
        case .playing: return "pause.circle.fill"
        case .paused: return "play.circle.fill"
        case .buffering: return "waveform.circle"
        case .error: return "exclamationmark.triangle.fill"
        }
    }
}