import Foundation

/// Errors specific to audio playback
enum AudioPlayerError: LocalizedError, Equatable {
    case noLocalFile
    case noStreamURL
    case playbackFailed
    case invalidURL
    case audioSessionSetupFailed(Error)
    case interrupted
    case routeChanged
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .noLocalFile:
            return "No local audio file available for this track"
        case .noStreamURL:
            return "No streaming URL available for this track"
        case .playbackFailed:
            return "Audio playback failed"
        case .invalidURL:
            return "Invalid audio URL"
        case .audioSessionSetupFailed(let error):
            return "Failed to configure audio session: \(error.localizedDescription)"
        case .interrupted:
            return "Playback was interrupted"
        case .routeChanged:
            return "Audio route changed (e.g., headphones unplugged)"
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .noLocalFile, .noStreamURL:
            return "Try selecting a different track"
        case .playbackFailed, .invalidURL:
            return "Check your connection and try again"
        case .audioSessionSetupFailed:
            return "Restart the app and try again"
        case .interrupted, .routeChanged:
            return "Playback will resume automatically"
        case .unknown:
            return "Try again or contact support"
        }
    }

    static func == (lhs: AudioPlayerError, rhs: AudioPlayerError) -> Bool {
        switch (lhs, rhs) {
        case (.noLocalFile, .noLocalFile),
             (.noStreamURL, .noStreamURL),
             (.playbackFailed, .playbackFailed),
             (.invalidURL, .invalidURL),
             (.interrupted, .interrupted),
             (.routeChanged, .routeChanged):
            return true
        case (.audioSessionSetupFailed(let a), .audioSessionSetupFailed(let b)):
            return a.localizedDescription == b.localizedDescription
        case (.unknown(let a), .unknown(let b)):
            return a.localizedDescription == b.localizedDescription
        default:
            return false
        }
    }
}