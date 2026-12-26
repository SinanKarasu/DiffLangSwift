import Foundation
import Markdown

public struct RenderedAuthoringBlock: Hashable, Codable, Sendable, Identifiable {
    public var id: String
    public var html: String
    public var startLine: Int
    public var endLine: Int
    public var kind: String

    public init(
        id: String,
        html: String,
        startLine: Int,
        endLine: Int,
        kind: String
    ) {
        self.id = id
        self.html = html
        self.startLine = startLine
        self.endLine = endLine
        self.kind = kind
    }
}

public struct AuthoringBlockRenderContext: Sendable {
    public var document: AuthoringDocument

    public init(document: AuthoringDocument) {
        self.document = document
    }
}

public protocol AuthoringBlockRenderer: Sendable {
    func accepts(_ kind: AuthoringBlockKind) -> Bool
    func render(
        _ block: AuthoringBlock,
        context: AuthoringBlockRenderContext
    ) -> String
}

public struct AuthoringRendererRegistry: Sendable {
    private var renderers: [any AuthoringBlockRenderer]

    public init(renderers: [any AuthoringBlockRenderer] = []) {
        self.renderers = renderers
    }

    public mutating func register(_ renderer: any AuthoringBlockRenderer) {
        renderers.append(renderer)
    }

    public func renderer(
        for kind: AuthoringBlockKind
    ) -> (any AuthoringBlockRenderer)? {
        renderers.last { $0.accepts(kind) }
    }

    public static func standard() -> Self {
        Self(
            renderers: [
                MarkdownBlockRenderer(),
                DisplayMathBlockRenderer(),
                ExecutableCellBlockRenderer(),
                DirectiveBlockRenderer()
            ]
        )
    }
}

public struct AuthoringDocumentRenderer: Sendable {
    public var registry: AuthoringRendererRegistry

    public init(registry: AuthoringRendererRegistry = .standard()) {
        self.registry = registry
    }

    public func render(_ document: AuthoringDocument) -> [RenderedAuthoringBlock] {
        let context = AuthoringBlockRenderContext(document: document)
        return document.blocks.map { block in
            let html = registry.renderer(for: block.kind)?
                .render(block, context: context)
                ?? """
                <div class="render-error">No renderer for this document block.</div>
                """

            return RenderedAuthoringBlock(
                id: block.id,
                html: html,
                startLine: block.sourceRange.lowerBound.line,
                endLine: max(
                    block.sourceRange.lowerBound.line,
                    block.sourceRange.upperBound.line
                ),
                kind: kindName(block.kind)
            )
        }
    }

    private func kindName(_ kind: AuthoringBlockKind) -> String {
        switch kind {
        case .markdown:
            return "markdown"
        case .displayMath:
            return "math"
        case .executable(let language):
            return "cell-\(language)"
        case .directive(let name):
            return "directive-\(name)"
        }
    }
}

public struct MarkdownBlockRenderer: AuthoringBlockRenderer {
    public init() {}

    public func accepts(_ kind: AuthoringBlockKind) -> Bool {
        kind == .markdown
    }

    public func render(
        _ block: AuthoringBlock,
        context: AuthoringBlockRenderContext
    ) -> String {
        let prepared = InlineMathProcessing.prepare(block.source)
        var visitor = MarkdownHTMLVisitor(
            inlineMath: prepared.expressions
        )
        return visitor.visit(Document(parsing: prepared.markdown))
    }
}

public struct DisplayMathBlockRenderer: AuthoringBlockRenderer {
    public init() {}

    public func accepts(_ kind: AuthoringBlockKind) -> Bool {
        kind == .displayMath
    }

    public func render(
        _ block: AuthoringBlock,
        context: AuthoringBlockRenderContext
    ) -> String {
        """
        <div class="math-display" data-tex="\(htmlAttribute(block.source))"></div>
        """
    }
}

public struct ExecutableCellBlockRenderer: AuthoringBlockRenderer {
    public init() {}

    public func accepts(_ kind: AuthoringBlockKind) -> Bool {
        if case .executable = kind {
            return true
        }
        return false
    }

    public func render(
        _ block: AuthoringBlock,
        context: AuthoringBlockRenderContext
    ) -> String {
        guard case .executable(let language) = block.kind else {
            return ""
        }
        let readiness: String
        switch language {
        case "julia":
            readiness = "Ready to run through JuliaCore."
        case "geometry":
            readiness = "Ready for coordinate-free geometric type checking."
        default:
            readiness = "Ready to run through the DiffLang reference interpreter."
        }

        return """
        <article class="code-cell">
          <header>
            <span class="cell-language">\(htmlText(language))</span>
            <button class="run-cell" data-cell-id="\(htmlAttribute(block.id))">
              Run
            </button>
          </header>
          <pre><code>\(htmlText(block.source))</code></pre>
          <div class="cell-output" data-output-for="\(htmlAttribute(block.id))">
            \(readiness)
          </div>
        </article>
        """
    }
}

public struct DirectiveBlockRenderer: AuthoringBlockRenderer {
    public init() {}

    public func accepts(_ kind: AuthoringBlockKind) -> Bool {
        if case .directive = kind {
            return true
        }
        return false
    }

    public func render(
        _ block: AuthoringBlock,
        context: AuthoringBlockRenderContext
    ) -> String {
        guard case .directive(let name) = block.kind else {
            return ""
        }

        return """
        <aside class="directive">
          <strong>@\(htmlText(name))</strong>
          <pre><code>\(htmlText(block.source))</code></pre>
        </aside>
        """
    }
}

private struct MarkdownHTMLVisitor: MarkupVisitor {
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
            renderText: htmlText,
            renderMath: {
                """
                <span class="math-inline" data-tex="\(htmlAttribute($0))"></span>
                """
            }
        )
    }

    mutating func visitParagraph(_ paragraph: Paragraph) -> String {
        "<p>\(renderChildren(of: paragraph))</p>"
    }

    mutating func visitHeading(_ heading: Heading) -> String {
        let level = min(max(heading.level, 1), 6)
        return "<h\(level)>\(renderChildren(of: heading))</h\(level)>"
    }

    mutating func visitEmphasis(_ emphasis: Emphasis) -> String {
        "<em>\(renderChildren(of: emphasis))</em>"
    }

    mutating func visitStrong(_ strong: Strong) -> String {
        "<strong>\(renderChildren(of: strong))</strong>"
    }

    mutating func visitStrikethrough(_ strikethrough: Strikethrough) -> String {
        "<del>\(renderChildren(of: strikethrough))</del>"
    }

    mutating func visitInlineCode(_ inlineCode: InlineCode) -> String {
        "<code>\(htmlText(inlineCode.code))</code>"
    }

    mutating func visitCodeBlock(_ codeBlock: CodeBlock) -> String {
        let language = codeBlock.language.map {
            " class=\"language-\(htmlAttribute($0))\""
        } ?? ""
        return "<pre><code\(language)>\(htmlText(codeBlock.code))</code></pre>"
    }

    mutating func visitBlockQuote(_ blockQuote: BlockQuote) -> String {
        "<blockquote>\(renderChildren(of: blockQuote))</blockquote>"
    }

    mutating func visitUnorderedList(_ unorderedList: UnorderedList) -> String {
        "<ul>\(renderChildren(of: unorderedList))</ul>"
    }

    mutating func visitOrderedList(_ orderedList: OrderedList) -> String {
        let start = orderedList.startIndex
        let attribute = start == 1 ? "" : " start=\"\(start)\""
        return "<ol\(attribute)>\(renderChildren(of: orderedList))</ol>"
    }

    mutating func visitListItem(_ listItem: ListItem) -> String {
        "<li>\(renderChildren(of: listItem))</li>"
    }

    mutating func visitLink(_ link: Link) -> String {
        guard let destination = link.destination,
              isSafeLink(destination) else {
            return renderChildren(of: link)
        }
        let title = link.title.map {
            " title=\"\(htmlAttribute($0))\""
        } ?? ""
        return """
        <a href="\(htmlAttribute(destination))"\(title)>\(renderChildren(of: link))</a>
        """
    }

    mutating func visitImage(_ image: Image) -> String {
        let description = image.plainText
        return "<span class=\"image-placeholder\">[Image: \(htmlText(description))]</span>"
    }

    mutating func visitSoftBreak(_ softBreak: SoftBreak) -> String {
        "\n"
    }

    mutating func visitLineBreak(_ lineBreak: LineBreak) -> String {
        "<br>"
    }

    mutating func visitThematicBreak(_ thematicBreak: ThematicBreak) -> String {
        "<hr>"
    }

    mutating func visitInlineHTML(_ inlineHTML: InlineHTML) -> String {
        htmlText(inlineHTML.rawHTML)
    }

    mutating func visitHTMLBlock(_ html: HTMLBlock) -> String {
        "<pre class=\"html-source\"><code>\(htmlText(html.rawHTML))</code></pre>"
    }

    private mutating func renderChildren(of markup: Markup) -> String {
        markup.children.map { visit($0) }.joined()
    }

    private func isSafeLink(_ destination: String) -> Bool {
        guard let components = URLComponents(string: destination) else {
            return false
        }
        guard let scheme = components.scheme?.lowercased() else {
            return true
        }
        return scheme == "https" || scheme == "http" || scheme == "mailto"
    }
}

private func htmlText(_ value: String) -> String {
    value
        .replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
}

private func htmlAttribute(_ value: String) -> String {
    htmlText(value)
        .replacingOccurrences(of: "\"", with: "&quot;")
        .replacingOccurrences(of: "'", with: "&#39;")
        .replacingOccurrences(of: "\n", with: "&#10;")
        .replacingOccurrences(of: "\r", with: "&#13;")
}
