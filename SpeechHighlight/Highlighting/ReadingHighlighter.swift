//
//  ReadingHighlighter.swift
//  SpeechHighlight
//
//  Parses text into paragraphs + word ranges and simulates read-along highlighting.
//

import Combine
import Foundation
import NaturalLanguage

@MainActor
final class ReadingHighlighter: ObservableObject {

    @Published private(set) var attributedText: NSAttributedString

    @Published private(set) var paragraphIndex: Int = 0
    @Published private(set) var wordIndex: Int = 0

    @Published var isRunning: Bool = false
    @Published var wordsPerMinute: Double = 220

    private let paragraphs: [NSRange]
    private let wordsByParagraph: [[NSRange]]

    private var timer: Timer?

    init(text: String, attributedText: NSAttributedString) {
        self.attributedText = attributedText

        let (p, w) = ReadingHighlighter.computeRanges(for: text)
        self.paragraphs = p
        self.wordsByParagraph = w

        self.paragraphIndex = 0
        self.wordIndex = 0
    }

    var currentParagraphRange: NSRange? {
        guard paragraphIndex >= 0, paragraphIndex < paragraphs.count else { return nil }
        return paragraphs[paragraphIndex]
    }

    var currentWordRange: NSRange? {
        guard paragraphIndex >= 0, paragraphIndex < wordsByParagraph.count else { return nil }
        let words = wordsByParagraph[paragraphIndex]
        guard wordIndex >= 0, wordIndex < words.count else { return nil }
        return words[wordIndex]
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        scheduleTimer()
    }

    func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }

    func reset() {
        stop()
        paragraphIndex = 0
        wordIndex = 0
    }

    func stepOnce() {
        advance()
    }

    func updateWordsPerMinute(_ wpm: Double) {
        wordsPerMinute = max(60, min(600, wpm))
        if isRunning {
            scheduleTimer()
        }
    }

    private func scheduleTimer() {
        timer?.invalidate()

        let interval = 60.0 / max(1.0, wordsPerMinute)
        let newTimer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.advance()
            }
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    private func advance() {
        guard !paragraphs.isEmpty else {
            stop()
            return
        }

        let words = wordsByParagraph[safe: paragraphIndex] ?? []
        if wordIndex + 1 < words.count {
            wordIndex += 1
            return
        }

        // Next paragraph.
        if paragraphIndex + 1 < paragraphs.count {
            paragraphIndex += 1
            wordIndex = 0
            return
        }

        // Done.
        stop()
    }

    private static func computeRanges(for text: String) -> (paragraphs: [NSRange], wordsByParagraph: [[NSRange]]) {
        let ns = text as NSString
        var paragraphRanges: [NSRange] = []
        var words: [[NSRange]] = []

        var index = 0
        while index < ns.length {
            let pr = ns.paragraphRange(for: NSRange(location: index, length: 0))
            let trimmed = trimTrailingNewlines(in: ns, range: pr)

            let paraString = ns.substring(with: trimmed)
            if paraString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                index = NSMaxRange(pr)
                continue
            }

            paragraphRanges.append(trimmed)
            words.append(wordRanges(in: ns, paragraphRange: trimmed))

            index = NSMaxRange(pr)
        }

        return (paragraphRanges, words)
    }

    private static func trimTrailingNewlines(in ns: NSString, range: NSRange) -> NSRange {
        var r = range
        while r.length > 0 {
            let last = r.location + r.length - 1
            let ch = ns.character(at: last)
            if ch == 10 || ch == 13 { // \n or \r
                r.length -= 1
            } else {
                break
            }
        }
        return r
    }

    private static func wordRanges(in ns: NSString, paragraphRange: NSRange) -> [NSRange] {
        let substring = ns.substring(with: paragraphRange)
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.string = substring

        var result: [NSRange] = []
        tokenizer.enumerateTokens(in: substring.startIndex..<substring.endIndex) { tokenRange, _ in
            let token = String(substring[tokenRange])
            if token.rangeOfCharacter(from: .alphanumerics) != nil {
                let local = NSRange(tokenRange, in: substring)
                result.append(NSRange(location: paragraphRange.location + local.location, length: local.length))
            }
            return true
        }

        return result
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard index >= 0, index < count else { return nil }
        return self[index]
    }
}
