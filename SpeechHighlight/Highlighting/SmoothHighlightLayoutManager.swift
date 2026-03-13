import UIKit

/// 实现圆润连接的段落高亮效果（类似卡拉OK）
/// 核心思路：收集右侧轮廓点，用二次贝塞尔曲线平滑连接
class SmoothHighlightLayoutManager: NSLayoutManager {

    // MARK: - Properties

    var paragraphRange: NSRange?
    var wordRange: NSRange?
    var cornerRadius: CGFloat = 6.0
    var paragraphColor: UIColor = UIColor(red: 0.74, green: 0.89, blue: 0.76, alpha: 1.0)
    var wordColor: UIColor = UIColor(red: 0.20, green: 0.74, blue: 0.42, alpha: 1.0)
    var horizontalPadding: CGFloat = 6.0
    var verticalPadding: CGFloat = 2.0

    // 单词高亮使用更小的 padding，确保不超出段落边界
    private var wordHorizontalPadding: CGFloat { horizontalPadding * 0.5 }
    private var wordVerticalPadding: CGFloat { verticalPadding * 0.5 }

    // MARK: - Public

    func setHighlights(paragraph: NSRange?, word: NSRange?) {
        self.paragraphRange = paragraph
        self.wordRange = word
        invalidateDisplay(forCharacterRange: NSRange(location: 0, length: textStorage?.length ?? 0))
    }

    // MARK: - Drawing

    override func drawBackground(forGlyphRange glyphsToShow: NSRange, at origin: CGPoint) {
        super.drawBackground(forGlyphRange: glyphsToShow, at: origin)
        guard let ctx = UIGraphicsGetCurrentContext() else { return }

        ctx.saveGState()

        if let pr = paragraphRange, pr.length > 0 {
            drawParagraph(range: pr, at: origin, ctx: ctx)
        }
        if let wr = wordRange, wr.length > 0 {
            drawWord(range: wr, at: origin, ctx: ctx)
        }

        ctx.restoreGState()
    }

    // MARK: - Paragraph Highlight

    private func drawParagraph(range: NSRange, at origin: CGPoint, ctx: CGContext) {
        let glyphRange = self.glyphRange(forCharacterRange: range, actualCharacterRange: nil)

        var rawRects: [CGRect] = []

        enumerateLineFragments(forGlyphRange: glyphRange) { rect, usedRect, textContainer, lineGlyphRange, _ in
            let bounding = self.boundingRect(forGlyphRange: lineGlyphRange, in: textContainer)
            let actualWidth = min(bounding.width, usedRect.width)

            rawRects.append(
                CGRect(
                    x: usedRect.origin.x - self.horizontalPadding,
                    y: usedRect.origin.y - self.verticalPadding,
                    width: actualWidth + self.horizontalPadding * 2,
                    height: usedRect.height
                ))
        }

        guard !rawRects.isEmpty else { return }

        var rects = rawRects
        for i in 0..<rects.count - 1 {
            let gap = rects[i + 1].minY - rects[i].maxY
            if gap > 0 {
                rects[i].size.height += gap / 2
                let oldY = rects[i + 1].minY
                let oldMaxY = rects[i + 1].maxY
                rects[i + 1].origin.y = oldY - gap / 2
                rects[i + 1].size.height = oldMaxY - rects[i + 1].origin.y
            }
        }

        rects[0].origin.y -= verticalPadding
        rects[0].size.height += verticalPadding
        rects[rects.count - 1].size.height += verticalPadding

        guard let path = buildOutlinePath(rects: rects) else { return }

        ctx.saveGState()
        ctx.translateBy(x: origin.x, y: origin.y)
        ctx.setFillColor(paragraphColor.cgColor)
        ctx.addPath(path.cgPath)
        ctx.fillPath()
        ctx.restoreGState()
    }

    // MARK: - Path Builder

    private func buildOutlinePath(rects: [CGRect]) -> UIBezierPath? {
        guard !rects.isEmpty else { return nil }

        let path = UIBezierPath()
        let r = cornerRadius

        if rects.count == 1 {
            path.addRoundedRect(in: rects[0], cornerRadius: r)
            return path
        }

        let first = rects[0]
        let last = rects[rects.count - 1]
        let left = first.minX

        path.move(to: CGPoint(x: left + r, y: first.minY))
        path.addLine(to: CGPoint(x: first.maxX - r, y: first.minY))
        path.addQuadCurve(
            to: CGPoint(x: first.maxX, y: first.minY + r),
            controlPoint: CGPoint(x: first.maxX, y: first.minY)
        )

        for i in 0..<rects.count - 1 {
            let cur = rects[i]
            let next = rects[i + 1]
            let jointY = cur.maxY
            let diff = cur.maxX - next.maxX

            if abs(diff) < r * 2 {
                path.addLine(to: CGPoint(x: cur.maxX, y: jointY - r))
                path.addQuadCurve(
                    to: CGPoint(x: next.maxX, y: jointY + r),
                    controlPoint: CGPoint(x: cur.maxX, y: jointY)
                )
            } else if diff > 0 {
                path.addLine(to: CGPoint(x: cur.maxX, y: jointY - r))
                path.addQuadCurve(
                    to: CGPoint(x: cur.maxX - r, y: jointY),
                    controlPoint: CGPoint(x: cur.maxX, y: jointY)
                )
                path.addLine(to: CGPoint(x: next.maxX + r, y: jointY))
                path.addQuadCurve(
                    to: CGPoint(x: next.maxX, y: jointY + r),
                    controlPoint: CGPoint(x: next.maxX, y: jointY)
                )
            } else {
                path.addLine(to: CGPoint(x: cur.maxX, y: jointY - r))
                path.addQuadCurve(
                    to: CGPoint(x: cur.maxX + r, y: jointY),
                    controlPoint: CGPoint(x: cur.maxX, y: jointY)
                )
                path.addLine(to: CGPoint(x: next.maxX - r, y: jointY))
                path.addQuadCurve(
                    to: CGPoint(x: next.maxX, y: jointY + r),
                    controlPoint: CGPoint(x: next.maxX, y: jointY)
                )
            }
        }

        path.addLine(to: CGPoint(x: last.maxX, y: last.maxY - r))
        path.addQuadCurve(
            to: CGPoint(x: last.maxX - r, y: last.maxY),
            controlPoint: CGPoint(x: last.maxX, y: last.maxY)
        )
        path.addLine(to: CGPoint(x: left + r, y: last.maxY))
        path.addQuadCurve(
            to: CGPoint(x: left, y: last.maxY - r),
            controlPoint: CGPoint(x: left, y: last.maxY)
        )
        path.addLine(to: CGPoint(x: left, y: first.minY + r))
        path.addQuadCurve(
            to: CGPoint(x: left + r, y: first.minY),
            controlPoint: CGPoint(x: left, y: first.minY)
        )

        path.close()
        return path
    }

    // MARK: - Word Highlight

    private func drawWord(range: NSRange, at origin: CGPoint, ctx: CGContext) {
        guard let tc = textContainers.first else { return }
        let glyphRange = self.glyphRange(forCharacterRange: range, actualCharacterRange: nil)
        let bounding = self.boundingRect(forGlyphRange: glyphRange, in: tc)

        var lineUsedRect: CGRect = bounding
        var lineGlyphRangeForWord: NSRange = glyphRange
        enumerateLineFragments(forGlyphRange: glyphRange) { _, usedRect, _, lineGlyphRange, stop in
            lineUsedRect = usedRect
            lineGlyphRangeForWord = lineGlyphRange
            stop.pointee = true
        }

        let lineBounding = self.boundingRect(forGlyphRange: lineGlyphRangeForWord, in: tc)
        let lineActualWidth = min(lineBounding.width, lineUsedRect.width)
        let paragraphRightEdge = origin.x + lineUsedRect.origin.x - horizontalPadding + lineActualWidth + horizontalPadding * 2

        var wordLeft = origin.x + bounding.origin.x - wordHorizontalPadding
        var wordRight = origin.x + bounding.origin.x + bounding.width + wordHorizontalPadding

        let paragraphLeftEdge = origin.x + lineUsedRect.origin.x - horizontalPadding
        wordLeft = max(wordLeft, paragraphLeftEdge)
        wordRight = min(wordRight, paragraphRightEdge)

        let inset = wordVerticalPadding + 2
        let rect = CGRect(
            x: wordLeft,
            y: origin.y + lineUsedRect.origin.y - verticalPadding + inset,
            width: wordRight - wordLeft,
            height: lineUsedRect.height - inset * 2
        )

        let rounded = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
        ctx.setFillColor(wordColor.cgColor)
        ctx.addPath(rounded.cgPath)
        ctx.fillPath()
    }
}

// MARK: - UIBezierPath Helper

extension UIBezierPath {
    fileprivate func addRoundedRect(in rect: CGRect, cornerRadius r: CGFloat) {
        let r = min(r, min(rect.width, rect.height) / 2)
        move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r), controlPoint: CGPoint(x: rect.maxX, y: rect.minY))
        addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), controlPoint: CGPoint(x: rect.maxX, y: rect.maxY))
        addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), controlPoint: CGPoint(x: rect.minX, y: rect.maxY))
        addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY), controlPoint: CGPoint(x: rect.minX, y: rect.minY))
        close()
    }
}
