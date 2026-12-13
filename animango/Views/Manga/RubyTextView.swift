import SwiftUI

/// Japanese text with furigana above each kanji piece, wrapping across lines.
struct RubyTextView: View {
    let segments: [RubySegment]
    var showFurigana: Bool = true
    var font: Font = .title3

    var body: some View {
        WrappingLayout(spacing: 0, lineSpacing: 6) {
            ForEach(Array(pieces.enumerated()), id: \.offset) { _, piece in
                VStack(spacing: 0) {
                    Text(showFurigana ? (piece.reading ?? " ") : " ")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .fixedSize()
                    Text(piece.text)
                        .font(font)
                        .fixedSize()
                }
            }
        }
    }

    /// Plain segments are split into single characters so long runs can wrap anywhere;
    /// kanji segments with a reading stay together under their furigana.
    private var pieces: [RubySegment] {
        segments.flatMap { segment -> [RubySegment] in
            if segment.reading != nil { return [segment] }
            return segment.text.map { RubySegment(text: String($0), reading: nil) }
        }
    }
}

/// A simple left-to-right layout that wraps children onto new lines.
nonisolated struct WrappingLayout: Layout {
    var spacing: CGFloat = 0
    var lineSpacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0, widest: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                y += lineHeight + lineSpacing
                x = 0
                lineHeight = 0
            }
            x += size.width + spacing
            widest = max(widest, x)
            lineHeight = max(lineHeight, size.height)
        }
        return CGSize(width: min(widest, maxWidth), height: y + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, lineHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                y += lineHeight + lineSpacing
                x = bounds.minX
                lineHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

#Preview {
    RubyTextView(segments: [
        RubySegment(text: "今日", reading: "きょう"),
        RubySegment(text: "は", reading: nil),
        RubySegment(text: "最高", reading: "さいこう"),
        RubySegment(text: "の", reading: nil),
        RubySegment(text: "波", reading: "なみ"),
        RubySegment(text: "だ！", reading: nil)
    ])
    .padding()
}
