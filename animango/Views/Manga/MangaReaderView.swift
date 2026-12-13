import SwiftUI

/// Reads one episode panel by panel. Tap a panel to study its lines.
struct MangaReaderView: View {
    @State private var viewModel: MangaReaderViewModel
    @Environment(\.modelContext) private var modelContext

    init(episode: MangaEpisode) {
        _viewModel = State(initialValue: MangaReaderViewModel(episode: episode))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                VStack(spacing: 2) {
                    Text(viewModel.episode.titleReading)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(viewModel.episode.title)
                        .font(.title2.bold())
                    Text("Tap a panel to study its lines")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)

                ForEach(viewModel.episode.panels) { panel in
                    Button {
                        viewModel.selectedPanel = panel
                    } label: {
                        MangaPanelImage(panel: panel)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(panel.lines.map(\.japanese).joined(separator: " "))
                    .accessibilityHint("Shows this panel's lines with readings and meanings")
                }

                NavigationLink {
                    MangaQuestionsView(viewModel: viewModel)
                } label: {
                    Label("Answer the questions", systemImage: "pencil.and.list.clipboard")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                MangaVocabularySection(words: viewModel.episode.vocabulary)
            }
            .padding()
        }
        .navigationTitle("Episode \(viewModel.episode.number)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Toggle("Furigana", isOn: $viewModel.showFurigana)
                    Toggle("English", isOn: $viewModel.showEnglish)
                } label: {
                    Image(systemName: "textformat.alt")
                }
            }
        }
        .sheet(item: $viewModel.selectedPanel) { panel in
            MangaPanelLinesSheet(panel: panel, viewModel: viewModel)
                .presentationDetents([.medium, .large])
        }
        .task {
            viewModel.loadConfiguration(modelContext: modelContext)
        }
    }
}

struct MangaPanelImage: View {
    let panel: MangaPanel

    var body: some View {
        if let image = MangaLibraryService.image(named: panel.image) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
        } else {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemGray5))
                .aspectRatio(1, contentMode: .fit)
                .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
        }
    }
}

/// Every line in a panel: readings, audio, translation, words and grammar.
struct MangaPanelLinesSheet: View {
    let panel: MangaPanel
    @Bindable var viewModel: MangaReaderViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(panel.lines) { line in
                        MangaLineCard(
                            line: line,
                            showFurigana: viewModel.showFurigana,
                            alwaysShowEnglish: viewModel.showEnglish
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("Lines")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Toggle(isOn: $viewModel.showFurigana) {
                        Text("ふりがな")
                    }
                    .toggleStyle(.button)
                }
            }
        }
    }
}

struct MangaLineCard: View {
    let line: MangaLine
    let showFurigana: Bool
    let alwaysShowEnglish: Bool

    @State private var speech = SpeechService()
    @State private var englishShown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(line.speaker)
                    .font(.caption.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.15))
                    .clipShape(Capsule())
                Spacer()
                Button {
                    speech.speak(line.japanese)
                } label: {
                    Image(systemName: "speaker.wave.2")
                }
                .accessibilityLabel("Play")
                Button {
                    speech.speakSlowly(line.japanese)
                } label: {
                    Image(systemName: "tortoise")
                }
                .accessibilityLabel("Play slowly")
            }

            RubyTextView(segments: line.segments, showFurigana: showFurigana)

            if alwaysShowEnglish || englishShown {
                Text(line.english)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                Button("Show English") {
                    withAnimation { englishShown = true }
                }
                .font(.callout)
            }

            if !line.words.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(line.words, id: \.word) { word in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(word.word)
                                .font(.body.bold())
                            if word.reading != word.word {
                                Text(word.reading)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(word.meaning)
                                .font(.callout)
                        }
                    }
                }
            }

            if let note = line.grammarNote {
                Label {
                    Text(note)
                        .font(.callout)
                } icon: {
                    Image(systemName: "lightbulb")
                        .foregroundStyle(.yellow)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct MangaVocabularySection: View {
    let words: [MangaWord]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Words in this episode")
                .font(.headline)
            ForEach(words, id: \.word) { word in
                HStack(alignment: .firstTextBaseline) {
                    Text(word.word)
                        .font(.body.bold())
                    Text(word.reading)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(word.meaning)
                        .font(.callout)
                        .multilineTextAlignment(.trailing)
                }
                Divider()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }
}
