import Foundation

@main struct DiagnosticLogChecks {
    static func main() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let writer = DiagnosticLogWriter(directory: root, maximumBytes: 120)
        for _ in 0..<20 { try await writer.append(.exportWriteFailed) }
        let files = try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
        precondition(files.count == 2, "Rotation must retain only two bounded files")
        for file in files {
            let data = try Data(contentsOf: file)
            precondition(data.count <= 120)
            let text = String(decoding: data, as: UTF8.self)
            precondition(text.contains("export write failed"))
            precondition(!text.contains(root.path))
            let permissions = try FileManager.default.attributesOfItem(atPath: file.path)[.posixPermissions] as! NSNumber
            precondition(permissions.intValue == 0o600)
        }
        let blockingFile = root.appendingPathComponent("not-a-directory")
        try Data().write(to: blockingFile)
        let blocked = DiagnosticLogWriter(directory: blockingFile)
        do {
            try await blocked.append(.applicationStarted)
            fatalError("An unwritable log destination must propagate an error")
        } catch { }
        print("PASS: bounded rotation, private permissions, fixed events and failed writes")
    }
}
