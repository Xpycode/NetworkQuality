import Foundation
import Combine

// Stub only the network executor: tests enter the real ViewModel/export methods.
// This harness does not exercise save-panel cancellation, rendering, or alert presentation.
enum NetworkQualityError: Error { case cancelled }
@MainActor final class NetworkQualityService: ObservableObject {
    @Published var isRunning = false
    var progress = ""
    var currentDownloadSpeed = 0.0
    var currentUploadSpeed = 0.0
    var verboseOutput: [String] = []
    var starts = 0
    var cancellations = 0
    func getAvailableInterfaces() async -> [String] { [] }
    func runTest(config: TestConfiguration) async throws -> NetworkQualityResult {
        starts += 1
        isRunning = true
        defer { isRunning = false }
        await Task.yield()
        throw NetworkQualityError.cancelled
    }
    func cancelTest() { cancellations += 1 }
}

// Avoid writing production diagnostics. The real presenter is compiled but never shown.
enum DiagnosticLog {
    enum Event { case exportPreparationFailed, exportWriteFailed }
    static func record(_ event: Event) {}
}

@main struct ExportRegressionHarness {
    @MainActor static func main() async throws {
        let suite = "NetworkQuality.ExportTests.\(UUID().uuidString)"
        let preferences = UserDefaults(suiteName: suite)!
        defer { preferences.removePersistentDomain(forName: suite) }
        let model = NetworkQualityViewModel(preferences: preferences)
        let secret = "IDENTIFYING-NETWORK-SENTINEL"
        let metadata = NetworkMetadata(
            connectionType: .wifi, interfaceName: "en0", localIPAddress: secret,
            localIPv6Address: secret, subnetMask: nil, gatewayIPAddress: secret,
            mtu: nil, dnsServers: [secret], vpnActive: nil, vpnName: nil,
            proxyActive: nil, proxyDescription: secret, wifiSSID: secret, wifiBSSID: secret,
            wifiRSSI: -55, wifiNoise: -90, wifiChannel: 36, wifiBand: .band5GHz,
            wifiTxRate: 866, wifiSecurity: .wpa2Personal
        )
        let result = NetworkQualityResult(downloadMbps: 100, uploadMbps: 20,
            responsivenessRPM: 500, idleLatencyMs: 10, interfaceName: "en0", networkMetadata: metadata)
        let noMetadata = NetworkQualityResult(downloadMbps: 1, uploadMbps: 2,
            responsivenessRPM: nil, idleLatencyMs: nil, interfaceName: nil)
        model.results = [result, noMetadata]
        for csv in [model.exportResultsCSV(), model.exportSingleResultCSV(result), model.exportSingleResultCSV(noMetadata)] {
            precondition(!csv.contains(secret), "CSV exposed identifying metadata")
            for row in csv.split(separator: "\n") {
                precondition(row.split(separator: ",", omittingEmptySubsequences: false).count == 12, "CSV columns do not match header")
            }
        }
        for data in [try model.exportResultsJSONData(), try model.exportSingleResultJSONData(result)] {
            precondition(!String(decoding: data, as: UTF8.self).contains(secret), "JSON exposed identifying metadata")
            _ = try JSONSerialization.jsonObject(with: data)
        }
        let invalid = NetworkQualityResult(downloadMbps: 1, uploadMbps: 2,
            responsivenessRPM: .nan, idleLatencyMs: 10, interfaceName: nil)
        model.results = [invalid]
        do {
            _ = try model.exportResultsJSONData()
            preconditionFailure("Bulk JSON hid an encoding failure")
        } catch {}
        do {
            _ = try model.exportSingleResultJSONData(invalid)
            preconditionFailure("Single JSON hid an encoding failure")
        } catch {}

        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        let destination = directory.appendingPathComponent("export.json")
        let bytes = Data("export content".utf8)
        try ExportFileWriter.write(bytes, to: destination)
        let savedBytes = try Data(contentsOf: destination)
        precondition(savedBytes == bytes)
        do {
            try ExportFileWriter.write(bytes, to: directory.appendingPathComponent("missing/export.json"))
            preconditionFailure("Missing destination directory did not fail")
        } catch {}
        do {
            try ExportFileWriter.write(bytes, to: directory)
            preconditionFailure("Directory destination did not fail")
        } catch {}
        let preservedBytes = try Data(contentsOf: destination)
        precondition(preservedBytes == bytes, "Failed save affected an existing export")

        model.cancelTest()
        precondition(model.service.cancellations == 0, "Idle cancellation reached the executor")
        model.service.isRunning = true
        await model.runTest()
        precondition(model.service.starts == 0, "Duplicate start reached the executor")
        model.cancelTest()
        precondition(model.service.cancellations == 1)
        model.service.isRunning = false
        await model.runTest()
        precondition(model.service.starts == 1 && !model.showError, "Cancellation became a visible error")
        print("PASS: CSV privacy/columns, JSON privacy/failure propagation, atomic writes/failures, run/cancel guards")
    }
}

// Link-only dependencies of NetworkInfoService; live metadata capture is never called.
enum VPNInterfaceDetector {
    static func currentVPN() -> (active: Bool, name: String?) { fatalError("Live VPN capture is excluded") }
}
enum SystemProxyDetector {
    static func currentProxy() -> (active: Bool, description: String?) { fatalError("Live proxy capture is excluded") }
}
