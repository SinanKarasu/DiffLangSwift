import AppKit
import SwiftUI

struct SourceEditor: NSViewRepresentable {
    @Binding var text: String
    var requestedLine: Int?
    var selectionRevision: Int
    var onSelectionLineChanged: (Int) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let textView = NSTextView()
        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.allowsUndo = true
        textView.usesFindBar = true
        textView.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = .labelColor
        textView.backgroundColor = .textBackgroundColor
        textView.textContainerInset = NSSize(width: 14, height: 14)
        textView.string = text
        textView.autoresizingMask = [.width]
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.textContainer?.widthTracksTextView = true

        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.documentView = textView
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else {
            return
        }

        context.coordinator.parent = self
        // AppKit sends delegate notifications synchronously when SwiftUI sets
        // text/selection here. Never publish them back during this view update.
        context.coordinator.isApplyingViewUpdate = true
        defer { context.coordinator.isApplyingViewUpdate = false }

        if textView.string != text {
            let selection = textView.selectedRange()
            textView.string = text
            textView.setSelectedRange(
                NSRange(
                    location: min(selection.location, textView.string.utf16.count),
                    length: 0
                )
            )
        }

        if let requestedLine,
           selectionRevision != context.coordinator.lastSelectionRevision {
            context.coordinator.lastSelectionRevision = selectionRevision
            select(line: requestedLine, in: textView)
        }
    }

    private func select(line: Int, in textView: NSTextView) {
        let string = textView.string as NSString
        var currentLine = 1
        var location = 0

        while currentLine < line, location < string.length {
            let range = string.lineRange(
                for: NSRange(location: location, length: 0)
            )
            location = NSMaxRange(range)
            currentLine += 1
        }

        guard currentLine == line else {
            return
        }

        let lineRange = string.lineRange(
            for: NSRange(location: location, length: 0)
        )
        textView.setSelectedRange(lineRange)
        textView.scrollRangeToVisible(lineRange)
        textView.window?.makeFirstResponder(textView)
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: SourceEditor
        var lastSelectionRevision = -1
        var isApplyingViewUpdate = false

        init(parent: SourceEditor) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard !isApplyingViewUpdate,
                  let textView = notification.object as? NSTextView else {
                return
            }
            parent.text = textView.string
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard !isApplyingViewUpdate,
                  let textView = notification.object as? NSTextView else {
                return
            }
            let prefix = (textView.string as NSString).substring(
                to: min(
                    textView.selectedRange().location,
                    textView.string.utf16.count
                )
            )
            let line = prefix.reduce(into: 1) { result, character in
                if character == "\n" {
                    result += 1
                }
            }
            parent.onSelectionLineChanged(line)
        }
    }
}
