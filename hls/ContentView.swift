import SwiftUI
import UIKit

private struct Playlist: Identifiable {
    let url: URL
    var id: URL { url }
    var name: String { url.lastPathComponent }
}

struct ContentView: View {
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
                        Text("Files からこのアプリの Documents に\n.m3u8 / .m3u を入れてください")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                }
            }
            .navigationTitle("hls")
            .onAppear(perform: reload)
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                reload()
            }
            .fullScreenCover(item: $selected) { item in
                ZStack(alignment: .topLeading) {
                    PlayerView(url: item.url)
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
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let files = (try? FileManager.default.contentsOfDirectory(
            at: documents,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )) ?? []
        items = files
            .filter { ["m3u8", "m3u"].contains($0.pathExtension.lowercased()) }
            .sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
            .map { Playlist(url: $0) }
    }
}
