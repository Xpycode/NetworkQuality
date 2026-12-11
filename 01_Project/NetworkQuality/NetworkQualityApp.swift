import SwiftUI
import AppCitizenshipKit
import HelpMenu

@main
struct NetworkQualityApp: App {
    @State private var themeManager = ThemeManager.shared

    private let updateController = UpdateController()

    // The shared website roster includes this app for feedback and tip personalization.
    private let citizenship = CitizenshipConfig(
        appID: "networkquality",
        appName: "NetworkQuality",
        accent: .blue,
        websiteURL: URL(string: "https://apps.lucesumbrarum.com/apps/networkquality.html"),
        privacyURL: URL(string: "https://apps.lucesumbrarum.com/privacy.html")
    )

    private let helpContent: HelpContent = {
        do {
            return try HelpContent(manifest: "help-manifest", in: .main)
        } catch {
            return HelpContent(topics: [HelpTopic(
                id: "help-unavailable", title: "Help Unavailable",
                markdown: "NetworkQuality Help could not be loaded. Reinstall the app or visit https://github.com/Xpycode/NetworkQuality for documentation."
            )], windowTitle: "NetworkQuality Help")
        }
    }()

    init() {
        DiagnosticLog.record(.applicationStarted)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 860, minHeight: 480)
                .preferredColorScheme(.dark)
                .accentColor(themeManager.accentColor)
        }
        .windowStyle(.hiddenTitleBar)
        // Hide the app name the toolbar still draws under .hiddenTitleBar;
        // otherwise the HSplitView divider runs through it.
        .windowToolbarStyle(.unified(showsTitle: false))
        .windowResizability(.contentMinSize)
        .commands {
            HelpMenuCommands(content: helpContent, appName: "NetworkQuality")
            CitizenshipCommands(citizenship)

            CommandGroup(after: .appInfo) {
                Button("Check for Updates...") {
                    updateController.checkForUpdates()
                }
                .disabled(!updateController.canCheckForUpdates)
            }

            CommandGroup(replacing: .newItem) { }

            CommandMenu("Test") {
                Button("Run Speed Test") {
                    NotificationCenter.default.post(name: .runSpeedTest, object: nil)
                }
                .keyboardShortcut("r", modifiers: .command)

                Button("Cancel Test") {
                    NotificationCenter.default.post(name: .cancelSpeedTest, object: nil)
                }
                .keyboardShortcut(".", modifiers: .command)

                Divider()

                Button("Clear History") {
                    NotificationCenter.default.post(name: .clearHistory, object: nil)
                }
                .keyboardShortcut(.delete, modifiers: .command)
            }
        }

        Settings {
            SettingsWindowView()
        }
    }
}

struct SettingsWindowView: View {
    @AppStorage("defaultInterface") private var defaultInterface = ""
    @AppStorage("defaultProtocol") private var defaultProtocol = "Auto"
    @AppStorage("defaultMode") private var defaultMode = "Parallel"
    @AppStorage("autoRunOnLaunch") private var autoRunOnLaunch = false

    var body: some View {
        Form {
            Section("Default Settings") {
                TextField("Default Interface", text: $defaultInterface)
                    .textFieldStyle(.roundedBorder)

                Picker("Default Protocol", selection: $defaultProtocol) {
                    Text("Auto").tag("Auto")
                    Text("HTTP/1.1").tag("HTTP/1.1")
                    Text("HTTP/2").tag("HTTP/2")
                    Text("HTTP/3 (QUIC)").tag("HTTP/3 (QUIC)")
                }

                Picker("Default Mode", selection: $defaultMode) {
                    Text("Parallel").tag("Parallel")
                    Text("Sequential").tag("Sequential")
                    Text("Download Only").tag("Download Only")
                    Text("Upload Only").tag("Upload Only")
                }
            }

            Section("Behavior") {
                Toggle("Run test on app launch", isOn: $autoRunOnLaunch)
            }
        }
        .formStyle(.grouped)
        .frame(width: 400, height: 250)
        .padding()
    }
}

extension Notification.Name {
    static let runSpeedTest = Notification.Name("runSpeedTest")
    static let cancelSpeedTest = Notification.Name("cancelSpeedTest")
    static let clearHistory = Notification.Name("clearHistory")
}
