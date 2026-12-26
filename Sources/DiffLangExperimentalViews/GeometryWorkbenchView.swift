import AppKit
import DiffLangSymEngineAdapter
import DiffLangWorkbenchPlugin
import LanguageWorkbenchViews
import SwiftUI
import UniformTypeIdentifiers

/// A program editor with explicit file lifecycle, separate from manuscripts.
struct GeometryWorkbenchView: View {
    @StateObject private var model = LanguageWorkbenchModel(
        plugin: GeometryLanguagePlugin(symbolics: SymEngineDifferentiator()), source: GeometryLanguagePlugin.sampleProgram,
        sourceName: "Untitled.dlgeo")
    @State private var documentURL: URL?
    @State private var savedSource = GeometryLanguagePlugin.sampleProgram
    @State private var fileError: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Open .dlgeo…", systemImage: "folder") { open() }
                Button("Save", systemImage: "square.and.arrow.down") { _ = save() }
                Spacer()
                Text(model.sourceName + (model.source == savedSource ? "" : " — Edited"))
                    .foregroundStyle(.secondary)
            }
            .padding(10)
            LanguageWorkbenchView(model: model)
        }
        .navigationTitle("Geometry Workbench")
        .alert("File Operation Failed", isPresented: Binding(
            get: { fileError != nil }, set: { if !$0 { fileError = nil } })) {
            Button("OK") { fileError = nil }
        } message: { Text(fileError ?? "") }
    }

    private func open() {
        if model.source != savedSource {
            let alert = NSAlert()
            alert.messageText = "Save changes before opening another program?"
            alert.addButton(withTitle: "Save")
            alert.addButton(withTitle: "Cancel")
            alert.addButton(withTitle: "Discard Changes")
            switch alert.runModal() {
            case .alertFirstButtonReturn: guard save() else { return }
            case .alertThirdButtonReturn: break
            default: return
            }
        }
        let panel = NSOpenPanel()
        panel.title = "Open DiffLang Geometry Program"
        panel.allowedContentTypes = [UTType(filenameExtension: "dlgeo") ?? .plainText]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let source = try String(contentsOf: url, encoding: .utf8)
            model.stop()
            model.clearOutput()
            model.breakpoints = []
            model.source = source
            model.sourceName = url.lastPathComponent
            documentURL = url
            savedSource = source
            model.analyze()
        } catch { fileError = error.localizedDescription }
    }

    private func save() -> Bool {
        let url: URL
        if let documentURL { url = documentURL }
        else {
            let panel = NSSavePanel()
            panel.allowedContentTypes = [UTType(filenameExtension: "dlgeo") ?? .plainText]
            panel.nameFieldStringValue = model.sourceName
            guard panel.runModal() == .OK, let selected = panel.url else { return false }
            url = selected
        }
        do {
            try model.source.write(to: url, atomically: true, encoding: .utf8)
            documentURL = url
            model.sourceName = url.lastPathComponent
            savedSource = model.source
            return true
        } catch { fileError = error.localizedDescription; return false }
    }
}
