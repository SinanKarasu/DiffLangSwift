import AppKit
import DiffLangAuthoringViews
import DiffLangExperimentalViews
import DiffLangJuliaAdapter
import DiffLangReferenceAdapter
import DiffLangSymEngineAdapter
import SwiftUI

@main
struct DiffLangWorkbenchApp: App {
    @NSApplicationDelegateAdaptor(WorkbenchAppDelegate.self)
    private var appDelegate

    var body: some Scene {
        WindowGroup("DiffLang Workbench") {
            DiffLangExperimentCatalogView(
                cellEvaluators: [
                    GeometryProgramCellEvaluator(symbolics: SymEngineDifferentiator()),
                    DiffLangCellEvaluator(language: "difflang-legacy"),
                    GeometricCellEvaluator(),
                    JuliaCellEvaluator()
                ]
            )
        }
        .defaultSize(width: 1_360, height: 860)
        .commands {
            AuthoringWorkbenchCommands()
        }
    }
}

private final class WorkbenchAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }
}
