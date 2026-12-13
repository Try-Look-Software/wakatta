import SwiftUI

/// Lists the original manga bundled with the app.
struct MangaLibraryView: View {
    @State private var series: [MangaSeries] = []
    @State private var loadError: String?

    var body: some View {
        List {
            if let loadError {
                Text(loadError)
                    .foregroundStyle(.secondary)
            }
            ForEach(series) { item in
                Section {
                    ForEach(item.episodes) { episode in
                        NavigationLink {
                            MangaReaderView(episode: episode)
                        } label: {
                            MangaEpisodeRow(episode: episode)
                        }
                    }
                } header: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title)
                            .font(.title2.bold())
                            .foregroundStyle(.primary)
                        Text(item.englishTitle)
                            .font(.subheadline)
                        Text(item.synopsis)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .textCase(nil)
                    }
                    .textCase(nil)
                    .padding(.bottom, 4)
                }
            }
        }
        .navigationTitle("Manga")
        .task {
            guard series.isEmpty else { return }
            do {
                series = try MangaLibraryService.loadSeries()
            } catch {
                loadError = "Couldn't load the manga."
            }
        }
    }
}

private struct MangaEpisodeRow: View {
    let episode: MangaEpisode

    var body: some View {
        HStack(spacing: 12) {
            if let first = episode.panels.first, let image = MangaLibraryService.image(named: first.image) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Episode \(episode.number)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(episode.title)
                    .font(.headline)
                Text(episode.englishTitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    NavigationStack {
        MangaLibraryView()
    }
}
