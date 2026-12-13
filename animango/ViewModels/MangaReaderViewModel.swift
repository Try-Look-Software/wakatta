import Foundation
import SwiftData

@Observable @MainActor
final class MangaReaderViewModel {
    enum Verdict: String {
        case right, almost, wrong

        var label: String {
            switch self {
            case .right: "Right"
            case .almost: "Almost"
            case .wrong: "Not quite"
            }
        }
    }

    struct Feedback {
        let verdict: Verdict?
        let explanation: String
    }

    let episode: MangaEpisode

    var showFurigana = true
    var showEnglish = false
    var selectedPanel: MangaPanel?

    var answers: [String: String] = [:]
    private(set) var feedbackByQuestion: [String: Feedback] = [:]
    private(set) var checking: Set<String> = []
    private(set) var revealed: Set<String> = []

    private let llmManager = LLMServiceManager()

    init(episode: MangaEpisode) {
        self.episode = episode
    }

    func loadConfiguration(modelContext: ModelContext) {
        llmManager.loadConfiguration(modelContext: modelContext)
    }

    var canCheckWithAI: Bool { llmManager.isAvailable }

    func revealModelAnswer(for question: MangaQuestion) {
        revealed.insert(question.id)
    }

    func isRevealed(_ question: MangaQuestion) -> Bool {
        revealed.contains(question.id)
    }

    func isChecking(_ question: MangaQuestion) -> Bool {
        checking.contains(question.id)
    }

    /// Asks the configured LLM to grade a written answer against the episode's story.
    func check(_ question: MangaQuestion) async {
        let answer = (answers[question.id] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !answer.isEmpty else { return }

        checking.insert(question.id)
        defer { checking.remove(question.id) }

        let story = episode.panels
            .flatMap(\.lines)
            .map { "\($0.speaker): \($0.japanese) (\($0.english))" }
            .joined(separator: "\n")

        let messages = [
            LLMMessage(role: .system, content: """
            You are a friendly Japanese tutor grading a learner's written answer to a reading question about a short manga.
            The first line of your reply must be exactly one word: RIGHT, ALMOST or WRONG.
            Then give a short explanation in plain English (at most 3 sentences). If the answer is not right, show a correct answer in Japanese.
            Never write Japanese in romaji. When you write kanji, put the hiragana reading in parentheses after it, like 波（なみ）.
            Judge meaning first, then grammar. Accept any answer that fits the story.
            """),
            LLMMessage(role: .user, content: """
            Story:
            \(story)

            Question: \(question.prompt) (\(question.hint))
            Model answer: \(question.modelAnswer)
            Learner's answer: \(answer)
            """)
        ]

        do {
            let reply = try await llmManager.chat(messages: messages)
            feedbackByQuestion[question.id] = Self.parse(reply)
        } catch {
            feedbackByQuestion[question.id] = Feedback(
                verdict: nil,
                explanation: "Couldn't check right now (\(error.localizedDescription)). Compare with the model answer instead."
            )
            revealed.insert(question.id)
        }
    }

    func feedback(for question: MangaQuestion) -> Feedback? {
        feedbackByQuestion[question.id]
    }

    static func parse(_ reply: String) -> Feedback {
        let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
        let firstLine = trimmed.split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: true).first.map(String.init) ?? ""
        let word = firstLine
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
            .lowercased()
        guard let verdict = Verdict(rawValue: word) else {
            return Feedback(verdict: nil, explanation: trimmed)
        }
        let rest = trimmed.dropFirst(firstLine.count).trimmingCharacters(in: .whitespacesAndNewlines)
        return Feedback(verdict: verdict, explanation: rest)
    }
}
