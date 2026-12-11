import Foundation
import os

/// Only predefined events reach disk. Never pass network identifiers, paths or error descriptions.
enum DiagnosticLog {
    enum Event: String, Sendable {
        case applicationStarted = "application started"
        case exportPreparationFailed = "export preparation failed"
        case exportWriteFailed = "export write failed"
    }

    private static let writer = DiagnosticLogWriter(directory: FileManager.default
        .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("NetworkQuality", isDirectory: true))

    static func record(_ event: Event) {
        Task {
            do { try await writer.append(event) }
            catch {
                Logger(subsystem: "com.LucesUmbrarum.NetworkQuality", category: "Diagnostics")
                    .error("Could not write diagnostic event")
            }
        }
    }
}

/// Actor serialization prevents concurrent writes/rotation; injectable directory keeps tests isolated.
actor DiagnosticLogWriter {
    let directory: URL
    let maximumBytes: Int

    init(directory: URL, maximumBytes: Int = 256 * 1024) {
        self.directory = directory
        self.maximumBytes = maximumBytes
    }

    func append(_ event: DiagnosticLog.Event) throws {
        let manager = FileManager.default
        try manager.createDirectory(at: directory, withIntermediateDirectories: true,
                                    attributes: [.posixPermissions: 0o700])
        let current = directory.appendingPathComponent("diagnostic.log")
        let previous = directory.appendingPathComponent("diagnostic.previous.log")
        let line = Data("\(ISO8601DateFormatter().string(from: Date())) \(event.rawValue)\n".utf8)
        if manager.fileExists(atPath: current.path) {
            let size = (try manager.attributesOfItem(atPath: current.path)[.size] as? NSNumber)?.intValue ?? 0
            if size + line.count > maximumBytes {
                if manager.fileExists(atPath: previous.path) { try manager.removeItem(at: previous) }
                try manager.moveItem(at: current, to: previous)
            }
        }
        if !manager.fileExists(atPath: current.path) {
            try Data().write(to: current, options: .atomic)
            try manager.setAttributes([.posixPermissions: 0o600], ofItemAtPath: current.path)
        }
        let handle = try FileHandle(forWritingTo: current)
        defer { try? handle.close() }
        try handle.seekToEnd()
        try handle.write(contentsOf: line)
    }
}
