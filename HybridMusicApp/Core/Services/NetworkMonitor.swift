import Foundation
import Network
import Combine

/// Pantau status rangkaian untuk streaming
/// Fasa 5/6: Gunakan untuk tunjuk keadaan offline, auto-pause, dll.
@MainActor
final class NetworkMonitor: ObservableObject {

    // MARK: - Published State

    @Published var isConnected = true
    @Published var connectionType: ConnectionType = .wifi
    @Published var isExpensive = false  // Data seluler (metered)

    // MARK - Private

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")

    // MARK: - Init

    init() {
        startMonitoring()
    }

    deinit {
        monitor.cancel()
    }

    // MARK: - Awam

    /// Mulakan pemantauan
    func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.updatePath(path)
            }
        }
        monitor.start(queue: queue)
    }

    /// Hentikan pemantauan
    func stopMonitoring() {
        monitor.cancel()
    }

    // MARK: - Private

    private func updatePath(_ path: NWPath) {
        isConnected = path.status == .satisfied

        if path.usesInterfaceType(.wifi) {
            connectionType = .wifi
            isExpensive = false
        } else if path.usesInterfaceType(.cellular) {
            connectionType = .cellular
            isExpensive = path.isExpensive
        } else if path.usesInterfaceType(.wiredEthernet) {
            connectionType = .ethernet
            isExpensive = false
        } else {
            connectionType = .other
            isExpensive = false
        }

        print("📶 Rangkaian: \(isConnected ? "Disambung" : "Terputus") - \(connectionType.rawValue)")
    }
}

// MARK: - Jenis Sambungan

enum ConnectionType: String {
    case wifi = "WiFi"
    case cellular = "Seluler"
    case ethernet = "Ethernet"
    case other = "Lain-lain"

    var icon: String {
        switch self {
        case .wifi: return "wifi"
        case .cellular: return "antenna.radiowaves.left.and.right"
        case .ethernet: return "cable.connector"
        case .other: return "questionmark.circle"
        }
    }
}

// MARK: - Preview Helper

extension NetworkMonitor {
    static var preview: NetworkMonitor {
        let monitor = NetworkMonitor()
        monitor.isConnected = true
        monitor.connectionType = .wifi
        return monitor
    }

    static var previewOffline: NetworkMonitor {
        let monitor = NetworkMonitor()
        monitor.isConnected = false
        monitor.connectionType = .other
        return monitor
    }
}