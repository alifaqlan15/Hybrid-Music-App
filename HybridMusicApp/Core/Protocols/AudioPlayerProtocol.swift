import Foundation
import Combine

/// Protocol defining the audio player interface
/// This enables easy mocking for tests and previews
protocol AudioPlayerProtocol: AnyObject, ObservableObject {
    // MARK: - Published State

    /// Currently playing track (nil if nothing loaded)
    var currentTrack: Track? { get }

    /// Current playback state
    var playbackState: PlaybackState { get }

    /// Current playback position in seconds
    var currentTime: TimeInterval { get }

    /// Total duration of current track in seconds
    var duration: TimeInterval { get }

    /// Current playback progress (0.0 to 1.0)
    var progress: Double { get }

    /// Whether there's a next track in queue
    var hasNextTrack: Bool { get }

    /// Whether there's a previous track in queue
    var hasPreviousTrack: Bool { get }

    // MARK: - Callbacks (for non-SwiftUI consumers)

    /// Called when playback state changes
    var onStateChange: ((PlaybackState) -> Void)? { get set }

    /// Called when current time updates (during playback)
    var onTimeUpdate: ((TimeInterval) -> Void)? { get set }

    /// Called when track ends naturally
    var onTrackEnded: (() -> Void)? { get set }

    /// Called when an error occurs
    var onError: ((Error) -> Void)? { get set }

    // MARK: - Playback Controls

    /// Play a track from the beginning
    func play(track: Track, source: TrackSource)

    /// Play a track from a specific time
    func play(track: Track, source: TrackSource, from time: TimeInterval)

    /// Pause current playback
    func pause()

    /// Resume paused playback
    func resume()

    /// Toggle play/pause
    func togglePlayPause()

    /// Seek to a specific time
    func seek(to time: TimeInterval)

    /// Skip to next track in queue
    func skipNext()

    /// Skip to previous track in queue
    func skipPrevious()

    /// Stop playback and clear current track
    func stop()

    // MARK: - Queue Management

    /// Set the playback queue (for albums, playlists, etc.)
    func setQueue(_ tracks: [Track], startingAt index: Int)

    /// Add track to end of queue
    func addToQueue(_ track: Track)

    /// Remove track from queue
    func removeFromQueue(_ track: Track)

    /// Clear the entire queue
    func clearQueue()

    // MARK: - Audio Session

    /// Configure audio session for background playback
    func setupAudioSession()

    /// Handle audio session interruptions (phone calls, etc.)
    func handleInterruption(_ notification: Notification)

    /// Handle route changes (headphones plugged/unplugged)
    func handleRouteChange(_ notification: Notification)
}