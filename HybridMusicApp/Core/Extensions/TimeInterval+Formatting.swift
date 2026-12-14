import Foundation

/// Formatter for converting TimeInterval to display strings
enum TimeIntervalFormatter {
    /// Format time interval as "M:SS" or "H:MM:SS"
    static func format(_ interval: TimeInterval) -> String {
        let totalSeconds = Int(interval.rounded())
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }

    /// Format time interval as "MM:SS" (always shows minutes)
    static func formatShort(_ interval: TimeInterval) -> String {
        let totalSeconds = Int(interval.rounded())
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    /// Format time interval as "Hh Mm" for longer durations
    static func formatVerbose(_ interval: TimeInterval) -> String {
        let totalSeconds = Int(interval.rounded())
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

/// Extension for convenient formatting on TimeInterval
extension TimeInterval {
    var formatted: String { TimeIntervalFormatter.format(self) }
    var formattedShort: String { TimeIntervalFormatter.formatShort(self) }
    var formattedVerbose: String { TimeIntervalFormatter.formatVerbose(self) }
}