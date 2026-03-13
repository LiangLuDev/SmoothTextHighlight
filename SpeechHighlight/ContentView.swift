//
//  ContentView.swift
//  SpeechHighlight
//
//  Created by leo on 2026/3/12.
//

import SwiftUI
import UIKit

struct ContentView: View {

    private static let demoBodyText =
        """
        Remka is an intelligent flashcard learning platform that combines artificial intelligence with cognitive science to provide personalized learning experiences through spaced repetition learning.

        The platform uses advanced machine learning to adapt review intervals to your memory, helping you remember more with less time. It continuously recalibrates difficulty, detects forgetting curves, and schedules short, focused reviews at the moment they matter most.

        With rich content types, you can study definitions, translations, examples, and even audio prompts. Remka can generate cards from articles, lectures, and notes, then refine them over time based on your performance signals.

        Under the hood, the system balances stability and flexibility: it avoids over-reviewing what you already know, but it also prevents long gaps that cause you to lose momentum. Review plans update dynamically as you learn, so each session stays efficient.

        For teams, shared decks and analytics help instructors understand what learners struggle with. Aggregated insights highlight confusing concepts, enabling better explanations and more targeted practice.

        Finally, Remka is designed to feel calm and readable. Typography, spacing, and marker-like highlights guide your attention without breaking flow. The goal is simple: keep you in the reading rhythm while the system handles timing.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 1: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 2: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 3: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 4: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 5: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 6: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 7: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 8: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 9: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 10: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 11: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 12: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 13: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 14: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 15: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 16: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 17: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 18: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 19: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 20: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 21: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 22: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 23: small changes in line length should not produce harsh seams at the joins.

        In this performance test paragraph, the highlight should follow a single word at a time while the paragraph background remains stable across line wraps. The layout must be derived from real glyph metrics and should stay smooth when the view width changes. Section 24: small changes in line length should not produce harsh seams at the joins.
        """

    @StateObject private var model: ReadingHighlighter
    @State private var fontSize: CGFloat = 20

    init() {
        _model = StateObject(wrappedValue: ReadingHighlighter(text: Self.demoBodyText, attributedText: NSAttributedString(string: Self.demoBodyText)))
    }

    private var highlightParams: (cornerRadius: CGFloat, horizontalPadding: CGFloat, verticalPadding: CGFloat, lineSpacing: CGFloat) {
        let cornerRadius = fontSize * 0.21
        let horizontalPadding = fontSize * 0.21
        let verticalPadding = fontSize * 0.07
        let lineSpacing = fontSize * 0.21
        return (cornerRadius, horizontalPadding, verticalPadding, lineSpacing)
    }

    private var currentAttributedText: NSAttributedString {
        let bodyFont = UIFont(name: "Georgia", size: fontSize) ?? .systemFont(ofSize: fontSize)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = highlightParams.lineSpacing
        return NSAttributedString(
            string: Self.demoBodyText,
            attributes: [
                .font: bodyFont,
                .foregroundColor: UIColor(white: 0.12, alpha: 1.0),
                .paragraphStyle: paragraphStyle,
            ]
        )
    }

    var body: some View {
        ZStack {
            Color(red: 0.94, green: 0.87, blue: 0.78)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Remka AI Flashcard\nPlatform")
                        .font(.system(size: 32, weight: .regular, design: .serif))
                        .foregroundStyle(Color(white: 0.15))
                        .lineSpacing(6)

                    controls

                    SmoothHighlightedTextView(
                        attributedText: currentAttributedText,
                        paragraphRange: model.currentParagraphRange,
                        wordRange: model.currentWordRange,
                        textInsets: .init(top: 10, leading: 14, bottom: 10, trailing: 14),
                        cornerRadius: highlightParams.cornerRadius,
                        horizontalPadding: highlightParams.horizontalPadding,
                        verticalPadding: highlightParams.verticalPadding
                    )
                }
                .padding(.horizontal, 18)
                .padding(.top, 22)
                .padding(.bottom, 30)
            }
        }
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Button(model.isRunning ? "Pause" : "Play") {
                    if model.isRunning {
                        model.stop()
                    } else {
                        model.start()
                    }
                }
                .buttonStyle(.borderedProminent)

                Button("Step") {
                    model.stepOnce()
                }
                .buttonStyle(.bordered)

                Button("Reset") {
                    model.reset()
                }
                .buttonStyle(.bordered)
            }

            HStack {
                Text("WPM: \(Int(model.wordsPerMinute))")
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(Color(white: 0.2))

                Slider(
                    value: Binding(
                        get: { model.wordsPerMinute },
                        set: { model.updateWordsPerMinute($0) }
                    ),
                    in: 80...420,
                    step: 10
                )
            }

            HStack {
                Text("Font: \(Int(fontSize))")
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(Color(white: 0.2))

                Slider(
                    value: $fontSize,
                    in: 16...48,
                    step: 2
                )
            }
        }
        .padding(.bottom, 6)
    }
}

#Preview {
    ContentView()
}
