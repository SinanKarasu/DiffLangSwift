import Foundation
import Markdown

public struct LaTeXDocumentExporter: Sendable {
    private let parser: MarkdownAuthoringParser

    public init(parser: MarkdownAuthoringParser = .init()) {
        self.parser = parser
    }

    /// Produces a LaTeX body fragment with no preamble or document wrapper.
    public func export(_ source: String) -> String {
        let document = parser.parse(source)
        let blocks = document.blocks.map(export)
        return blocks
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            + "\n"
    }

    private func export(_ block: AuthoringBlock) -> String {
        switch block.kind {
        case .markdown:
            let prepared = InlineMathProcessing.prepare(block.source)
            var visitor = LaTeXMarkdownVisitor(
                inlineMath: prepared.expressions
            )
            return visitor.visit(Document(parsing: prepared.markdown))
                .trimmingCharacters(in: .whitespacesAndNewlines)

        case .displayMath:
            return "\\[\n\(block.source)\n\\]"

        case .executable(let language):
            return """
            % DiffLang Authoring Lab executable cell: \(latexComment(language))
            \\begin{verbatim}
            \(block.source)
            \\end{verbatim}
            """

        case .directive(let name):
            return latexComment(
                "DiffLang directive @\(name)\n\(block.source)"
            )
        }
    }
}

private struct LaTeXMarkdownVisitor: MarkupVisitor {
    typealias Result = String

    let inlineMath: [String]

    mutating func defaultVisit(_ markup: Markup) -> String {
        renderChildren(of: markup)
    }

    mutating func visitDocument(_ document: Document) -> String {
        renderChildren(of: document)
    }

    mutating func visitText(_ text: Text) -> String {
        InlineMathProcessing.substitute(
            in: text.string,
            expressions: inlineMath,
            renderText: latexText,
            renderMath: { "\\(\($0)\\)" }
        )
    }

    mutating func visitParagraph(_ paragraph: Paragraph) -> String {
        renderChildren(of: paragraph)
    }

    mutating func visitHeading(_ heading: Heading) -> String {
        let command = switch min(max(heading.level, 1), 6) {
        case 1: "section"
        case 2: "subsection"
        case 3: "subsubsection"
        case 4: "paragraph"
        default: "subparagraph"
        }
        return "\\\(command){\(renderChildren(of: heading))}"
    }

    mutating func visitEmphasis(_ emphasis: Emphasis) -> String {
        "\\emph{\(renderChildren(of: emphasis))}"
    }

    mutating func visitStrong(_ strong: Strong) -> String {
        "\\textbf{\(renderChildren(of: strong))}"
    }

    mutating func visitStrikethrough(_ strikethrough: Strikethrough) -> String {
        renderChildren(of: strikethrough)
    }

    mutating func visitInlineCode(_ inlineCode: InlineCode) -> String {
        "\\texttt{\(latexText(inlineCode.code))}"
    }

    mutating func visitCodeBlock(_ codeBlock: CodeBlock) -> String {
        """
        \\begin{verbatim}
        \(codeBlock.code.trimmingCharacters(in: .newlines))
        \\end{verbatim}
        """
    }

    mutating func visitBlockQuote(_ blockQuote: BlockQuote) -> String {
        """
        \\begin{quote}
        \(renderChildren(of: blockQuote))
        \\end{quote}
        """
    }

    mutating func visitUnorderedList(_ unorderedList: UnorderedList) -> String {
        """
        \\begin{itemize}
        \(renderChildren(of: unorderedList))
        \\end{itemize}
        """
    }

    mutating func visitOrderedList(_ orderedList: OrderedList) -> String {
        """
        \\begin{enumerate}
        \(renderChildren(of: orderedList))
        \\end{enumerate}
        """
    }

    mutating func visitListItem(_ listItem: ListItem) -> String {
        "\\item \(renderChildren(of: listItem))\n"
    }

    mutating func visitLink(_ link: Link) -> String {
        let label = renderChildren(of: link)
        guard let destination = link.destination else {
            return label
        }
        return "\(label) (\\texttt{\(latexText(destination))})"
    }

    mutating func visitImage(_ image: Image) -> String {
        "\\textbf{[Image: \(latexText(image.plainText))]}"
    }

    mutating func visitSoftBreak(_ softBreak: SoftBreak) -> String {
        "\n"
    }

    mutating func visitLineBreak(_ lineBreak: LineBreak) -> String {
        "\\\\\n"
    }

    mutating func visitThematicBreak(_ thematicBreak: ThematicBreak) -> String {
        "\\medskip\\hrule\\medskip"
    }

    mutating func visitInlineHTML(_ inlineHTML: InlineHTML) -> String {
        latexComment("HTML omitted: \(inlineHTML.rawHTML)")
    }

    mutating func visitHTMLBlock(_ html: HTMLBlock) -> String {
        latexComment("HTML omitted:\n\(html.rawHTML)")
    }

    private mutating func renderChildren(of markup: Markup) -> String {
        markup.children.map { visit($0) }.joined()
    }
}

private func latexText(_ value: String) -> String {
    var result = ""
    for character in value {
        switch character {
        case "\\": result += "\\textbackslash{}"
        case "{": result += "\\{"
        case "}": result += "\\}"
        case "$": result += "\\$"
        case "&": result += "\\&"
        case "#": result += "\\#"
        case "_": result += "\\_"
        case "%": result += "\\%"
        case "~": result += "\\textasciitilde{}"
        case "^": result += "\\textasciicircum{}"
        default: result.append(character)
        }
    }
    return result
}

private func latexComment(_ value: String) -> String {
    value
        .split(separator: "\n", omittingEmptySubsequences: false)
        .map { "% \($0)" }
        .joined(separator: "\n")
}
