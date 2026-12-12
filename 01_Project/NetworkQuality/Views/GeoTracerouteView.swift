import SwiftUI
import MapKit

// MARK: - Geographic Traceroute View

/// Owned by the main window so leaving Route Map does not discard the current trace.
/// This is session state only: hosts and routes are not newly persisted to disk.
@MainActor
final class RouteMapSession: ObservableObject {
    let tracerouteService = TracerouteService()
    let geoService = GeoIPService()
    @Published var targetHost = ""
    @Published var selectedHop: GeoTracerouteHop?
    @Published var mapPosition: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.0, longitude: -95.0),
        span: MKCoordinateSpan(latitudeDelta: 60, longitudeDelta: 60)
    ))
}

struct GeoTracerouteView: View {
    @ObservedObject var session: RouteMapSession
    @ObservedObject private var tracerouteService: TracerouteService
    @ObservedObject private var geoService: GeoIPService

    /// Size of the map panel, used to frame the route for the narrower side.
    @State private var mapSize: CGSize = .zero

    init(session: RouteMapSession) {
        self.session = session
        self.tracerouteService = session.tracerouteService
        self.geoService = session.geoService
    }

    var body: some View {
        HSplitView {
            // Left panel: Controls and hop list
            leftPanel
                .frame(minWidth: 280, maxWidth: 350)

            // Right panel: Map
            mapPanel
        }
        .splitViewBelowToolbar()
    }

    // MARK: - Left Panel

    private var leftPanel: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "map.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                    Text("Route Visualization")
                        .font(.headline)
                }

                // Host input
                HStack {
                    TextField("Host or IP", text: $session.targetHost)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { startTrace() }

                    Button(action: startTrace) {
                        Image(systemName: tracerouteService.isRunning ? "stop.fill" : "play.fill")
                    }
                    .disabled(session.targetHost.isEmpty)
                }

                // Popular hosts: chips size to their label and wrap as whole chips,
                // so a long name ("cloudflare") never breaks onto two lines.
                ChipFlowLayout(spacing: 6) {
                    ForEach(popularHosts, id: \.0) { host, icon in
                        Button {
                            session.targetHost = host
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: icon)
                                    .font(.caption2)
                                Text(host.replacingOccurrences(of: ".com", with: ""))
                                    .font(.caption2)
                                    .lineLimit(1)
                                    .fixedSize()
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Color.secondary.opacity(0.1))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }

                if tracerouteService.isRunning || geoService.isLoading {
                    HStack(spacing: 8) {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text(geoService.isLoading ? "Looking up locations..." : "Tracing route...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()

            Divider()

            // Hop list
            if geoService.geoHops.isEmpty && !tracerouteService.isRunning {
                emptyState
            } else {
                hopList
            }
        }
        .background(Color(NSColor.controlBackgroundColor))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "globe.americas")
                .font(.system(size: 48))
                .foregroundStyle(.secondary.opacity(0.5))
            Text("Enter a host to trace")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("See the geographic path your packets travel")
                .font(.caption)
                .foregroundStyle(.tertiary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var hopList: some View {
        ScrollView {
            LazyVStack(spacing: 1) {
                ForEach(geoService.geoHops) { hop in
                    HopRow(hop: hop, isSelected: session.selectedHop?.id == hop.id)
                        .onTapGesture {
                            selectHop(hop)
                        }
                }
            }
            .padding(.vertical, 8)
        }
    }

    // MARK: - Map Panel

    private var mapPanel: some View {
        Map(position: $session.mapPosition) {
            // Route polyline connecting hops
            if hopsWithCoordinates.count >= 2 {
                MapPolyline(coordinates: hopsWithCoordinates.compactMap { $0.coordinate }, contourStyle: .geodesic)
                    .stroke(.blue.opacity(0.6), lineWidth: 3)
            }

            // Hop markers
            ForEach(hopsWithCoordinates) { hop in
                Annotation(hop.displayName, coordinate: hop.coordinate!) {
                    HopMarker(hop: hop, isSelected: session.selectedHop?.id == hop.id)
                        .onTapGesture {
                            selectHop(hop)
                        }
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.hybrid(elevation: .realistic))
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { mapSize = proxy.size }
                    .onChange(of: proxy.size) { _, newSize in mapSize = newSize }
            }
        }
        .overlay(alignment: .topTrailing) {
            mapLegend
                .padding()
        }
    }

    private var mapLegend: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Route Path")
                .font(.caption.bold())

            HStack(spacing: 4) {
                Circle()
                    .fill(.green)
                    .frame(width: 8, height: 8)
                Text("Start")
                    .font(.caption2)
            }

            HStack(spacing: 4) {
                Circle()
                    .fill(.blue)
                    .frame(width: 8, height: 8)
                Text("Hop")
                    .font(.caption2)
            }

            HStack(spacing: 4) {
                Circle()
                    .fill(.red)
                    .frame(width: 8, height: 8)
                Text("Destination")
                    .font(.caption2)
            }

            if let count = hopsWithCoordinates.count as Int?, count > 0 {
                Divider()
                Text("\(count) located hops")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Helpers

    private let popularHosts = [
        ("8.8.8.8", "server.rack"),
        ("1.1.1.1", "cloud.fill"),
        ("google.com", "g.circle.fill"),
        ("apple.com", "apple.logo"),
        ("github.com", "chevron.left.forwardslash.chevron.right"),
        ("cloudflare.com", "cloud.fill"),
    ]

    private var hopsWithCoordinates: [GeoTracerouteHop] {
        geoService.geoHops.filter { $0.coordinate != nil }
    }

    private func startTrace() {
        guard !session.targetHost.isEmpty else { return }

        if tracerouteService.isRunning {
            tracerouteService.stop()
            return
        }

        session.selectedHop = nil
        geoService.geoHops = []
        tracerouteService.trace(host: session.targetHost)

        // Watch for traceroute completion
        Task {
            // Wait for traceroute to finish
            while tracerouteService.isRunning {
                do { try await Task.sleep(nanoseconds: 100_000_000) }
                catch { return }
            }

            // Then look up geolocation
            await geoService.lookupHops(tracerouteService.hops)

            // Fit map to show all hops
            fitMapToRoute()
        }
    }

    private func selectHop(_ hop: GeoTracerouteHop) {
        session.selectedHop = hop

        if let coordinate = hop.coordinate {
            withAnimation {
                session.mapPosition = .region(MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 10, longitudeDelta: 10)
                ))
            }
        }
    }

    private func fitMapToRoute() {
        let coords = hopsWithCoordinates.compactMap { $0.coordinate }
        guard let camera = Self.routeCamera(for: coords, viewSize: mapSize) else { return }
        withAnimation {
            session.mapPosition = .camera(camera)
        }
    }

    /// Camera that shows every located hop on the hybrid globe.
    ///
    /// Aims at the route's midpoint on the sphere (correct across the 180th
    /// meridian and the poles), then backs off until the farthest hop fits
    /// inside the narrower side of the panel. A flat 2D map caps zoom-out so a
    /// route like Berlin–Cupertino could not fit a narrow panel; the globe
    /// (realistic elevation) has no such cap.
    static func routeCamera(for coords: [CLLocationCoordinate2D], viewSize: CGSize) -> MapCamera? {
        guard let first = coords.first else { return nil }
        let earthRadius = 6_371_000.0
        let degrees = Double.pi / 180

        func unitVector(_ c: CLLocationCoordinate2D) -> SIMD3<Double> {
            let lat = c.latitude * degrees, lon = c.longitude * degrees
            return SIMD3(cos(lat) * cos(lon), cos(lat) * sin(lon), sin(lat))
        }

        func angle(_ a: SIMD3<Double>, _ b: SIMD3<Double>) -> Double {
            acos(max(-1, min(1, (a * b).sum())))
        }

        // Aim between the two hops farthest apart, so several hops in one city
        // don't pull the view toward that end of the route.
        let vectors = coords.map(unitVector)
        var ends = (vectors[0], vectors[0])
        var widest = 0.0
        for i in vectors.indices {
            for j in vectors.indices where j > i {
                let a = angle(vectors[i], vectors[j])
                if a > widest { widest = a; ends = (vectors[i], vectors[j]) }
            }
        }
        var mid = ends.0 + ends.1
        let length = (mid * mid).sum().squareRoot()
        mid = length > 1e-6 ? mid / length : unitVector(first)
        let center = CLLocationCoordinate2D(
            latitude: asin(max(-1, min(1, mid.z))) / degrees,
            longitude: atan2(mid.y, mid.x) / degrees
        )

        // Largest angle (radians) between the midpoint and any hop, plus margin.
        let farthest = vectors.map { angle($0, mid) }.max() ?? 0
        let radius = min(farthest * 1.25 + 2 * degrees, 75 * degrees)

        // MapKit's camera sees about 30° vertically; use the narrower side,
        // shrunk a little so markers and the legend overlay stay clear.
        let halfVertical = 15 * degrees
        let aspect: Double = viewSize.height > 0 ? Double(viewSize.width / viewSize.height) : 1
        let halfNarrow = aspect < 1 ? atan(tan(halfVertical) * aspect) : halfVertical
        let usableHalf = halfNarrow * 0.85

        // Distance from the surface at `center` at which a point `radius` away
        // on the sphere sits at the edge of the view.
        let distance = earthRadius * sin(radius) / tan(usableHalf) - earthRadius * (1 - cos(radius))
        return MapCamera(centerCoordinate: center, distance: max(distance, 1_000_000), heading: 0, pitch: 0)
    }
}

// MARK: - Hop Row

struct HopRow: View {
    let hop: GeoTracerouteHop
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Hop number
            ZStack {
                Circle()
                    .fill(hopColor.opacity(0.15))
                    .frame(width: 28, height: 28)
                Text("\(hop.hopNumber)")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(hopColor)
            }

            VStack(alignment: .leading, spacing: 2) {
                if hop.timedOut {
                    Text("* * *")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text("Timed out")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                } else {
                    Text(hop.displayName)
                        .font(.system(size: 13, weight: .medium))
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        if let location = hop.location {
                            Text(location.displayLocation)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        } else if let ip = hop.ip {
                            Text(ip)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        if let rtt = hop.avgRTT {
                            Text(String(format: "%.1f ms", rtt))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }

            Spacer()

            if hop.coordinate != nil {
                Image(systemName: "mappin.circle.fill")
                    .foregroundStyle(.blue)
                    .font(.system(size: 14))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
        .contentShape(Rectangle())
    }

    private var hopColor: Color {
        if hop.hopNumber == 1 {
            return .green
        } else if hop.isLast {
            return .red
        } else {
            return .blue
        }
    }
}

// MARK: - Hop Marker

struct HopMarker: View {
    let hop: GeoTracerouteHop
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                Circle()
                    .fill(markerColor)
                    .frame(width: isSelected ? 24 : 18, height: isSelected ? 24 : 18)
                    .shadow(radius: 2)

                Text("\(hop.hopNumber)")
                    .font(.system(size: isSelected ? 11 : 9, weight: .bold))
                    .foregroundStyle(.white)
            }

            if isSelected {
                Text(hop.displayName)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }

    private var markerColor: Color {
        if hop.hopNumber == 1 {
            return .green
        } else if hop.isLast {
            return .red
        } else {
            return .blue
        }
    }
}

// MARK: - Preview

#Preview {
    GeoTracerouteView(session: RouteMapSession())
        .frame(width: 900, height: 600)
}

// MARK: - Chip Flow Layout

/// Places views left to right at their natural width and starts a new row when the
/// next view would not fit.
private struct ChipFlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(subviews: subviews, maxWidth: proposal.width ?? .infinity)
        let height = rows.last.map { $0.y + $0.height } ?? 0
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrange(subviews: subviews, maxWidth: bounds.width)
        for row in rows {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(
                    at: CGPoint(x: x, y: bounds.minY + row.y + (row.height - size.height) / 2),
                    proposal: ProposedViewSize(size)
                )
                x += size.width + spacing
            }
        }
    }

    private struct Row {
        var indices: [Int] = []
        var y: CGFloat = 0
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(subviews: Subviews, maxWidth: CGFloat) -> [Row] {
        var rows: [Row] = []
        var current = Row()
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let proposedWidth = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            if !current.indices.isEmpty && proposedWidth > maxWidth {
                rows.append(current)
                current = Row(y: current.y + current.height + spacing)
            }
            current.width = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            current.height = max(current.height, size.height)
            current.indices.append(index)
        }
        if !current.indices.isEmpty { rows.append(current) }
        return rows
    }
}
