//
//  SmoothHighlightedTextView.swift
//  SpeechHighlight
//
//  SwiftUI wrapper around UITextView with smooth, rounded paragraph highlights
//

import SwiftUI
import UIKit

final class SmoothHighlightTextView: UITextView {
    let smoothLayoutManager: SmoothHighlightLayoutManager
    private let contentStorage: NSTextStorage

    init(attributedText: NSAttributedString, insets: UIEdgeInsets) {
        let storage = NSTextStorage(attributedString: attributedText)
        let layoutManager = SmoothHighlightLayoutManager()
        let container = NSTextContainer(size: CGSize(width: 0, height: CGFloat.greatestFiniteMagnitude))
        container.lineFragmentPadding = 0
        container.widthTracksTextView = true
        container.heightTracksTextView = false

        layoutManager.addTextContainer(container)
        storage.addLayoutManager(layoutManager)

        self.smoothLayoutManager = layoutManager
        self.contentStorage = storage

        super.init(frame: .zero, textContainer: container)

        isEditable = false
        isSelectable = false
        isScrollEnabled = false
        backgroundColor = .clear
        isOpaque = false

        textContainerInset = insets
        adjustsFontForContentSizeCategory = true

        setContentCompressionResistancePriority(.required, for: .vertical)
        setContentHuggingPriority(.required, for: .vertical)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setContent(_ attributedText: NSAttributedString) {
        if contentStorage != attributedText {
            contentStorage.setAttributedString(attributedText)
            setNeedsLayout()
            setNeedsDisplay()
        }
    }

    func setHighlights(paragraph: NSRange?, word: NSRange?) {
        smoothLayoutManager.setHighlights(paragraph: paragraph, word: word)
        setNeedsDisplay()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Keep container tall so layout manager can compute multi-line enclosing rects.
        textContainer.size = CGSize(
            width: max(1, bounds.width - textContainerInset.left - textContainerInset.right),
            height: CGFloat.greatestFiniteMagnitude
        )
    }
}

struct SmoothHighlightedTextView: UIViewRepresentable {
    var attributedText: NSAttributedString
    var paragraphRange: NSRange?
    var wordRange: NSRange?
    var textInsets: EdgeInsets = .init(top: 4, leading: 6, bottom: 4, trailing: 6)
    var cornerRadius: CGFloat = 6.0
    var horizontalPadding: CGFloat = 6.0
    var verticalPadding: CGFloat = 2.0

    func makeUIView(context: Context) -> SmoothHighlightTextView {
        SmoothHighlightTextView(
            attributedText: attributedText,
            insets: UIEdgeInsets(
                top: textInsets.top,
                left: textInsets.leading,
                bottom: textInsets.bottom,
                right: textInsets.trailing
            )
        )
    }

    func updateUIView(_ uiView: SmoothHighlightTextView, context: Context) {
        uiView.setContent(attributedText)
        uiView.smoothLayoutManager.cornerRadius = cornerRadius
        uiView.smoothLayoutManager.horizontalPadding = horizontalPadding
        uiView.smoothLayoutManager.verticalPadding = verticalPadding
        uiView.setHighlights(paragraph: paragraphRange, word: wordRange)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: SmoothHighlightTextView, context: Context) -> CGSize? {
        let width = proposal.width ?? 320
        let fitted = uiView.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude))
        return CGSize(width: width, height: fitted.height)
    }
}
