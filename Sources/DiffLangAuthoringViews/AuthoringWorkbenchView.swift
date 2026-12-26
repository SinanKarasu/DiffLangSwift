import DiffLangAuthoringCore
import Foundation
import SwiftUI

public struct AuthoringWorkbenchView: View {
    @StateObject private var model: AuthoringModel

    public init(evaluators: [any CellEvaluator] = []) {
        _model = StateObject(wrappedValue: AuthoringModel(
            source: AuthoringModel.exampleDocument,
            evaluators: evaluators
        ))
    }

    public var body: some View {
        VStack(spacing: 0) {
            authoringBar
            Divider()

            HSplitView {
                sourcePane
                    .frame(minWidth: 390, idealWidth: 560)

                previewPane
                    .frame(minWidth: 460, idealWidth: 720)
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .navigationTitle(model.windowTitle)
        .onReceive(
            NotificationCenter.default.publisher(for: .newExampleDocument)
        ) { _ in
            model.newExampleDocument()
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .openAuthoringDocument)
        ) { _ in
            model.openDocument()
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .saveAuthoringDocument)
        ) { _ in
            model.saveDocument()
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .closeAuthoringDocument)
        ) { _ in
            model.closeDocument()
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .exportAuthoringTeX)
        ) { _ in
            model.exportTeX()
        }
        .alert(
            "Executable Cell",
            isPresented: Binding(
                get: { model.lastCellMessage != nil },
                set: { if !$0 { model.clearCellMessage() } }
            )
        ) {
            Button("OK") {
                model.clearCellMessage()
            }
        } message: {
            Text(model.lastCellMessage ?? "")
        }
        .alert(
            "File Operation Failed",
            isPresented: Binding(
                get: { model.fileError != nil },
                set: { if !$0 { model.clearFileError() } }
            )
        ) {
            Button("OK") {
                model.clearFileError()
            }
        } message: {
            Text(model.fileError ?? "")
        }
    }

    private var authoringBar: some View {
        HStack(spacing: 10) {
            Label("Authoring Lab", systemImage: "book.pages")
                .font(.headline)

            Divider()
                .frame(height: 22)

            ForEach(AuthoringSnippet.allCases) { snippet in
                Button {
                    model.insert(snippet)
                } label: {
                    Label(snippet.label, systemImage: snippet.systemImage)
                }
                .help("Insert \(snippet.label.lowercased()) syntax")
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                Text(model.documentDisplayName)
                    .lineLimit(1)
                if let fileStatus = model.fileStatus {
                    Text(fileStatus)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Button {
                model.exportTeX()
            } label: {
                Label("Export .tex", systemImage: "square.and.arrow.up")
            }
            .help("Export a body-only LaTeX fragment for \\\\input")

            Label("Markdown", systemImage: "doc.plaintext")
                .foregroundStyle(.secondary)
            Label("KaTeX 0.18.1", systemImage: "function")
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.borderless)
        .padding(.horizontal, 14)
        .frame(height: 46)
    }

    private var sourcePane: some View {
        VStack(spacing: 0) {
            paneHeader("SOURCE", detail: "Markdown + LaTeX")
            Divider()
            SourceEditor(
                text: $model.source,
                requestedLine: model.requestedSourceLine,
                selectionRevision: model.sourceSelectionRevision,
                onSelectionLineChanged: model.editorSelected
            )
        }
    }

    private var previewPane: some View {
        VStack(spacing: 0) {
            paneHeader(
                "PREVIEW",
                detail: "\(model.renderedBlocks.count) document blocks"
            )
            Divider()
            AuthoringPreview(
                blocks: model.renderedBlocks,
                activeLine: model.activeSourceLine,
                cellOutputs: model.cellOutputs,
                onSelectLine: model.previewSelected,
                onRunCell: model.runCell
            )
        }
    }

    private func paneHeader(_ title: String, detail: String) -> some View {
        HStack {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Spacer()
            Text(detail)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .frame(height: 32)
        .background(Color(nsColor: .controlBackgroundColor))
    }
}

public struct AuthoringWorkbenchCommands: Commands {
    public init() {}

    public var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Example Document") {
                NotificationCenter.default.post(
                    name: .newExampleDocument,
                    object: nil
                )
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])

            Button("Open…") {
                NotificationCenter.default.post(
                    name: .openAuthoringDocument,
                    object: nil
                )
            }
            .keyboardShortcut("o", modifiers: .command)

            Divider()

            Button("Close Document") {
                NotificationCenter.default.post(
                    name: .closeAuthoringDocument,
                    object: nil
                )
            }
            .keyboardShortcut("w", modifiers: [.command, .shift])
        }

        CommandGroup(replacing: .saveItem) {
            Button("Save") {
                NotificationCenter.default.post(
                    name: .saveAuthoringDocument,
                    object: nil
                )
            }
            .keyboardShortcut("s", modifiers: .command)
        }

        CommandGroup(replacing: .importExport) {
            Button("Export TeX…") {
                NotificationCenter.default.post(
                    name: .exportAuthoringTeX,
                    object: nil
                )
            }
            .keyboardShortcut("e", modifiers: [.command, .shift])
        }
    }
}

extension Notification.Name {
    static let newExampleDocument = Notification.Name("newExampleDocument")
    static let openAuthoringDocument = Notification.Name("openAuthoringDocument")
    static let saveAuthoringDocument = Notification.Name("saveAuthoringDocument")
    static let closeAuthoringDocument = Notification.Name("closeAuthoringDocument")
    static let exportAuthoringTeX = Notification.Name("exportAuthoringTeX")
}
