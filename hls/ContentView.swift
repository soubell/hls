import SwiftUI
import UIKit

private struct Playlist: Identifiable {
    let fileURL: URL
    let streamURL: URL
    var id: URL { fileURL }
    var name: String { fileURL.lastPathComponent }
}

struct ContentView: View {
    @EnvironmentObject private var server: LocalHLServer
    @State private var items: [Playlist] = []
    @State private var selected: Playlist?

    var body: some View {
        NavigationStack {
            List(items) { item in
                Button {
                    selected = item
                } label: {
                    Label(item.name, systemImage: "film")
                        .lineLimit(1)
                }
            }
            .overlay {
                if items.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "folder")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                        Text("m3u8 がありません")
                            .font(.headline)
                        Text("Files からこのアプリの Documents に\n.m3u8 とセグメントを入れてください")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                }
            }
            .navigationTitle("hls")
            .onAppear {
                server.start()
                reload()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                reload()
            }
            .fullScreenCover(item: $selected) { item in
                ZStack(alignment: .topLeading) {
                    PlayerView(url: item.streamURL)
                    Button("閉じる") {
                        selected = nil
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                }
                .ignoresSafeArea()
            }
        }
    }

    private func reload() {
        let files = (try? FileManager.default.contentsOfDirectory(
            at: server.documentsDirectory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )) ?? []
        items = files
            .filter { ["m3u8", "m3u"].contains($0.pathExtension.lowercased()) }
            .sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
            .compactMap { file in
                guard let stream = server.streamURL(for: file) else { return nil }
                return Playlist(fileURL: file, streamURL: stream)
            }
    }
}
