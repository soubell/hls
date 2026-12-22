import Foundation
import GCDWebServer

/// Serves the app's Documents directory over loopback HTTP so AVPlayer can
/// resolve relative HLS segments (same approach as GCDWebServer / WLM3U).
final class LocalHLServer: ObservableObject {
    private let server = GCDWebServer()
    let documentsDirectory: URL
    private(set) var port: UInt16 = 0

    init() {
        documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .standardizedFileURL
    }

    func start() {
        guard !server.isRunning else { return }
        server.addGETHandler(
            forBasePath: "/",
            directoryPath: documentsDirectory.path,
            indexFilename: nil,
            cacheAge: 0,
            allowRangeRequests: true
        )
        guard server.start(withPort: 0, bonjourName: nil) else {
            NSLog("LocalHLServer: failed to start")
            return
        }
        port = UInt16(server.port)
        NSLog("LocalHLServer: listening on 127.0.0.1:%u", port)
    }

    func streamURL(for fileURL: URL) -> URL? {
        guard port != 0 else { return nil }
        let path = fileURL.standardizedFileURL.path
        guard path.hasPrefix(documentsDirectory.path + "/") else { return nil }
        let relative = String(path.dropFirst(documentsDirectory.path.count + 1))
        guard let encoded = relative.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
            return nil
        }
        return URL(string: "http://127.0.0.1:\(port)/\(encoded)")
    }
}
