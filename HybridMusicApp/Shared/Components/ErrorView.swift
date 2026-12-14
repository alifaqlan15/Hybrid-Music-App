import SwiftUI

/// Paparan ralat seragam dengan butang cuba semula
struct ErrorView: View {
    let error: Error
    let retryAction: (() -> Void)?
    let dismissAction: (() -> Void)?

    init(
        error: Error,
        retryAction: (() -> Void)? = nil,
        dismissAction: (() -> Void)? = nil
    ) {
        self.error = error
        self.retryAction = retryAction
        self.dismissAction = dismissAction
    }

    var body: some View {
        VStack(spacing: 16) {
            // Ikon ralat
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundStyle(.red)

            // Mesej ralat
            VStack(spacing: 8) {
                Text("Ralat")
                    .font(.headline)

                Text(localizedMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Butang tindakan
            HStack(spacing: 12) {
                if let dismissAction = dismissAction {
                    Button("Tutup", role: .cancel, action: dismissAction)
                        .buttonStyle(.bordered)
                }

                if let retryAction = retryAction {
                    Button("Cuba Lagi", action: retryAction)
                        .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(32)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }

    // Mesej mesra pengguna
    private var localizedMessage: String {
        let nsError = error as NSError

        // Ralat biasa
        switch nsError.code {
        case NSURLErrorNotConnectedToInternet:
            return "Tiada sambungan internet. Sila periksa rangkaian anda."
        case NSURLErrorTimedOut:
            return "Permintaan tamat masa. Sila cuba lagi."
        case NSURLErrorCannotFindHost, NSURLErrorCannotConnectToHost:
            return "Tidak dapat menyambung ke pelayan. Sila cuba nanti."
        default:
            return error.localizedDescription
        }
    }
}

// Banner ralat untuk dalam senarai
struct InlineErrorView: View {
    let message: String
    let retryAction: (() -> Void)?

    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.red)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            if let retryAction = retryAction {
                Button("Cuba Lagi", action: retryAction)
                    .font(.caption)
                    .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Preview

#Preview("Dengan Cuba Lagi") {
    ErrorView(
        error: URLError(.notConnectedToInternet),
        retryAction: { print("Cuba lagi") }
    )
    .padding()
}

#Preview("Tiada Tindakan") {
    ErrorView(error: URLError(.timedOut))
    .padding()
}