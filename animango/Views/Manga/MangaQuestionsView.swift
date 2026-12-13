import SwiftUI

/// Written comprehension questions for an episode, checked by the configured LLM.
struct MangaQuestionsView: View {
    @Bindable var viewModel: MangaReaderViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Write your answers in Japanese (hiragana or kanji). Short sentences are fine.")
                    .font(.callout)
                    .foregroundStyle(.secondary)

                ForEach(Array(viewModel.episode.questions.enumerated()), id: \.element.id) { index, question in
                    questionCard(question, number: index + 1)
                }
            }
            .padding()
        }
        .navigationTitle("Questions")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func questionCard(_ question: MangaQuestion, number: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(number). \(question.prompt)")
                .font(.body.bold())
            Text(question.hint)
                .font(.footnote)
                .foregroundStyle(.secondary)

            TextField("答（こた）え", text: binding(for: question), axis: .vertical)
                .lineLimit(2...5)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            HStack {
                if viewModel.canCheckWithAI {
                    Button {
                        Task { await viewModel.check(question) }
                    } label: {
                        if viewModel.isChecking(question) {
                            ProgressView()
                        } else {
                            Text("Check")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled((viewModel.answers[question.id] ?? "").isEmpty || viewModel.isChecking(question))
                }

                Button("Show answer") {
                    viewModel.revealModelAnswer(for: question)
                }
                .buttonStyle(.bordered)
            }

            if let feedback = viewModel.feedback(for: question) {
                VStack(alignment: .leading, spacing: 4) {
                    if let verdict = feedback.verdict {
                        Label(verdict.label, systemImage: icon(for: verdict))
                            .font(.headline)
                            .foregroundStyle(color(for: verdict))
                    }
                    Text(feedback.explanation)
                        .font(.callout)
                }
            }

            if viewModel.isRevealed(question) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Model answer")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(question.modelAnswer)
                        .font(.callout)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func binding(for question: MangaQuestion) -> Binding<String> {
        Binding(
            get: { viewModel.answers[question.id] ?? "" },
            set: { viewModel.answers[question.id] = $0 }
        )
    }

    private func icon(for verdict: MangaReaderViewModel.Verdict) -> String {
        switch verdict {
        case .right: "checkmark.circle.fill"
        case .almost: "circle.lefthalf.filled"
        case .wrong: "xmark.circle.fill"
        }
    }

    private func color(for verdict: MangaReaderViewModel.Verdict) -> Color {
        switch verdict {
        case .right: .green
        case .almost: .orange
        case .wrong: .red
        }
    }
}
