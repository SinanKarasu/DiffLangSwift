import DiffLangAuthoringCore
import Foundation
import SwiftUI
import WebKit

struct AuthoringPreview: NSViewRepresentable {
    var blocks: [RenderedAuthoringBlock]
    var activeLine: Int
    var cellOutputs: [String: String]
    var onSelectLine: (Int) -> Void
    var onRunCell: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.userContentController.add(
            context.coordinator,
            name: "authoring"
        )

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.setValue(false, forKey: "drawsBackground")

        guard let webDirectory = Bundle.module.url(
            forResource: "Web",
            withExtension: nil
        ),
        let previewURL = Bundle.module.url(
            forResource: "preview",
            withExtension: "html",
            subdirectory: "Web"
        ) else {
            webView.loadHTMLString(
                "<h1>Preview resources are missing.</h1>",
                baseURL: nil
            )
            return webView
        }

        webView.loadFileURL(
            previewURL,
            allowingReadAccessTo: webDirectory
        )
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.pendingBlocks = blocks
        context.coordinator.pendingActiveLine = activeLine
        context.coordinator.pendingCellOutputs = cellOutputs
        context.coordinator.flush(to: webView)
    }

    static func dismantleNSView(
        _ webView: WKWebView,
        coordinator: Coordinator
    ) {
        webView.configuration.userContentController.removeScriptMessageHandler(
            forName: "authoring"
        )
        webView.navigationDelegate = nil
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var parent: AuthoringPreview
        var isReady = false
        var pendingBlocks: [RenderedAuthoringBlock] = []
        var pendingActiveLine = 1
        var pendingCellOutputs: [String: String] = [:]
        private var lastPayload: Data?
        private var lastCellOutputsPayload: Data?
        private var lastHighlightedLine: Int?

        init(parent: AuthoringPreview) {
            self.parent = parent
        }

        func webView(
            _ webView: WKWebView,
            didFinish navigation: WKNavigation!
        ) {
            isReady = true
            flush(to: webView, force: true)
        }

        func flush(to webView: WKWebView, force: Bool = false) {
            guard isReady else {
                return
            }

            var blocksChanged = false
            if let payload = try? JSONEncoder().encode(pendingBlocks),
               force || payload != lastPayload,
               let json = String(data: payload, encoding: .utf8) {
                lastPayload = payload
                blocksChanged = true
                webView.evaluateJavaScript(
                    "window.authoring.updateBlocks(\(json));"
                )
            }

            if let payload = try? JSONEncoder().encode(pendingCellOutputs),
               force || blocksChanged || payload != lastCellOutputsPayload,
               let json = String(data: payload, encoding: .utf8) {
                lastCellOutputsPayload = payload
                webView.evaluateJavaScript(
                    "window.authoring.updateCellOutputs(\(json));"
                )
            }

            if force || pendingActiveLine != lastHighlightedLine {
                lastHighlightedLine = pendingActiveLine
                webView.evaluateJavaScript(
                    "window.authoring.highlightLine(\(pendingActiveLine));"
                )
            }
        }

        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) {
            guard message.name == "authoring",
                  let body = message.body as? [String: Any],
                  let action = body["action"] as? String else {
                return
            }

            switch action {
            case "select":
                if let line = body["line"] as? Int {
                    parent.onSelectLine(line)
                }
            case "run":
                if let id = body["id"] as? String {
                    parent.onRunCell(id)
                }
            default:
                break
            }
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction
        ) async -> WKNavigationActionPolicy {
            guard navigationAction.navigationType == .linkActivated,
                  let url = navigationAction.request.url else {
                return .allow
            }
            NSWorkspace.shared.open(url)
            return .cancel
        }
    }
}
