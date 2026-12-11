import AppKit

/// Atomic persistence shared by every file export; independently testable without UI.
enum ExportFileWriter {
    static func write(_ data: Data, to url: URL) throws {
        try data.write(to: url, options: .atomic)
    }
}

/// Shared export recovery without exposing file paths or system error details.
@MainActor
enum ExportFailurePresenter {
    static func preparationFailed(retry: @escaping () -> Void) {
        DiagnosticLog.record(.exportPreparationFailed)
        present(
            message: "The export could not be created.",
            recovery: "Try again. If the problem continues, close and reopen the export window.",
            button: "Try Again",
            retry: retry
        )
    }

    static func save(_ data: Data, to url: URL, retry: @escaping () -> Void) {
        do {
            try ExportFileWriter.write(data, to: url)
        } catch {
            DiagnosticLog.record(.exportWriteFailed)
            present(
                message: "The export could not be saved.",
                recovery: "Choose a folder you can write to, check that there is enough free space, and try again.",
                button: "Choose Destination…",
                retry: retry
            )
        }
    }

    private static func present(message: String, recovery: String, button: String, retry: @escaping () -> Void) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = message
        alert.informativeText = recovery
        alert.addButton(withTitle: button)
        alert.addButton(withTitle: "Cancel")
        if alert.runModal() == .alertFirstButtonReturn {
            // Let the current panel/alert finish before presenting another save panel.
            DispatchQueue.main.async { retry() }
        }
    }
}
