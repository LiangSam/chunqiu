import AppKit
import SwiftUI

struct JumpTarget: Equatable {
    let id = UUID()
    let range: NSRange
}

struct SyntaxTextView: NSViewRepresentable {
    @Binding var text: String
    let analysis: AnalysisResult
    let preset: HighlightPreset
    let activeCategories: Set<TokenCategory>
    let fontSize: CGFloat
    let jumpTarget: JumpTarget?
    let onTextChange: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = true
        scrollView.backgroundColor = NSColor.textBackgroundColor

        guard let textView = scrollView.documentView as? NSTextView else {
            return scrollView
        }

        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.usesFindBar = true
        textView.isIncrementalSearchingEnabled = true
        textView.drawsBackground = true
        textView.backgroundColor = NSColor.textBackgroundColor
        textView.insertionPointColor = NSColor.controlAccentColor
        textView.textContainerInset = NSSize(width: 56, height: 40)

        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]

        if let container = textView.textContainer {
            container.widthTracksTextView = true
            container.heightTracksTextView = false
            container.containerSize = NSSize(
                width: CGFloat.greatestFiniteMagnitude,
                height: CGFloat.greatestFiniteMagnitude
            )
        }
        textView.layoutManager?.allowsNonContiguousLayout = false

        scrollView.contentView.postsBoundsChangedNotifications = true
        scrollView.postsFrameChangedNotifications = true
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.viewportDidResize(_:)),
            name: NSView.frameDidChangeNotification,
            object: scrollView
        )

        textView.string = text
        context.coordinator.textView = textView
        context.coordinator.scrollView = scrollView
        context.coordinator.updateCenteredInsets()

        let sig = styleSignature()
        applyHighlighting(to: textView)
        context.coordinator.lastStyleSignature = sig
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? NSTextView else { return }

        if textView.hasMarkedText() {
            return
        }

        var textReplaced = false
        if textView.string != text {
            let selected = textView.selectedRanges
            context.coordinator.isUpdatingFromSwiftUI = true
            textView.string = text
            let maxLen = (text as NSString).length
            let safeRanges = selected.compactMap { val -> NSValue? in
                let r = val.rangeValue
                guard r.location <= maxLen else { return nil }
                let clampedLen = min(r.length, maxLen - r.location)
                return NSValue(range: NSRange(location: r.location, length: clampedLen))
            }
            if !safeRanges.isEmpty {
                textView.selectedRanges = safeRanges
            }
            context.coordinator.isUpdatingFromSwiftUI = false
            textReplaced = true
        }

        let sig = styleSignature()
        if textReplaced || context.coordinator.lastStyleSignature != sig {
            applyHighlighting(to: textView)
            context.coordinator.lastStyleSignature = sig
        }

        // 处理右侧诊断面板或逻辑链点击跳转
        if let target = jumpTarget, target.id != context.coordinator.lastJumpID {
            context.coordinator.lastJumpID = target.id
            let maxLen = (textView.string as NSString).length
            if target.range.location + target.range.length <= maxLen {
                textView.window?.makeFirstResponder(textView)
                textView.setSelectedRange(target.range)
                textView.scrollRangeToVisible(target.range)
                textView.showFindIndicator(for: target.range)
            }
        }
    }

    private func styleSignature() -> StyleSignature {
        StyleSignature(
            analysisRevision: analysis.revision,
            preset: preset,
            activeCategories: activeCategories,
            fontSize: fontSize,
            textLength: (text as NSString).length
        )
    }

    private func applyHighlighting(to textView: NSTextView) {
        guard let storage = textView.textStorage else { return }
        let fullLength = storage.length
        guard fullLength > 0 else {
            textView.typingAttributes = baseTypingAttributes()
            return
        }

        let fullRange = NSRange(location: 0, length: fullLength)
        let baseFont = NSFont.systemFont(ofSize: fontSize, weight: .regular)
        let mediumFont = NSFont.systemFont(ofSize: fontSize, weight: .medium)
        let semiboldFont = NSFont.systemFont(ofSize: fontSize, weight: .semibold)
        let monoFont = NSFont.monospacedSystemFont(ofSize: max(fontSize - 3, 12), weight: .regular)

        let paragraph = NSMutableParagraphStyle()
        let lineHeight = round(fontSize * 1.58)
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.lineSpacing = 0
        paragraph.paragraphSpacing = 12

        let baseColor: NSColor
        switch preset {
        case .plain:
            baseColor = NSColor.labelColor
        case .chunqiu:
            baseColor = activeCategories.isEmpty
                ? NSColor.labelColor
                : NSColor.labelColor.withAlphaComponent(0.55)
        case .skeleton:
            baseColor = NSColor.labelColor.withAlphaComponent(0.90)
        case .logicOnly, .factsOnly:
            baseColor = NSColor.labelColor.withAlphaComponent(0.26)
        }

        storage.beginEditing()

        storage.setAttributes([
            .font: baseFont,
            .foregroundColor: baseColor,
            .paragraphStyle: paragraph
        ], range: fullRange)

        if let fm = analysis.frontmatterRange, fm.location + fm.length <= fullLength {
            storage.addAttributes([
                .font: monoFont,
                .foregroundColor: NSColor.secondaryLabelColor.withAlphaComponent(0.55)
            ], range: fm)
        }

        if preset != .plain {
            // 在「逻辑」模式下，用柔和下划线标出反问句整句
            if preset == .logicOnly {
                let rhetoricalColor = TokenCategory.conjunction.nsColor.withAlphaComponent(0.65)
                for r in analysis.rhetoricalRanges {
                    guard r.location + r.length <= fullLength else { continue }
                    storage.addAttributes([
                        .foregroundColor: NSColor.labelColor.withAlphaComponent(0.85),
                        .underlineStyle: NSUnderlineStyle.patternDot.rawValue | NSUnderlineStyle.single.rawValue,
                        .underlineColor: rhetoricalColor
                    ], range: r)
                }
            }

            let fadedModifierColor = NSColor.labelColor.withAlphaComponent(0.20)

            for token in analysis.tokens {
                guard token.range.location + token.range.length <= fullLength else { continue }

                // 硬事实层只在勾选 .fact 或处于事实模式时染色，避免干扰常规词性视图
                if token.category == .fact && !activeCategories.contains(.fact) {
                    continue
                }

                // 骨架模式：淡化形容词与副词；赘语同样淡化并加删除线
                if preset == .skeleton && (token.category == .adjective || token.category == .adverb) {
                    storage.addAttributes([
                        .foregroundColor: fadedModifierColor
                    ], range: token.range)
                    continue
                }

                guard activeCategories.contains(token.category) else { continue }

                var attrs: [NSAttributedString.Key: Any] = [
                    .foregroundColor: token.category.nsColor
                ]

                if let bg = token.category.highlightBackground {
                    attrs[.backgroundColor] = bg
                }

                switch token.category {
                case .conjunction, .customWatch:
                    attrs[.font] = semiboldFont
                case .fact:
                    attrs[.font] = mediumFont
                case .clutter:
                    attrs[.strikethroughStyle] = NSUnderlineStyle.single.rawValue
                    attrs[.strikethroughColor] = token.category.nsColor.withAlphaComponent(0.75)
                    if preset == .skeleton {
                        attrs[.foregroundColor] = fadedModifierColor
                    }
                default:
                    break
                }

                if token.category == .customWatch {
                    attrs[.underlineStyle] = NSUnderlineStyle.single.rawValue
                    attrs[.underlineColor] = token.category.nsColor
                }

                storage.addAttributes(attrs, range: token.range)
            }
        }

        storage.endEditing()
        textView.typingAttributes = baseTypingAttributes()

        if let lm = textView.layoutManager, let tc = textView.textContainer {
            lm.ensureLayout(for: tc)
        }
        textView.needsDisplay = true
    }

    private func baseTypingAttributes() -> [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        let lineHeight = round(fontSize * 1.58)
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.lineSpacing = 0
        paragraph.paragraphSpacing = 12
        return [
            .font: NSFont.systemFont(ofSize: fontSize, weight: .regular),
            .foregroundColor: NSColor.labelColor,
            .paragraphStyle: paragraph
        ]
    }

    struct StyleSignature: Equatable {
        let analysisRevision: UUID
        let preset: HighlightPreset
        let activeCategories: Set<TokenCategory>
        let fontSize: CGFloat
        let textLength: Int
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: SyntaxTextView
        weak var textView: NSTextView?
        weak var scrollView: NSScrollView?
        var isUpdatingFromSwiftUI = false
        var lastStyleSignature: StyleSignature?
        var lastJumpID: UUID?

        init(_ parent: SyntaxTextView) {
            self.parent = parent
        }

        deinit {
            NotificationCenter.default.removeObserver(self)
        }

        @MainActor @objc func viewportDidResize(_ notification: Notification) {
            updateCenteredInsets()
        }

        @MainActor func updateCenteredInsets() {
            guard let scrollView, let textView else { return }
            let availableWidth = scrollView.contentSize.width
            guard availableWidth > 100 else { return }
            let maxLineWidth: CGFloat = 680
            let horizontalInset = max(44, floor((availableWidth - maxLineWidth) / 2))
            if abs(textView.textContainerInset.width - horizontalInset) > 1 {
                textView.textContainerInset = NSSize(width: horizontalInset, height: 40)
            }
        }

        func textDidChange(_ notification: Notification) {
            guard !isUpdatingFromSwiftUI,
                  let textView = notification.object as? NSTextView,
                  !textView.hasMarkedText()
            else { return }
            let newText = textView.string
            parent.onTextChange(newText)
        }
    }
}
