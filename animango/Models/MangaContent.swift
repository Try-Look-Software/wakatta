import Foundation

/// An original manga series bundled with the app (art, Japanese text and study notes).
/// Loaded from `Resources/Manga/manga_series.json` by `MangaLibraryService`.
nonisolated struct MangaSeries: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let titleReading: String
    let englishTitle: String
    let synopsis: String
    let episodes: [MangaEpisode]
}

nonisolated struct MangaEpisode: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let number: Int
    let title: String
    let titleReading: String
    let englishTitle: String
    let panels: [MangaPanel]
    let questions: [MangaQuestion]

    /// Every word taught in this episode, in panel order, without duplicates.
    var vocabulary: [MangaWord] {
        var seen = Set<String>()
        return panels.flatMap { $0.lines.flatMap(\.words) }.filter { seen.insert($0.word).inserted }
    }
}

nonisolated struct MangaPanel: Codable, Identifiable, Hashable, Sendable {
    let id: String
    /// Image resource name in the app bundle (a `.jpg`, without the extension).
    let image: String
    let lines: [MangaLine]
}

nonisolated struct MangaLine: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let speaker: String
    /// The line as plain Japanese, used for text-to-speech.
    let japanese: String
    /// The line split into pieces; kanji pieces carry their hiragana reading.
    let segments: [RubySegment]
    let english: String
    let words: [MangaWord]
    let grammarNote: String?
}

nonisolated struct RubySegment: Codable, Hashable, Sendable {
    let text: String
    let reading: String?
}

nonisolated struct MangaWord: Codable, Hashable, Sendable {
    let word: String
    let reading: String
    let meaning: String
}

nonisolated struct MangaQuestion: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let prompt: String
    let hint: String
    let modelAnswer: String
}
