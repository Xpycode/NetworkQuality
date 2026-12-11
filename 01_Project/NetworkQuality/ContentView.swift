import SwiftUI
import UniformTypeIdentifiers
import Network

struct ContentView: View {
    @StateObject private var viewModel = NetworkQualityViewModel()
    @StateObject private var historyManager = HistoryManager()
    @StateObject private var routeMapSession = RouteMapSession()
    @State private var selectedTab = 0
    @State private var showSettings = false
    @State private var showExportSheet = false
    @AppStorage("speedUnit") private var speedUnitRaw = SpeedUnit.mbps.rawValue

    private var sectionTitle: String {
        switch selectedTab {
        case 0: return "Speed Test"
        case 1: return "Results"
        case 2: return "Test History"
        case 3: return "Settings"
        case 4: return "Diagnostics"
        case 5: return "Multi-Server"
        case 6: return "Route Map"
        case 7: return "Multi-Server History"
        case 8: return "Diagnostics History"
        case 9: return "LAN Speed"
        case 10: return "LAN Speed History"
        case 11: return "VPN Compare"
        default: return "NetworkQuality"
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            List(selection: $selectedTab) {
                Section("Test") {
                    Label("Speed Test", systemImage: "speedometer")
                        .tag(0)
                    Label("Results", systemImage: "list.bullet.clipboard")
                        .tag(1)
                    Label("History", systemImage: "clock")
                        .tag(2)
                }

                Section("Tools") {
                    Label("Diagnostics", systemImage: "network")
                        .tag(4)
                    Label("Multi-Server", systemImage: "server.rack")
                        .tag(5)
                    Label("Route Map", systemImage: "map")
                        .tag(6)
                    Label("LAN Speed", systemImage: "wifi")
                        .tag(9)
                    Label("VPN Compare", systemImage: "network.badge.shield.half.filled")
                        .tag(11)
                }

                Section("History") {
                    Label("Multi-Server", systemImage: "clock.arrow.2.circlepath")
                        .tag(7)
                    Label("Diagnostics", systemImage: "doc.text.magnifyingglass")
                        .tag(8)
                    Label("LAN Speed", systemImage: "clock.badge.checkmark")
                        .tag(10)
                }
            }
            .listStyle(.sidebar)
            .frame(width: 180)

            Divider()

            // Keep one stable detail pane when the selected section changes,
            // including sections that contain their own split view.
            ZStack {
                switch selectedTab {
                case 0:
                    SpeedTestView(viewModel: viewModel, selectedTab: $selectedTab)
                case 1:
                    ResultsView(
                        result: viewModel.currentResult,
                        verboseOutput: viewModel.verboseOutput
                    )
                case 2:
                    HistoryView(results: viewModel.results, viewModel: viewModel)
                case 3:
                    SettingsView(
                        config: $viewModel.testConfiguration,
                        availableInterfaces: viewModel.availableInterfaces
                    )
                    .task { await viewModel.loadInterfaces() }
                case 4:
                    NetworkToolsView(historyManager: historyManager)
                case 5:
                    MultiServerTestView(historyManager: historyManager)
                case 6:
                    GeoTracerouteView(session: routeMapSession)
                case 7:
                    MultiServerHistoryView(historyManager: historyManager)
                case 8:
                    NetworkToolsHistoryView(historyManager: historyManager)
                case 9:
                    LANSpeedTestView(historyManager: historyManager)
                case 10:
                    LANSpeedHistoryView(historyManager: historyManager)
                case 11:
                    VPNComparisonView()
                default:
                    Text("Select an option")
                }
            }
            .frame(minWidth: 500, maxWidth: .infinity, maxHeight: .infinity)
            // Scroll content must stop at the detail pane, below the toolbar.
            .clipped()
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(sectionTitle)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
            }
            .compactToolbarBackground()

            ToolbarItemGroup(placement: .primaryAction) {
                // Clear button — history tab only
                if selectedTab == 2 {
                    Button(action: { viewModel.clearHistory() }) {
                        Image(systemName: "trash")
                            .resizable().aspectRatio(contentMode: .fit)
                            .frame(width: 16, height: 16)
                    }
                    .help("Clear History")
                    .disabled(viewModel.results.isEmpty)
                    .buttonStyle(CompactToolbarButtonStyle())
                }

                // Share button — results tab only
                if selectedTab == 1 {
                    Button(action: { showExportSheet = true }) {
                        Image(systemName: "square.and.arrow.up")
                            .resizable().aspectRatio(contentMode: .fit)
                            .frame(width: 16, height: 16)
                    }
                    .help("Share Result")
                    .disabled(viewModel.currentResult == nil)
                    .buttonStyle(CompactToolbarButtonStyle())
                }

                // AppStorage restores the last selected unit on every launch.
                ToolbarSpeedUnitSelector(selection: $speedUnitRaw)
                    .padding(.trailing, 8)
            }
            .compactToolbarBackground()
        }
        .toolbarRole(.editor)
        .toolbarBackground(.visible, for: .windowToolbar)
        .overlay(alignment: .top) {
            // Keep the toolbar boundary visible with the hidden-titlebar style.
            Divider()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .onReceive(NotificationCenter.default.publisher(for: .runSpeedTest)) { _ in
            selectedTab = 0
            Task { await viewModel.runTest() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .cancelSpeedTest)) { _ in
            viewModel.cancelTest()
        }
        .onReceive(NotificationCenter.default.publisher(for: .clearHistory)) { _ in
            viewModel.clearHistory()
        }
        .sheet(isPresented: $showExportSheet) {
            ExportSheet(viewModel: viewModel)
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK") {
                viewModel.showError = false
            }
        } message: {
            Text(viewModel.errorMessage ?? "Unknown error")
        }
    }
}

struct SpeedTestView: View {
    @ObservedObject var viewModel: NetworkQualityViewModel
    @Binding var selectedTab: Int
    @AppStorage("speedUnit") private var speedUnitRaw = SpeedUnit.mbps.rawValue
    @AppStorage("showLiveConnectionInfo") private var showConnectionInfo = false
    @StateObject private var connection = LiveConnectionModel()
    @ObservedObject private var geoIPService = GeoIPService.shared
    @ObservedObject private var publicIPVisibility = PublicIPVisibility.shared

    private var speedUnit: SpeedUnit {
        SpeedUnit(rawValue: speedUnitRaw) ?? .mbps
    }

    /// Compact one-line summary shown on the collapsed disclosure row.
    private var connectionSummary: String {
        guard let md = connection.metadata else { return "Connection Info" }
        var parts = [md.connectionType.rawValue]
        if let ip = md.localIPAddress { parts.append("LAN \(ip)") }
        if let publicIP = geoIPService.publicIP?.ip {
            parts.append(publicIPVisibility.isRevealed ? "WAN \(publicIP)" : "WAN Hidden")
        }
        if md.vpnActive == true { parts.append(md.vpnName ?? "VPN") }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 16) {
                    // Test mode picker at top
                    HStack(spacing: 4) {
                        Button("Parallel") {
                            viewModel.testConfiguration.mode = .parallel
                        }
                        .buttonStyle(FCPToolbarButtonStyle(isOn: viewModel.testConfiguration.mode == .parallel))

                        Button("Sequential") {
                            viewModel.testConfiguration.mode = .sequential
                        }
                        .buttonStyle(FCPToolbarButtonStyle(isOn: viewModel.testConfiguration.mode == .sequential))
                    }
                    .disabled(viewModel.isRunning)
                    .padding(.top, 12)

                    // Start/Stop button
                    Button(action: {
                        if viewModel.isRunning {
                            viewModel.cancelTest()
                        } else {
                            Task {
                                await viewModel.runTest()
                            }
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(viewModel.isRunning ? Color.red.opacity(0.1) : Color.accentColor.opacity(0.1))
                                .frame(width: 50, height: 50)

                            if viewModel.isRunning {
                                Circle()
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 3)
                                    .frame(width: 44, height: 44)

                                // Use TimelineView for smooth continuous animation
                                TimelineView(.animation) { timeline in
                                    let seconds = timeline.date.timeIntervalSinceReferenceDate
                                    Circle()
                                        .trim(from: 0, to: 0.3)
                                        .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                        .frame(width: 44, height: 44)
                                        .rotationEffect(.degrees(seconds * 90))
                                }

                                Text(String(format: "%.0fs", viewModel.service.elapsedTime))
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                            } else {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 18))
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    // Speed gauges
                    HStack(spacing: 50) {
                        SpeedGaugeView(
                            title: "Download",
                            speed: viewModel.isRunning ?
                                viewModel.currentDownloadSpeed :
                                (viewModel.currentResult?.downloadSpeedMbps ?? 0),
                            maxSpeed: max(viewModel.maxDownloadSpeed, 1000),
                            color: .blue,
                            icon: "arrow.down.circle.fill",
                            speedUnit: speedUnit,
                            showTitle: false,
                            size: 130
                        )

                        SpeedGaugeView(
                            title: "Upload",
                            speed: viewModel.isRunning ?
                                viewModel.currentUploadSpeed :
                                (viewModel.currentResult?.uploadSpeedMbps ?? 0),
                            maxSpeed: max(viewModel.maxUploadSpeed, 1000),
                            color: .green,
                            icon: "arrow.up.circle.fill",
                            speedUnit: speedUnit,
                            showTitle: false,
                            size: 130
                        )
                    }

                    Spacer()

                    // Stats row
                    if let result = viewModel.currentResult, !viewModel.isRunning {
                        HStack(spacing: 20) {
                            StatPill(
                                icon: "clock",
                                label: "Latency",
                                value: result.baseRtt.map { String(format: "%.0f ms", $0) } ?? "N/A",
                                color: .orange
                            )
                            StatPill(
                                icon: "gauge.with.dots.needle.67percent",
                                label: "RPM",
                                value: result.responsivenessValue.map { "\($0)" } ?? "N/A",
                                color: .purple
                            )
                            if let rtt = result.baseRtt, let rpm = result.responsivenessValue, rpm > 0 {
                                let grade = BufferbloatVisualization.BufferbloatGrade.grade(idleLatencyMs: rtt, rpm: rpm)
                                StatPill(
                                    icon: "waveform.path.ecg",
                                    label: "Bufferbloat",
                                    value: grade.rawValue,
                                    color: grade.color
                                )
                            }
                        }

                        // Insight summary with link to details
                        Button {
                            selectedTab = 1
                        } label: {
                            HStack {
                                CompactInsightSummary(result: result)
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .help("View detailed insights and bufferbloat analysis")
                    }

                    Spacer()

                    // Live connection info — populated on launch, before any test runs
                    DisclosureGroup(isExpanded: $showConnectionInfo) {
                        if let md = connection.metadata {
                            NetworkMetadataSection(metadata: md)
                                .padding(.top, 4)
                        }
                    } label: {
                        Label(connectionSummary, systemImage: connection.metadata?.connectionType.icon ?? "network")
                            .font(.subheadline)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                }
                .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.currentResult?.id)
        .onAppear {
            connection.start()
            // Resolve the external IP up front so it shows before the panel is expanded
            Task { await geoIPService.fetchPublicIP() }
            Task { await geoIPService.fetchDualStack() }
        }
    }
}

struct StatPill: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.system(size: 12))
            Text(label)
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(color.opacity(0.1))
        .clipShape(Capsule())
    }
}

/// Captures local network metadata on appear and re-captures whenever the
/// network path changes (Wi-Fi switch, VPN connect/disconnect, etc.), so the
/// Connection Info panel is live and accurate before any test runs.
@MainActor
final class LiveConnectionModel: ObservableObject {
    @Published var metadata: NetworkMetadata?

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "LiveConnectionModel.path")
    private var started = false

    func start() {
        refresh()
        guard !started else { return }
        started = true
        monitor.pathUpdateHandler = { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
                // The path changed (Wi-Fi switch, VPN toggle…) so the external IP
                // may have changed too — bypass the 5-minute cache.
                await GeoIPService.shared.fetchPublicIP(forceRefresh: true)
                await GeoIPService.shared.fetchDualStack(forceRefresh: true)
            }
        }
        monitor.start(queue: queue)
    }

    func refresh() {
        metadata = NetworkInfoService.shared.getCurrentMetadata()
    }

    deinit {
        monitor.cancel()
    }
}

struct HistoryView: View {
    let results: [NetworkQualityResult]
    @ObservedObject var viewModel: NetworkQualityViewModel
    @State private var exportPresented = false
    @State private var selectedResult: NetworkQualityResult?

    var body: some View {
        VStack {
            if results.isEmpty {
                ContentUnavailableView(
                    "No Test History",
                    systemImage: "clock",
                    description: Text("Run speed tests to build history")
                )
            } else {
                List {
                    ForEach(results.reversed()) { result in
                        HistoryRow(result: result)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedResult = result
                            }
                    }
                }
                .listStyle(.inset)
            }
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button(action: { exportPresented = true }) {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
                .disabled(results.isEmpty)
            }
        }
        .sheet(isPresented: $exportPresented) {
            ExportSheet(viewModel: viewModel)
        }
        .sheet(item: $selectedResult) { result in
            HistoryDetailSheet(result: result, allResults: results, viewModel: viewModel)
        }
    }
}

struct HistoryDetailSheet: View {
    let result: NetworkQualityResult
    var allResults: [NetworkQualityResult] = []
    @ObservedObject var viewModel: NetworkQualityViewModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("speedUnit") private var speedUnitRaw = SpeedUnit.mbps.rawValue
    @State private var showShareSheet = false

    private var speedUnit: SpeedUnit {
        SpeedUnit(rawValue: speedUnitRaw) ?? .mbps
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header with date/time and speeds
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(result.timestamp, style: .date)
                                .font(.title2.weight(.semibold))
                            Text(result.timestamp, style: .time)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        HStack(spacing: 20) {
                            VStack(alignment: .trailing) {
                                Text(speedUnit.formatBps(result.dlThroughput))
                                    .font(.title3.weight(.semibold))
                                    .foregroundStyle(.blue)
                                Text("Download")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            VStack(alignment: .trailing) {
                                Text(speedUnit.formatBps(result.ulThroughput))
                                    .font(.title3.weight(.semibold))
                                    .foregroundStyle(.green)
                                Text("Upload")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding()
                    .background(Color.secondary.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // Network metadata section
                    if let metadata = result.networkMetadata {
                        NetworkMetadataSection(metadata: metadata)
                    }

                    // Full insights view
                    InsightsView(result: result)
                }
                .padding()
            }
            .navigationTitle("Test Details")
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button {
                        showShareSheet = true
                    } label: {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ExportSheet(viewModel: viewModel, specificResult: result)
            }
        }
        .frame(minWidth: 500, minHeight: 600)
    }
}

/// Deliberately session-only: revealing an address must never persist across launches.
@MainActor
private final class PublicIPVisibility: ObservableObject {
    static let shared = PublicIPVisibility()
    @Published var isRevealed = false

    func localIPv6Display(_ address: String) -> String {
        // A local interface's IPv6 can be globally routable. Only ULA (fc00::/7)
        // is private; conceal other/unknown forms until explicitly revealed.
        let isPrivate: Bool
        if let parsed = IPv6Address(address) {
            isPrivate = (parsed.rawValue[0] & 0xfe) == 0xfc
        } else {
            isPrivate = false
        }
        return isRevealed || isPrivate ? address : "Hidden"
    }
}

private struct PublicIPVisibilityButton: NSViewRepresentable {
    @Binding var isRevealed: Bool

    func makeNSView(context: Context) -> NSButton {
        let button = NSButton(title: "", target: context.coordinator, action: #selector(Coordinator.toggleVisibility))
        button.bezelStyle = .rounded
        button.controlSize = .small
        button.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        return button
    }

    func updateNSView(_ button: NSButton, context: Context) {
        context.coordinator.isRevealed = $isRevealed
        button.title = isRevealed ? "Hide public IPs" : "Show public IPs"
        button.toolTip = "Show or hide public IP addresses and their location throughout Connection Info. Hidden again when the app launches."
        button.invalidateIntrinsicContentSize()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(isRevealed: $isRevealed)
    }

    @MainActor
    final class Coordinator: NSObject {
        var isRevealed: Binding<Bool>

        init(isRevealed: Binding<Bool>) {
            self.isRevealed = isRevealed
        }

        @objc func toggleVisibility() {
            isRevealed.wrappedValue.toggle()
        }
    }
}

struct NetworkMetadataSection: View {
    let metadata: NetworkMetadata
    @ObservedObject private var locationManager = LocationPermissionManager.shared
    @ObservedObject private var geoIPService = GeoIPService.shared
    @ObservedObject private var publicIPVisibility = PublicIPVisibility.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: metadata.connectionType.icon)
                    .foregroundStyle(.blue)
                Text("Connection Info")
                    .font(.headline)
                Spacer()
                PublicIPVisibilityButton(isRevealed: $publicIPVisibility.isRevealed)
                    .fixedSize()
                if geoIPService.dualStackStatus != .unknown {
                    DualStackBadge(status: geoIPService.dualStackStatus)
                }
                Text(metadata.connectionType.rawValue)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // Connection details grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 10) {
                // Interface
                MetadataItem(label: "Interface", value: metadata.interfaceName)

                // Local IP Addresses
                if let ip = metadata.localIPAddress {
                    MetadataItem(label: "Local IPv4", value: ip)
                }
                if let ipv6 = metadata.localIPv6Address, !ipv6.isEmpty {
                    MetadataItem(label: "Local IPv6", value: publicIPVisibility.localIPv6Display(ipv6))
                }

                // LAN routing details
                if let gateway = metadata.gatewayIPAddress {
                    MetadataItem(label: "Gateway", value: gateway)
                }
                if let mask = metadata.subnetMask {
                    MetadataItem(label: "Subnet Mask", value: mask)
                }
                if let mtu = metadata.mtu {
                    MetadataItem(label: "MTU", value: "\(mtu)")
                }
                if let dns = metadata.dnsServers, !dns.isEmpty {
                    MetadataItem(label: "DNS", value: dns.joined(separator: ", "))
                }

                // Privacy: VPN / proxy in use
                if metadata.vpnActive == true {
                    MetadataItem(
                        label: "VPN",
                        value: metadata.vpnName ?? "Active",
                        valueColor: .blue
                    )
                }
                if metadata.proxyActive == true {
                    MetadataItem(
                        label: "Proxy",
                        value: metadata.proxyDescription ?? "Active",
                        valueColor: .orange
                    )
                }

                // Public IP Address
                if geoIPService.isLoadingPublicIP {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Public IP")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 4) {
                            ProgressView()
                                .scaleEffect(0.6)
                            Text("Fetching...")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else if geoIPService.publicIP != nil, !publicIPVisibility.isRevealed {
                    MetadataItem(label: "Public IP", value: "Hidden")
                } else if let publicIP = geoIPService.publicIP {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Public IP")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 4) {
                            Text(publicIP.ip)
                                .font(.subheadline)
                            let location = compactLocation(publicIP)
                            if !location.isEmpty {
                                Text("(\(location))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Surface whichever public stack the geo lookup above didn't show,
                // so dual-stack connections display both addresses.
                if let v6 = geoIPService.publicIPv6, v6 != geoIPService.publicIP?.ip {
                    MetadataItem(label: "Public IPv6", value: publicIPVisibility.isRevealed ? v6 : "Hidden")
                }
                if let v4 = geoIPService.publicIPv4, v4 != geoIPService.publicIP?.ip {
                    MetadataItem(label: "Public IPv4", value: publicIPVisibility.isRevealed ? v4 : "Hidden")
                }

                // WiFi-specific info
                if metadata.connectionType == .wifi {
                    if let ssid = metadata.wifiSSID {
                        MetadataItem(label: "Network", value: ssid)
                    } else {
                        // No SSID - show button to request permission
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Network")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Button {
                                locationManager.requestPermission()
                            } label: {
                                Label("Enable WiFi Name", systemImage: "location")
                                    .font(.caption)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    if let rssi = metadata.wifiRSSI, let quality = metadata.signalQuality {
                        MetadataItem(
                            label: "Signal",
                            value: "\(quality) (\(rssi) dBm)",
                            valueColor: signalColor(rssi)
                        )
                    }

                    if let channel = metadata.wifiChannel, let band = metadata.wifiBand {
                        MetadataItem(label: "Channel", value: "\(channel) (\(band.rawValue))")
                    }

                    if let txRate = metadata.wifiTxRate {
                        MetadataItem(label: "Link Speed", value: String(format: "%.0f Mbps", txRate))
                    }

                    if let security = metadata.wifiSecurity, security != .unknown {
                        MetadataItem(label: "Security", value: security.rawValue)
                    }
                }
            }
        }
        .padding()
        .background(Color.blue.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear {
            // Fetch public IP and dual-stack reachability when the section appears
            Task {
                await geoIPService.fetchPublicIP()
            }
            Task {
                await geoIPService.fetchDualStack()
            }
        }
    }

    /// Returns a compact location string (city, country code)
    private func compactLocation(_ location: GeoIPLocation) -> String {
        var parts: [String] = []
        if let city = location.city {
            parts.append(city)
        }
        if let countryCode = location.countryCode {
            parts.append(countryCode)
        }
        return parts.joined(separator: ", ")
    }

    private func signalColor(_ rssi: Int) -> Color {
        switch rssi {
        case -50...0: return .green
        case -60..<(-50): return .blue
        case -70..<(-60): return .orange
        default: return .red
        }
    }
}

struct MetadataItem: View {
    let label: String
    let value: String
    var valueColor: Color = .primary

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(valueColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Compact capsule indicating IPv4/IPv6 reachability of the current connection.
struct DualStackBadge: View {
    let status: GeoIPService.DualStackStatus

    private var color: Color {
        switch status {
        case .dualStack: return .green
        case .ipv4Only, .ipv6Only: return .orange
        case .none: return .red
        case .unknown: return .secondary
        }
    }

    var body: some View {
        Text(status.label)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

struct HistoryRow: View {
    let result: NetworkQualityResult
    @AppStorage("speedUnit") private var speedUnitRaw = SpeedUnit.mbps.rawValue

    private var speedUnit: SpeedUnit {
        SpeedUnit(rawValue: speedUnitRaw) ?? .mbps
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(result.timestamp, style: .date)
                    .font(.headline)
                Text(result.timestamp, style: .time)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 16) {
                VStack(alignment: .trailing) {
                    Text("Download")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(speedUnit.formatBps(result.dlThroughput))
                        .foregroundStyle(.blue)
                }

                VStack(alignment: .trailing) {
                    Text("Upload")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(speedUnit.formatBps(result.ulThroughput))
                        .foregroundStyle(.green)
                }

                if let latency = result.baseRtt {
                    VStack(alignment: .trailing) {
                        Text("Latency")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(String(format: "%.0f ms", latency))
                            .foregroundStyle(.orange)
                    }
                }

                if let rpm = result.responsivenessValue {
                    VStack(alignment: .trailing) {
                        Text("RPM")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("\(rpm)")
                            .foregroundStyle(.purple)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .font(.system(.body, design: .rounded))
        }
        .padding(.vertical, 4)
    }
}

enum ShareOption: String, CaseIterable, Identifiable {
    case image = "Share Card"
    case pdf = "PDF Report"
    case csv = "CSV Data"
    case json = "JSON Data"
    case text = "Text Summary"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .image: return "photo"
        case .pdf: return "doc.richtext"
        case .csv: return "tablecells"
        case .json: return "curlybraces"
        case .text: return "text.alignleft"
        }
    }

    var description: String {
        switch self {
        case .image: return "Visual card for social sharing"
        case .pdf: return "Branded report with insights"
        case .csv: return "Spreadsheet-compatible format"
        case .json: return "Developer-friendly format"
        case .text: return "Plain text summary"
        }
    }

    var canCopy: Bool {
        switch self {
        case .image, .csv, .json, .text: return true
        case .pdf: return false
        }
    }

    var fileExtension: String {
        switch self {
        case .image: return "png"
        case .pdf: return "pdf"
        case .csv: return "csv"
        case .json: return "json"
        case .text: return "txt"
        }
    }

    var contentType: UTType {
        switch self {
        case .image: return .png
        case .pdf: return .pdf
        case .csv: return .commaSeparatedText
        case .json: return .json
        case .text: return .plainText
        }
    }
}

struct ExportSheet: View {
    @ObservedObject var viewModel: NetworkQualityViewModel
    var specificResult: NetworkQualityResult? = nil  // If set, share this specific result
    @Environment(\.dismiss) private var dismiss
    @State private var selectedOption: ShareOption = .image
    @State private var copiedFeedback = false
    @State private var cardImage: NSImage?

    private var currentResult: NetworkQualityResult? {
        specificResult ?? viewModel.results.last
    }

    private var resultsForExport: [NetworkQualityResult] {
        if specificResult != nil {
            return [specificResult!]
        }
        return viewModel.results
    }

    var body: some View {
        HStack(spacing: 0) {
            // Sidebar
            VStack(alignment: .leading, spacing: 4) {
                Text("Share & Export")
                    .font(.headline)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)

                ForEach(ShareOption.allCases) { option in
                    sidebarButton(option)
                }

                Spacer()

                if specificResult != nil {
                    Text("1 test selected")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 12)
                } else {
                    Text("\(viewModel.results.count) results")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 12)
                }
            }
            .padding(.vertical, 16)
            .frame(width: 160)
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Content area
            VStack(spacing: 16) {
                // Preview
                previewArea
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Action buttons
                HStack {
                    if selectedOption.canCopy {
                        Button {
                            copyToClipboard()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: copiedFeedback ? "checkmark" : "doc.on.doc")
                                Text(copiedFeedback ? "Copied!" : "Copy")
                            }
                        }
                    }

                    Button("Save...") {
                        saveToFile()
                    }

                    Spacer()

                    Button("Done") {
                        dismiss()
                    }
                    .keyboardShortcut(.defaultAction)
                }
            }
            .padding()
        }
        .frame(width: 700, height: 500)
        .onAppear {
            generateCardImage()
        }
        .onChange(of: selectedOption) { _, _ in
            if selectedOption == .image {
                generateCardImage()
            }
        }
    }

    private func sidebarButton(_ option: ShareOption) -> some View {
        Button {
            selectedOption = option
        } label: {
            HStack(spacing: 10) {
                Image(systemName: option.icon)
                    .font(.system(size: 14))
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: 1) {
                    Text(option.rawValue)
                        .font(.system(size: 12, weight: .medium))
                    Text(option.description)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selectedOption == option ? Color.accentColor.opacity(0.15) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
    }

    @ViewBuilder
    private var previewArea: some View {
        switch selectedOption {
        case .image:
            imagePreview
        case .pdf:
            pdfPreview
        case .csv:
            textPreview(content: exportCSV())
        case .json:
            textPreview(content: exportJSON())
        case .text:
            textPreview(content: textSummary)
        }
    }

    private var imagePreview: some View {
        VStack(spacing: 16) {
            if let image = cardImage {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            } else if let result = currentResult {
                ShareableResultCardView(result: result)
                    .scaleEffect(0.6)
            } else {
                noResultsView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.secondary.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var pdfPreview: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.richtext.fill")
                .font(.system(size: 48))
                .foregroundStyle(.blue)

            Text("PDF Report")
                .font(.title2.weight(.semibold))

            Text("Generate a branded PDF report with:")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 6) {
                Label("Speed test results", systemImage: "gauge.with.dots.needle.bottom.50percent")
                Label("Quality metrics and ratings", systemImage: "star")
                Label("Network connection details", systemImage: "wifi")
                Label("Recommendations and insights", systemImage: "lightbulb")
                if resultsForExport.count > 1 {
                    Label("Historical trends (\(resultsForExport.count) tests)", systemImage: "chart.line.uptrend.xyaxis")
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.secondary.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func textPreview(content: String) -> some View {
        ScrollView {
            Text(content)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.secondary.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var noResultsView: some View {
        VStack(spacing: 12) {
            Image(systemName: "network")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("No Results")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Run a test first")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
        }
    }

    private var textSummary: String {
        guard let result = currentResult else { return "No results available" }

        var text = "Network Quality Test Results\n"
        text += "============================\n\n"
        text += "Download: \(SpeedUnit.mbps.formatBps(result.dlThroughput))\n"
        text += "Upload: \(SpeedUnit.mbps.formatBps(result.ulThroughput))\n"

        if let rpm = result.responsivenessValue {
            text += "Responsiveness: \(rpm) RPM (\(result.responsivenessRating))\n"
        }

        if let rtt = result.baseRtt {
            text += "Latency: \(String(format: "%.1f", rtt)) ms\n"
        }

        text += "\nTested: \(result.timestamp.formatted())\n"
        text += "Tested with NetworkQuality app"

        return text
    }

    private func generateCardImage() {
        guard let result = currentResult else { return }
        Task { @MainActor in
            let cardView = ShareableResultCardView(result: result)
            let renderer = ImageRenderer(content: cardView)
            renderer.scale = 2.0
            if let cgImage = renderer.cgImage {
                cardImage = NSImage(cgImage: cgImage, size: NSSize(width: 440, height: 520))
            }
        }
    }

    private func copyToClipboard() {
        let pasteboard = NSPasteboard.general
        let copied: Bool

        switch selectedOption {
        case .image:
            let image = cardImage ?? currentResult.flatMap { ShareableResultCardView(result: $0).renderAsImage() }
            guard let image else {
                ExportFailurePresenter.preparationFailed { copyToClipboard() }
                return
            }
            pasteboard.clearContents()
            copied = pasteboard.writeObjects([image])
        case .csv:
            pasteboard.clearContents()
            copied = pasteboard.setString(exportCSV(), forType: .string)
        case .json:
            do {
                let data = try exportJSONData()
                pasteboard.clearContents()
                copied = pasteboard.setString(String(decoding: data, as: UTF8.self), forType: .string)
            } catch {
                ExportFailurePresenter.preparationFailed { copyToClipboard() }
                return
            }
        case .text:
            pasteboard.clearContents()
            copied = pasteboard.setString(textSummary, forType: .string)
        case .pdf:
            return
        }

        guard copied else {
            ExportFailurePresenter.preparationFailed { copyToClipboard() }
            return
        }
        copiedFeedback = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            copiedFeedback = false
        }
    }

    private func exportCSV() -> String {
        if specificResult != nil, let result = currentResult {
            // Export single result
            return viewModel.exportSingleResultCSV(result)
        }
        return viewModel.exportResultsCSV()
    }

    private func exportJSON() -> String {
        if specificResult != nil, let result = currentResult {
            // Export single result
            return viewModel.exportSingleResultJSON(result)
        }
        return viewModel.exportResultsJSON()
    }

    private func exportJSONData() throws -> Data {
        if specificResult != nil, let result = currentResult {
            return try viewModel.exportSingleResultJSONData(result)
        }
        return try viewModel.exportResultsJSONData()
    }

    private func saveToFile() {
        switch selectedOption {
        case .image:
            if let result = currentResult {
                Task { @MainActor in
                    ShareService.shared.saveResultCard(result: result)
                }
            }
        case .pdf:
            if let result = currentResult {
                Task { @MainActor in
                    PDFReportService.shared.saveReport(for: result, history: resultsForExport)
                }
            }
        case .csv, .json, .text:
            let panel = NSSavePanel()
            panel.allowedContentTypes = [selectedOption.contentType]
            panel.nameFieldStringValue = "network-quality.\(selectedOption.fileExtension)"

            if panel.runModal() == .OK, let url = panel.url {
                let data: Data
                do {
                    switch selectedOption {
                    case .csv: data = Data(exportCSV().utf8)
                    case .json: data = try exportJSONData()
                    case .text: data = Data(textSummary.utf8)
                    default: return
                    }
                } catch {
                    ExportFailurePresenter.preparationFailed { saveToFile() }
                    return
                }
                ExportFailurePresenter.save(data, to: url) { saveToFile() }
            }
        }
    }
}

#Preview {
    ContentView()
        .frame(width: 900, height: 700)
}
