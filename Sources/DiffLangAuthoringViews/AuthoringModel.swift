import AppKit
import Combine
import DiffLangAuthoringCore
import Foundation
import UniformTypeIdentifiers

@MainActor
final class AuthoringModel: ObservableObject {
    @Published var source: String {
        didSet {
            hasUnsavedChanges = source != savedSource
            scheduleRender()
        }
    }

    @Published private(set) var renderedBlocks: [RenderedAuthoringBlock] = []
    @Published var activeSourceLine = 1
    @Published var requestedSourceLine: Int?
    @Published private(set) var sourceSelectionRevision = 0
    @Published private(set) var lastCellMessage: String?
    @Published private(set) var cellOutputs: [String: String] = [:]
    @Published private(set) var documentURL: URL?
    @Published private(set) var hasUnsavedChanges = false
    @Published private(set) var fileStatus: String?
    @Published private(set) var fileError: String?

    private let parser = MarkdownAuthoringParser()
    private let renderer = AuthoringDocumentRenderer()
    private let latexExporter = LaTeXDocumentExporter()
    private var renderTask: Task<Void, Never>?
    private var savedSource: String
    private let evaluatorRegistry: CellEvaluatorRegistry

    convenience init() {
        self.init(source: AuthoringModel.exampleDocument, evaluators: [])
    }

    init(source: String, evaluators: [any CellEvaluator] = []) {
        self.source = source
        savedSource = ""
        evaluatorRegistry = CellEvaluatorRegistry(evaluators: evaluators)
        hasUnsavedChanges = source != savedSource
        renderNow()
    }

    deinit {
        renderTask?.cancel()
    }

    var documentDisplayName: String {
        documentURL?.lastPathComponent ?? "Untitled.\(AuthoringFile.sourceExtension)"
    }

    var windowTitle: String {
        documentDisplayName + (hasUnsavedChanges ? " — Edited" : "")
    }

    func newExampleDocument() {
        guard prepareToReplaceCurrentDocument() else {
            return
        }
        documentURL = nil
        savedSource = ""
        source = Self.exampleDocument
        fileStatus = "New example document"
        previewSelected(line: 1)
    }

    func insert(_ snippet: AuthoringSnippet) {
        let separator = source.hasSuffix("\n") ? "\n" : "\n\n"
        source += separator + snippet.source + "\n"
    }

    func previewSelected(line: Int) {
        requestedSourceLine = line
        sourceSelectionRevision += 1
        activeSourceLine = line
    }

    func editorSelected(line: Int) {
        if activeSourceLine != line {
            activeSourceLine = line
        }
    }

    func runCell(id: String) {
        guard let block = parser.parse(source).blocks.first(where: { $0.id == id }),
              case .executable(let language) = block.kind else {
            lastCellMessage = "The selected executable cell no longer exists."
            return
        }

        guard let evaluator = evaluatorRegistry.evaluator(for: language) else {
            cellOutputs[id] = "\(language) cell recognized; no evaluator is registered."
            return
        }

        cellOutputs[id] = "Running \(language)…"
        let request = CellEvaluationRequest(
            blockID: id,
            language: language,
            source: block.source
        )

        Task { [weak self] in
            do {
                let result = try await evaluator.evaluate(request)
                guard !Task.isCancelled else { return }
                self?.cellOutputs[id] = result.textualOutput
            } catch {
                guard !Task.isCancelled else { return }
                self?.cellOutputs[id] = error.localizedDescription
            }
        }
    }

    func clearCellMessage() {
        lastCellMessage = nil
    }

    func clearFileError() {
        fileError = nil
    }

    func openDocument() {
        guard prepareToReplaceCurrentDocument() else {
            return
        }

        let panel = NSOpenPanel()
        panel.title = "Open DiffLang Authoring Document"
        panel.prompt = "Open"
        panel.allowedContentTypes = [
            .diffLangMarkdown,
            UTType(filenameExtension: "dlmd") ?? .plainText,
            UTType(filenameExtension: "dlgeo") ?? .plainText,
            .plainText
        ]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        do {
            let openedSource = try String(contentsOf: url, encoding: .utf8)
            if url.pathExtension.lowercased() == "dlgeo" {
                documentURL = nil
                savedSource = ""
                cellOutputs = [:]
                source = GeometrySourceImport.manuscript(from: openedSource)
                fileStatus = "Imported \(url.lastPathComponent); save as a new .dlmd manuscript"
                previewSelected(line: 1)
                return
            }
            documentURL = url
            savedSource = openedSource
            source = openedSource
            hasUnsavedChanges = false
            fileStatus = "Opened \(url.lastPathComponent)"
            previewSelected(line: 1)
        } catch {
            fileError = "Could not open \(url.lastPathComponent): \(error.localizedDescription)"
        }
    }

    @discardableResult
    func saveDocument() -> Bool {
        let destination: URL
        if let documentURL {
            destination = documentURL
        } else {
            guard let selected = chooseSourceSaveDestination() else {
                return false
            }
            destination = selected
        }

        do {
            try source.write(
                to: destination,
                atomically: true,
                encoding: .utf8
            )
            documentURL = destination
            savedSource = source
            hasUnsavedChanges = false
            fileStatus = "Saved \(destination.lastPathComponent)"
            return true
        } catch {
            fileError = "Could not save \(destination.lastPathComponent): \(error.localizedDescription)"
            return false
        }
    }

    func closeDocument() {
        guard prepareToReplaceCurrentDocument() else {
            return
        }
        documentURL = nil
        savedSource = ""
        source = ""
        hasUnsavedChanges = false
        fileStatus = "Document closed"
        previewSelected(line: 1)
    }

    func exportTeX() {
        let panel = NSSavePanel()
        panel.title = "Export LaTeX Fragment"
        panel.prompt = "Export"
        panel.directoryURL = documentURL?.deletingLastPathComponent()
        panel.allowedContentTypes = [.texSource]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = documentURL?
            .deletingPathExtension()
            .lastPathComponent
            .appending(".tex")
            ?? "Untitled.tex"

        guard panel.runModal() == .OK, let selectedURL = panel.url else {
            return
        }

        let destination = selectedURL.pathExtension.isEmpty
            ? selectedURL.appendingPathExtension("tex")
            : selectedURL

        do {
            let fragment = latexExporter.export(source)
            try fragment.write(
                to: destination,
                atomically: true,
                encoding: .utf8
            )
            fileStatus = "Exported \(destination.lastPathComponent)"
        } catch {
            fileError = "Could not export \(destination.lastPathComponent): \(error.localizedDescription)"
        }
    }

    private func chooseSourceSaveDestination() -> URL? {
        let panel = NSSavePanel()
        panel.title = "Save DiffLang Authoring Document"
        panel.prompt = "Save"
        panel.allowedContentTypes = [.diffLangMarkdown]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = documentDisplayName

        guard panel.runModal() == .OK, let selectedURL = panel.url else {
            return nil
        }
        return selectedURL.pathExtension.isEmpty
            ? selectedURL.appendingPathExtension(AuthoringFile.sourceExtension)
            : selectedURL
    }

    private func prepareToReplaceCurrentDocument() -> Bool {
        guard hasUnsavedChanges else {
            return true
        }

        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "Save changes to “\(documentDisplayName)”?"
        alert.informativeText = "Your changes will be lost if you don’t save them."
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")
        alert.addButton(withTitle: "Don’t Save")

        switch alert.runModal() {
        case .alertFirstButtonReturn:
            return saveDocument()
        case .alertThirdButtonReturn:
            return true
        default:
            return false
        }
    }

    private func scheduleRender() {
        renderTask?.cancel()
        let pendingSource = source
        renderTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(80))
            guard !Task.isCancelled, let self else {
                return
            }
            let document = parser.parse(pendingSource)
            renderedBlocks = renderer.render(document)
        }
    }

    private func renderNow() {
        let document = parser.parse(source)
        renderedBlocks = renderer.render(document)
    }

    static let exampleDocument = #"""
    # The Yamabe Problem — Working Notes

    This is a **literate differential-geometry document**. Inline mathematics
    is immediate: \(g_u = u^{\frac{4}{n-2}}g\).

    ## Conformal change

    \[
    L_g u =
      -\frac{4(n-1)}{n-2}\Delta_g u
      + R_g u
      = R_{g_u}u^{\frac{n+2}{n-2}}
    \]

    Editing errors remain visible instead of stopping the document:
    \(\frac{x^2 + 1}\).

    > The manuscript source remains canonical. Rendering and semantic
    > interpretation are independent projections of it.

    ## An executable Julia cell

    ```julia
    n = 4
    conformal_exponent = 4 / (n - 2)
    ```

    ## A coordinate-free geometric cell

    ```geometry
    manifold M dimension n
    point p ∈ M
    metric g on M
    vector X at p
    let X♭ = ♭(g, X)
    ```

    ## An executable DiffLang cell

    ```difflang
    map conformalExponent(n: Real) -> Real = 4 / (n - 2)
    let exponentAt4 = conformalExponent(4)
    exponentAt4
    ```

    - Markdown provides book structure.
    - KaTeX renders mathematical leaves.
    - DiffLang and Julia remain replaceable execution backends.
    """#
}

enum AuthoringSnippet: String, CaseIterable, Identifiable {
    case heading
    case inlineMath
    case equation
    case juliaCell
    case geometryCell
    case diffLangCell

    var id: String { rawValue }

    var label: String {
        switch self {
        case .heading: "Heading"
        case .inlineMath: "Inline Math"
        case .equation: "Equation"
        case .juliaCell: "Julia Cell"
        case .geometryCell: "Geometry Cell"
        case .diffLangCell: "DiffLang Cell"
        }
    }

    var systemImage: String {
        switch self {
        case .heading: "textformat.size"
        case .inlineMath: "function"
        case .equation: "sum"
        case .juliaCell: "chevron.left.forwardslash.chevron.right"
        case .geometryCell: "angle"
        case .diffLangCell: "point.3.connected.trianglepath.dotted"
        }
    }

    var source: String {
        switch self {
        case .heading:
            "## New section"
        case .inlineMath:
            #"An inline equation \(E = mc^2\)."#
        case .equation:
            "\\[\n\\operatorname{Ric}(g) = \\lambda g\n\\]"
        case .juliaCell:
            "```julia\n# Julia source\n2 + 2\n```"
        case .geometryCell:
            "```geometry\nmanifold M dimension n\npoint p ∈ M\nmetric g on M\nvector X at p\nlet X♭ = ♭(g, X)\n```"
        case .diffLangCell:
            "```difflang\nlet E2 = Euclidean(2)\nlet c = cartesian(E2)\nmap γ(t: Real) → E2 = coordinates(c, [t, t^2])\nγ(1)\n```"
        }
    }
}

private enum AuthoringFile {
    static let sourceExtension = "dlmd"
}

private extension UTType {
    static let diffLangMarkdown = UTType(
        exportedAs: "org.bozuk.difflang-markdown",
        conformingTo: .plainText
    )

    static let texSource = UTType(
        filenameExtension: "tex",
        conformingTo: .plainText
    ) ?? .plainText
}
