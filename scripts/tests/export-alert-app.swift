import AppKit

@main struct ExportAlertCheck {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        DispatchQueue.main.async {
            app.activate(ignoringOtherApps: true)
            ExportFailurePresenter.save(Data("fixture".utf8), to: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("missing/result.json")) { }
        }
        app.run()
    }
}
