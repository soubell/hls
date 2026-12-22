import SwiftUI

@main
struct hlsApp: App {
    @StateObject private var server = LocalHLServer()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(server)
                .onAppear { server.start() }
        }
    }
}
