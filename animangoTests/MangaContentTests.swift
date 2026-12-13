import Foundation
import Testing
@testable import animango

@MainActor
struct MangaContentTests {

    @Test func bundledSeriesLoads() throws {
        let series = try MangaLibraryService.loadSeries()
        #expect(!series.isEmpty)
        #expect(series.allSatisfy { !$0.episodes.isEmpty })
    }

    @Test func everyPanelImageIsBundled() throws {
        let panels = try MangaLibraryService.loadSeries()
            .flatMap(\.episodes)
            .flatMap(\.panels)
        #expect(!panels.isEmpty)
        for panel in panels {
            #expect(MangaLibraryService.image(named: panel.image) != nil, "Missing image \(panel.image)")
        }
    }

    @Test func segmentsSpellOutEachLine() throws {
        let lines = try MangaLibraryService.loadSeries()
            .flatMap(\.episodes)
            .flatMap(\.panels)
            .flatMap(\.lines)
        for line in lines {
            #expect(line.segments.map(\.text).joined() == line.japanese, "Segments don't match line \(line.id)")
        }
    }

    @Test func everyEpisodeHasWrittenQuestions() throws {
        let episodes = try MangaLibraryService.loadSeries().flatMap(\.episodes)
        for episode in episodes {
            #expect(!episode.questions.isEmpty)
            #expect(episode.questions.allSatisfy { !$0.modelAnswer.isEmpty })
        }
    }

    @Test func vocabularyHasNoDuplicates() throws {
        let episode = try #require(try MangaLibraryService.loadSeries().first?.episodes.first)
        let words = episode.vocabulary.map(\.word)
        #expect(words.count == Set(words).count)
    }

    @Test func parsesVerdictFromFirstLine() {
        let feedback = MangaReaderViewModel.parse("ALMOST\nUse が, not を: 波（なみ）が大（おお）きい.")
        #expect(feedback.verdict == .almost)
        #expect(feedback.explanation.hasPrefix("Use が"))
    }

    @Test func replyWithoutVerdictKeepsWholeText() {
        let feedback = MangaReaderViewModel.parse("Looks good!")
        #expect(feedback.verdict == nil)
        #expect(feedback.explanation == "Looks good!")
    }
}
