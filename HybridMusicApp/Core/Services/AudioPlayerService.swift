import Foundation
import AVFoundation
import Combine
import OSLog

/// Main audio player service using AVPlayer
/// Handles playback, queue management, and audio session configuration
@MainActor
final class AudioPlayerService: ObservableObject, AudioPlayerProtocol {

    // MARK: - Published State

    @Published private(set) var currentTrack: Track?
    @Published private(set) var playbackState: PlaybackState = .stopped
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var progress: Double = 0
    @Published private(set) var hasNextTrack: Bool = false
    @Published private(set) var hasPreviousTrack: Bool = false

    // MARK: - Callbacks

    var onStateChange: ((PlaybackState) -> Void)?
    var onTimeUpdate: ((TimeInterval) -> Void)?
    var onTrackEnded: (() -> Void)?
    var onError: ((Error) -> Void)?

    // MARK: - Private Properties

    private var player: AVPlayer?
    private var playerItem: AVPlayerItem?
    private var timeObserver: Any?
    private let streamingService: StreamingServiceProtocol
    private let logger = Logger(subsystem: "com.hybridmusicapp", category: "AudioPlayer")

    // Playback queue
    private var queue: [Track] = []
    private var currentQueueIndex: Int = 0

    // State tracking
    private var isSeeking = false
    private var pendingTrack: (track: Track, source: TrackSource, startTime: TimeInterval?)?

    // MARK: - Initialization

    init(streamingService: StreamingServiceProtocol) {
        self.streamingService = streamingService
        setupAudioSession()
        setupNotifications()
        logger.info("AudioPlayerService initialized")
    }

    deinit {
        cleanup()
    }

    // MARK: - Audio Session Setup

    func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.allowAirPlay, .allowBluetooth])
            try session.setActive(true)
            logger.info("Audio session configured successfully")
        } catch {
            logger.error("Failed to setup audio session: \(error.localizedDescription)")
            handleError(error)
        }
    }

    // MARK: - Notification Observers

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption(_:)),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange(_:)),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handlePlayerItemDidPlayToEndTime(_:)),
            name: .AVPlayerItemDidPlayToEndTime,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handlePlayerItemFailedToPlayToEndTime(_:)),
            name: .AVPlayerItemFailedToPlayToEndTime,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handlePlayerItemNewErrorLogEntry(_:)),
            name: .AVPlayerItemNewErrorLogEntry,
            object: nil
        )
    }

    // MARK: - Public Playback Controls

    /// Play a track from the beginning
    func play(track: Track, source: TrackSource) {
        play(track: track, source: source, from: 0)
    }

    /// Play a track from a specific time
    func play(track: Track, source: TrackSource, from startTime: TimeInterval = 0) {
        logger.info("Playing track: \(track.title) from \(startTime)s")

        // If same track and already playing/paused, just resume from position
        if let current = currentTrack, current.id == track.id {
            if playbackState == .paused {
                resume()
                return
            }
            // Same track but different position - seek
            if startTime > 0 {
                seek(to: startTime)
                return
            }
        }

        // Different track - prepare new playback
        pendingTrack = (track, source, startTime)
        loadTrack(track, source: source, startTime: startTime)
    }

    /// Pause current playback
    func pause() {
        guard let player = player, playbackState == .playing else { return }
        logger.info("Pausing playback")
        player.pause()
        updatePlaybackState(.paused)
    }

    /// Resume paused playback
    func resume() {
        guard let player = player, playbackState == .paused else { return }
        logger.info("Resuming playback")
        player.play()
        updatePlaybackState(.playing)
    }

    /// Toggle play/pause
    func togglePlayPause() {
        switch playbackState {
        case .playing: pause()
        case .paused: resume()
        case .stopped:
            if let track = currentTrack {
                play(track: track, source: track.source)
            }
        case .buffering: break // Wait for buffering to complete
        case .error: break // Don't auto-recover from error
        }
    }

    /// Seek to a specific time
    func seek(to time: TimeInterval) {
        guard let player = player,
              let item = playerItem,
              time >= 0 && time <= duration else { return }

        logger.info("Seeking to \(time)s")

        isSeeking = true
        let targetTime = CMTime(seconds: time, preferredTimescale: CMTimeScale(NSEC_PER_SEC))

        player.seek(to: targetTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] finished in
            guard let self = self else { return }
            self.isSeeking = false
            if finished {
                self.currentTime = time
                self.updateProgress()
                self.onTimeUpdate?(time)
            }
        }
    }

    /// Skip to next track in queue
    func skipNext() {
        guard hasNextTrack, currentQueueIndex + 1 < queue.count else {
            logger.info("No next track in queue")
            return
        }

        currentQueueIndex += 1
        let nextTrack = queue[currentQueueIndex]
        play(track: nextTrack, source: nextTrack.source)
        updateQueueState()
    }

    /// Skip to previous track in queue
    func skipPrevious() {
        guard hasPreviousTrack, currentQueueIndex > 0 else {
            logger.info("No previous track in queue")
            return
        }

        // If more than 3 seconds into track, restart current track
        if currentTime > 3 {
            seek(to: 0)
            return
        }

        currentQueueIndex -= 1
        let prevTrack = queue[currentQueueIndex]
        play(track: prevTrack, source: prevTrack.source)
        updateQueueState()
    }

    /// Stop playback and clear current track
    func stop() {
        logger.info("Stopping playback")
        player?.pause()
        player = nil
        playerItem = nil
        removeTimeObserver()
        currentTrack = nil
        queue.removeAll()
        currentQueueIndex = 0
        currentTime = 0
        duration = 0
        progress = 0
        updatePlaybackState(.stopped)
        updateQueueState()
    }

    // MARK: - Queue Management

    /// Set the playback queue
    func setQueue(_ tracks: [Track], startingAt index: Int = 0) {
        guard !tracks.isEmpty, tracks.indices.contains(index) else { return }

        queue = tracks
        currentQueueIndex = index
        let track = tracks[index]
        play(track: track, source: track.source)
        updateQueueState()
    }

    /// Add track to end of queue
    func addToQueue(_ track: Track) {
        queue.append(track)
        updateQueueState()
    }

    /// Remove track from queue
    func removeFromQueue(_ track: Track) {
        if let index = queue.firstIndex(where: { $0.id == track.id }) {
            queue.remove(at: index)

            // Adjust current index if needed
            if index < currentQueueIndex {
                currentQueueIndex = max(0, currentQueueIndex - 1)
            } else if index == currentQueueIndex && currentQueueIndex >= queue.count {
                currentQueueIndex = max(0, queue.count - 1)
            }

            updateQueueState()
        }
    }

    /// Clear the entire queue
    func clearQueue() {
        queue.removeAll()
        currentQueueIndex = 0
        updateQueueState()
    }

    // MARK: - Private Methods

    private func loadTrack(_ track: Track, source: TrackSource, startTime: TimeInterval) {
        updatePlaybackState(.buffering(progress: 0))

        // Get the playback URL based on source
        Task {
            do {
                let url: URL

                switch source {
                case .local:
                    guard let fileURL = track.fileURL else {
                        throw AudioPlayerError.noLocalFile
                    }
                    url = fileURL

                case .streaming:
                    // Resolve stream URL via streaming service
                    if let streamURL = track.streamURL {
                        url = streamURL
                    } else {
                        url = try await streamingService.getStreamURL(for: track)
                    }
                }

                await preparePlayer(with: url, track: track, startTime: startTime)
            } catch {
                logger.error("Failed to load track: \(error.localizedDescription)")
                await handleErrorAsync(error)
            }
        }
    }

    private func preparePlayer(with url: URL, track: Track, startTime: TimeInterval) async {
        // Create new player item
        let item = AVPlayerItem(url: url)

        // Observe item status
        item.publisher(for: \.status)
            .sink { [weak self] status in
                guard let self = self else { return }
                Task { @MainActor in
                    self.handleItemStatusChange(status, for: track, startTime: startTime)
                }
            }
            .store(in: &cancellables)

        // Observe item duration
        item.publisher(for: \.duration)
            .sink { [weak self] duration in
                guard let self = self else { return }
                Task { @MainActor in
                    let seconds = CMTimeGetSeconds(duration)
                    if seconds.isFinite && seconds > 0 {
                        self.duration = seconds
                        self.updateProgress()
                    }
                }
            }
            .store(in: &cancellables)

        // Create or reuse player
        if self.player == nil {
            self.player = AVPlayer()
        }

        // Replace current item
        self.player?.replaceCurrentItem(with: item)
        self.playerItem = item

        // Add time observer for progress updates
        addTimeObserver()

        // Seek to start time if needed
        if startTime > 0 {
            let targetTime = CMTime(seconds: startTime, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
            self.player?.seek(to: targetTime, toleranceBefore: .zero, toleranceAfter: .zero)
        }
    }

    private func handleItemStatusChange(_ status: AVPlayerItem.Status, for track: Track, startTime: TimeInterval) {
        switch status {
        case .readyToPlay:
            logger.info("Player item ready to play")
            self.currentTrack = track
            self.player?.play()
            updatePlaybackState(.playing)

            // Update duration if not already set
            if let item = playerItem {
                let seconds = CMTimeGetSeconds(item.duration)
                if seconds.isFinite && seconds > 0 {
                    self.duration = seconds
                    self.updateProgress()
                }
            }

        case .failed:
            let error = playerItem?.error ?? AudioPlayerError.playbackFailed
            logger.error("Player item failed: \(error.localizedDescription)")
            handleError(error)

        case .unknown:
            updatePlaybackState(.buffering(progress: 0))

        @unknown default:
            break
        }
    }

    private func addTimeObserver() {
        removeTimeObserver()

        // Update every 0.5 seconds
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))

        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self, !self.isSeeking else { return }

            let currentSeconds = CMTimeGetSeconds(time)
            if currentSeconds.isFinite && currentSeconds >= 0 {
                self.currentTime = currentSeconds
                self.updateProgress()
                self.onTimeUpdate?(currentSeconds)
            }
        }
    }

    private func removeTimeObserver() {
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }
    }

    private func updateProgress() {
        guard duration > 0 else {
            progress = 0
            return
        }
        progress = min(max(currentTime / duration, 0), 1)
    }

    private func updatePlaybackState(_ newState: PlaybackState) {
        playbackState = newState
        onStateChange?(newState)
    }

    private func updateQueueState() {
        hasNextTrack = currentQueueIndex + 1 < queue.count
        hasPreviousTrack = currentQueueIndex > 0
    }

    // MARK: - Notification Handlers

    @objc private func handleInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

        switch type {
        case .began:
            logger.info("Audio session interruption began")
            if playbackState == .playing {
                pause()
            }

        case .ended:
            logger.info("Audio session interruption ended")
            guard let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            if options.contains(.shouldResume) && playbackState == .paused {
                resume()
            }

        @unknown default:
            break
        }
    }

    @objc private func handleRouteChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else { return }

        logger.info("Audio route changed: \(reason.rawValue)")

        // Pause when headphones unplugged
        if reason == .oldDeviceUnavailable,
           playbackState == .playing {
            pause()
        }
    }

    @objc private func handlePlayerItemDidPlayToEndTime(_ notification: Notification) {
        logger.info("Track finished playing")
        onTrackEnded?()

        // Auto-advance to next track
        if hasNextTrack {
            skipNext()
        } else {
            // Stop at end of queue
            stop()
        }
    }

    @objc private func handlePlayerItemFailedToPlayToEndTime(_ notification: Notification) {
        let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error
        logger.error("Failed to play to end: \(error?.localizedDescription ?? "Unknown error")")
        if let error = error {
            handleError(error)
        }
    }

    @objc private func handlePlayerItemNewErrorLogEntry(_ notification: Notification) {
        logger.error("Player item error log entry")
    }

    // MARK: - Error Handling

    private func handleError(_ error: Error) {
        updatePlaybackState(.error(error))
        onError?(error)
    }

    private func handleErrorAsync(_ error: Error) async {
        await MainActor.run {
            handleError(error)
        }
    }

    // MARK: - Cleanup

    private func cleanup() {
        removeTimeObserver()
        player?.pause()
        player = nil
        playerItem = nil
        NotificationCenter.default.removeObserver(self)
        cancellables.removeAll()
    }

    // MARK: - Combine Support

    private var cancellables = Set<AnyCancellable>()
}