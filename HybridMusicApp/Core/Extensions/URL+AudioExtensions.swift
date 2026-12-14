import Foundation
import AVFoundation

extension URL {
    /// Check if URL points to a supported audio file
    var isAudioFile: Bool {
        let audioExtensions = ["mp3", "m4a", "aac", "wav", "aiff", "flac", "caf", "opus"]
        return audioExtensions.contains(pathExtension.lowercased())
    }

    /// Check if URL is a streaming URL (HLS, DASH, etc.)
    var isStreamingURL: Bool {
        let streamingExtensions = ["m3u8", "mpd"]
        return streamingExtensions.contains(pathExtension.lowercased()) ||
               absoluteString.contains("streaming")
    }

    /// Get file size if local file
    var fileSize: Int64? {
        guard isFileURL else { return nil }
        do {
            let attrs = try FileManager.default.attributesOfItem(atPath: path)
            return attrs[.size] as? Int64
        } catch {
            return nil
        }
    }

    /// Create AVAsset for this URL
    var avAsset: AVAsset {
        AVAsset(url: self)
    }

    /// Create AVPlayerItem for this URL
    var playerItem: AVPlayerItem {
        AVPlayerItem(url: self)
    }
}