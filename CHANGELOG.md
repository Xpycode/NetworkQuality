# Changelog

## Unreleased

### v1.1.1: Layout & Screenshot Privacy

#### Fixed
- Scrolling content stays below the toolbar on Speed Test and Results.
- Expanded Connection Info scrolls with the Speed Test page, keeping all fields reachable in smaller windows.

#### Privacy
- Public IP addresses and their location start hidden on every launch. Use **Show public IPs / Hide public IPs** in Connection Info to reveal or hide them across the panel and WAN summary.


### v1.1.0: Connection Info & App Shell

*(Supersedes the unreleased v1.0.3 — its App Shell work ships here instead.)*

#### New Features
- **Connection Info diagnostics**: local IPv4 + IPv6 addresses (loopback/link-local filtered out), independent public IPv4/IPv6 lookups with a dual-stack badge, plus gateway, subnet, MTU, and DNS servers. Local details are read natively via `getifaddrs` and `SCDynamicStore`; public addresses use ipify and ipinfo.io
- **VPN & proxy detection** shown alongside the connection details
- **Live pre-test panel**: Connection Info is populated before any test runs
- **Bufferbloat letter grade (A+…F)** keyed on estimated absolute added latency under load (loaded latency derived from RPM, minus idle latency), complementing the existing severity label
- **Automatic updates via Sparkle** — the app now checks for new versions and offers one-click updates (App menu → Check for Updates)

#### Privacy
- **Connection metadata filtering**: local IP addresses, DNS servers, gateway, SSID/BSSID, and proxy details are excluded from serialized connection metadata and speed-test exports; live in-app display is unaffected. Diagnostic histories and shares intentionally retain target hosts, traceroute hop hostnames/IPs, and DNS answers. Public-IP/geographic lookups contact ipify and ipinfo.io; speed tests contact their providers, and Sparkle uses GitHub for its feed and downloads.

#### UI
- **App Shell Standard adopted**: dark theme, hidden title bar, HSplitView with position autosave, FCP-style toolbar buttons
- Segmented pickers replaced at four sites (fixes white-on-white controls in dark mode)
- History toolbar icons and light-mode share cards
- Section title and speed-unit controls in the toolbar; speed units persist across launches
- Last Parallel/Sequential Speed Test mode and Connection Info expansion state persist across launches

---

## 2026-04-14

### v1.0.2: Launch Performance

#### Performance
- **Cold launch dropped from 3–5s to ~197ms on M4 Pro** (≈25× faster)
  - Removed a `DispatchSemaphore.wait(timeout: 5)` that blocked the MainActor during `NetworkQualityViewModel.init()`. The semaphore waited on a `Task` that inherited MainActor isolation and could never make progress while main was blocked, so every launch hit the 5-second timeout before falling back to default interfaces.
  - Network interfaces are now loaded lazily via SwiftUI's `.task` modifier when the Settings view appears, using structured concurrency with automatic cancellation.

#### Internal
- Project reorganized into numbered folders (`01_Project/`, `03_Screenshots/`, `docs/`) to match the Directions workflow structure.

---

## 2025-12-03

### UI-8: Multi-Server Testing

#### New Features
- **Multi-Server Speed Testing**: Compare speeds across three major server infrastructures
  - Apple (networkQuality command)
  - Cloudflare (speed.cloudflare.com)
  - M-Lab NDT7 (WebSocket-based testing)
- **Provider Cards**: Individual test cards for each provider
  - Progress indicator with current speed
  - Download/Upload results with latency
  - Server location display
  - Individual "Retest" functionality
- **Comparison View**: Visual comparison of results
  - Speed bars sorted by performance
  - Color-coded by provider
  - Summary table with all metrics
- **Toolbar Integration**: "Run All Tests" button runs sequential tests

#### Technical Implementation
- Cloudflare: HTTP GET/POST to `speed.cloudflare.com/__down` and `__up`
- M-Lab NDT7: WebSocket protocol with Locate API server discovery
- Sequential testing to avoid network interference between providers

#### Files Added
- `MultiServerTestService.swift`: Provider protocol, Cloudflare, M-Lab, Apple implementations
- `MultiServerTestView.swift`: UI with provider cards and comparison charts

---

## 2025-12-02

### UI-7: Network Tools

#### New Features
- **Network Tools Section**: New sidebar section with diagnostic tools
- **Ping Tool**:
  - Real-time ping with color-coded latency
  - Statistics summary (min/avg/max/loss)
  - Auto-scrolling results list
  - Start/Stop functionality
- **Traceroute Tool**:
  - Visual hop-by-hop path display
  - RTT times for each hop
  - Timeout detection (* * *)
  - Hostname and IP resolution
- **DNS Lookup Tool**:
  - Multiple record types (A, AAAA, CNAME, MX, TXT, NS)
  - TTL display
  - Color-coded record type badges

#### Files Added
- `NetworkToolsView.swift`: UI for all three tools
- `NetworkToolsService.swift`: PingService, TracerouteService, DNSLookupService

---

### UI-6: CSV Export

#### New Features
- **CSV Export Format**: Export history data in spreadsheet-friendly CSV format
  - Toggle between CSV and JSON formats in export dialog
  - Includes all data: speeds, responsiveness, latency, network metadata
  - Proper CSV escaping for values containing commas or quotes
- **Enhanced Export Dialog**:
  - Format picker (CSV/JSON) in header
  - Copy feedback animation
  - Result count display
  - Wider dialog for better readability

#### CSV Columns
Timestamp, Download (Mbps), Upload (Mbps), Responsiveness (RPM), Latency (ms), Interface, Connection Type, WiFi SSID, WiFi Band, WiFi Channel, Signal Quality, Signal (dBm), Link Speed (Mbps)

---

### UI-5: Shareable Result Cards

#### New Features
- **Share Button**: Added share menu to Results view with multiple options
  - Copy Image: Copies a beautiful result card to clipboard
  - Save Image: Saves result card as PNG file
  - Share Text: Shares formatted text summary via macOS share sheet
- **Result Card Design**: Visually appealing card for social sharing
  - Header with gradient (blue to purple) and overall quality rating
  - Download/Upload speeds in colored metric boxes
  - Responsiveness (RPM) and Latency with rating badges
  - Network info section showing connection type, WiFi name, band, signal quality
  - Footer with timestamp and app branding
  - Rendered at 2x scale (retina quality)

#### Files Added
- `ShareableResultCardView.swift`: Card UI, image rendering, ShareService, ShareMenuButton

---

### UI-4: Rich Network Metadata and Location Permission

#### New Features
- **Network Metadata Capture**: Store detailed connection info with each test
  - Connection type (WiFi/Ethernet)
  - Interface name, local IP address
  - WiFi details: RSSI signal strength, channel, band (2.4/5/6 GHz), link speed, security type
- **SSID Access with Location Permission**:
  - "Enable WiFi Name" button to request location permission
  - Custom privacy message: "No location data is collected, stored, or shared"
  - System dialog shows explanation from Info.plist
- **Connection Info Section**: Shows in Results (both Insights and Raw Data tabs) and History detail view
  - Signal quality color-coded (Excellent/Good/Fair/Weak/Poor)
  - Displays all WiFi metrics in organized grid

#### Files Added
- `NetworkMetadata.swift`: NetworkMetadata model, NetworkInfoService, LocationPermissionManager

---

### UI-3: Bufferbloat Visualization and Insights Improvements

#### New Features
- **Bufferbloat Visualization**: Visual comparison of idle vs loaded latency
  - Bar chart showing latency increase under load
  - Severity rating (Minimal/Moderate/Significant/Severe) with color coding
  - Latency multiplier display (e.g., "5.6× slower")
  - Expandable "What is bufferbloat?" educational section
- **RPM Rating Mode Toggle**: Switch between Practical and IETF thresholds in Settings
  - Practical: Real-world thresholds for typical home networks
  - IETF: Official RFC thresholds from draft-ietf-ippm-responsiveness
- **Clickable History Rows**: Open full detail sheet with insights for any past test
- **Clickable Insight Summary**: Main view summary navigates to Results tab
- **Fully Clickable Expandable Sections**: "What is bufferbloat?" and "Verbose Output" headers are now fully clickable (not just the chevron)

#### Bug Fixes
- Fixed "Publishing changes from within view updates" warning by throttling objectWillChange
- Fixed animation stutter by using TimelineView for smooth rotation

#### Files Added
- `NetworkInsights.swift`: Plain-language explanations, RPM thresholds, speed capabilities
- `InsightsView.swift`: Full insights UI with bufferbloat visualization

---

## 2025-12-01

### UI-2: Speed Unit Toggle, Progress Indicator, and UI Polish

#### New Features
- **Speed Unit Toggle**: Added MB/s and Mbit/s toggle in toolbar, available across all views
  - Uses `SpeedUnit` enum with automatic unit scaling (KB/s, MB/s, GB/s or Kbit/s, Mbit/s, Gbit/s)
  - Persisted via `@AppStorage("speedUnit")`
- **Test Mode Toggle**: Added Parallel/Sequential picker below start button on main screen
- **Indeterminate Progress Animation**: Replaced percentage-based progress with smooth rotating arc
  - Shows elapsed time in center of button during test
  - Continuous rotation avoids issues with unpredictable test duration
- **Latency in History**: History view now shows Latency alongside Download, Upload, and RPM

#### UI Improvements
- Moved speed unit toggle to toolbar center (`.principal` placement)
- Centered main UI elements (gauges, button, mode picker) with Spacers
- Stats row (Latency, RPM) now fixed at bottom with reserved height - no layout shift
- Reduced minimum window height from 600 to 450 pixels
- Removed Speed Graph view (unnecessary feature)

#### Bug Fixes
- **Disabled App Sandbox**: Set `ENABLE_APP_SANDBOX = NO` to allow `networkQuality` and `script` subprocess execution
- Fixed StatPill to show both label and value text

#### Research Notes
- Investigated progress indicator UX patterns from Speedtest.net, Fast.com, and UX best practices
- Determinate progress only appropriate when completion can be tracked
- Speed tests use indeterminate animation + current measurement as feedback
- Line-count based progress unreliable (varies with network speed and test mode)

---

### UI-1: Compact UI Redesign and Cancellation Fix (earlier session)

#### UI Changes
- Removed redundant/duplicate UI elements:
  - `QuickStatsView` (duplicated speed gauge data)
  - `TestInfoView` (rarely needed configuration display)
  - `ResponsivenessGaugeView` and `LatencyGaugeView` (replaced with compact pills)
  - `LatencyComparisonView` and `ResponsivenessHistoryView` (no data available with text parsing)
- Added compact `StatPill` components showing latency, RPM, and interface after test completes
- Moved start button from toolbar to center of view as large circular button (80px)
- Button transforms into spinning progress indicator when test is running
- Reduced speed gauge size from 180px to 160px
- Simplified toolbar to only show Clear button

#### Bug Fixes
- Added `wasCancelled` flag to handle test cancellation gracefully
- Cancelled tests no longer trigger error alert

---

### Initial Commit: Real-time Speed Updates

#### Features
- Fixed UI responsiveness during speed tests by replacing blocking `waitUntilExit()` with async `terminationHandler` and `withCheckedContinuation`
- Added real-time download/upload speed display during tests using pseudo-TTY wrapper (`script` command) to capture `networkQuality` progress output
- Added thread-safe `DataAccumulator` class for concurrent output capture
- Forward service `objectWillChange` to ViewModel for proper SwiftUI updates
- Parse text summary output instead of JSON to enable live progress

#### Technical Details
- Service uses `/usr/bin/script -q /dev/null /bin/sh -c "networkQuality ..."` to allocate pseudo-TTY
- Progress output parsed with regex for "Downlink: X.XX Mbps" and "Uplink: X.XX Mbps" patterns
- Final results parsed from text summary (Downlink capacity, Uplink capacity, Responsiveness, Idle Latency)
