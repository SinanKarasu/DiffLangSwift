import DiffLangAuthoringCore
import DiffLangAuthoringViews
import DiffLangSwiftCore
import DiffLangWorkbenchPlugin
import LanguageWorkbenchViews
import SwiftUI

/// A browsable home for experiments that exercise reusable DiffLang package
/// boundaries without making those experiments part of the semantic core.
public struct DiffLangExperimentCatalogView: View {
    private let cellEvaluators: [any CellEvaluator]

    private enum Experiment: String, CaseIterable, Identifiable {
        case languageWorkbench
        case geometryWorkbench
        case semanticGradient
        case authoring
        case scratchPad
        case runtimeAdapters

        var id: String { rawValue }

        var title: String {
            switch self {
            case .languageWorkbench: "DiffLang Workbench"
            case .geometryWorkbench: "Geometry Workbench"
            case .semanticGradient: "Typed Gradient"
            case .authoring: "Authoring Lab"
            case .scratchPad: "Scratch Pad"
            case .runtimeAdapters: "Runtime Adapters"
            }
        }

        var systemImage: String {
            switch self {
            case .languageWorkbench: "hammer"
            case .geometryWorkbench: "point.3.connected.trianglepath.dotted"
            case .semanticGradient: "function"
            case .authoring: "book.pages"
            case .scratchPad: "square.and.pencil"
            case .runtimeAdapters: "point.3.connected.trianglepath.dotted"
            }
        }
    }

    @State private var selection: Experiment? = .languageWorkbench

    public init(cellEvaluators: [any CellEvaluator] = []) {
        self.cellEvaluators = cellEvaluators
    }

    public var body: some View {
        NavigationSplitView {
            List(Experiment.allCases, selection: $selection) { experiment in
                Label(experiment.title, systemImage: experiment.systemImage)
                    .tag(experiment)
            }
            .navigationTitle("DiffLang")
            .navigationSplitViewColumnWidth(min: 190, ideal: 230)
        } detail: {
            switch selection {
            case .geometryWorkbench:
                GeometryWorkbenchView()
            case .languageWorkbench:
                LanguageWorkbenchView(model: LanguageWorkbenchModel(
                    plugin: DiffLangLanguagePlugin(),
                    source: DiffLangLanguagePlugin.sampleProgram,
                    sourceName: "Functions.dl"
                ))
            case .semanticGradient:
                SemanticGradientExperimentView()
            case .authoring:
                AuthoringWorkbenchView(evaluators: cellEvaluators)
            case .scratchPad:
                ScratchPadView()
            case .runtimeAdapters:
                RuntimeAdapterBoundaryView()
            case nil:
                ContentUnavailableView(
                    "Choose an Experiment",
                    systemImage: "sidebar.left"
                )
            }
        }
    }
}

/// Displays the first typed tensor-gradient expression carried by the semantic
/// package. It intentionally renders and type-checks the request without
/// selecting a numerical or automatic-differentiation backend.
public struct SemanticGradientExperimentView: View {
    private let renderedExpression: String
    private let inferredType: String
    private let diagnostic: String?

    public init() {
        let result: (renderedExpression: String, inferredType: String, diagnostic: String?)
        do {
            let expression = Self.leastSquaresGradient()
            let renderedExpression = try SemanticTreeWalker(
                pass: LaTeXRenderingPass()
            ).walk(expression)
            let inferredType = try SemanticTypeChecker(
                environment: Self.environment
            ).type(of: expression).description
            result = (renderedExpression, inferredType, nil)
        } catch {
            result = ("Unavailable", "Unavailable", error.localizedDescription)
        }
        renderedExpression = result.renderedExpression
        inferredType = result.inferredType
        diagnostic = result.diagnostic
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Label("Typed Tensor Gradient", systemImage: "function")
                    .font(.largeTitle.bold())

                Text(
                    "The semantic tree retains a gradient request. This view proves "
                    + "meaning, shape, and rendering before an execution backend is selected."
                )
                .foregroundStyle(.secondary)

                GroupBox("Mathematical request") {
                    Text("gradient(wrt: x) { mean(square(A * x - b)) }")
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                }

                GroupBox("LaTeX projection") {
                    Text(renderedExpression)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                }

                GroupBox("Inferred result type") {
                    Text(inferredType)
                        .font(.system(.title3, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                }

                if let diagnostic {
                    GroupBox("Diagnostic") {
                        Text(diagnostic)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                Text(
                    "Next boundary: lower this same node into differentiable "
                    + "MultilinearMath operations through a separate backend adapter."
                )
                .font(.callout)
                .foregroundStyle(.secondary)
            }
            .padding(28)
            .frame(maxWidth: 900, alignment: .leading)
        }
        .navigationTitle("Typed Gradient")
    }

    private static let float32 = ScalarDomain.real(precision: .binary32)

    private static let environment = SemanticTypeEnvironment(
        variables: [
            "A": .tensor(
                element: float32,
                shape: [.fixed(3), .fixed(2)]
            ),
            "x": .tensor(
                element: float32,
                shape: [.fixed(2)]
            ),
            "b": .tensor(
                element: float32,
                shape: [.fixed(3)]
            )
        ]
    )

    private static func leastSquaresGradient() -> SemanticNode {
        let prediction = SemanticNode.application(
            SemanticSymbols.tensorMultiply,
            .variable("A"),
            .variable("x")
        )
        let residual = SemanticNode.application(
            SemanticSymbols.arithmeticSubtract,
            prediction,
            .variable("b")
        )
        let squaredResidual = SemanticNode.application(
            SemanticSymbols.arithmeticPower,
            residual,
            .integer(2)
        )
        let loss = SemanticNode.application(
            SemanticSymbols.reductionMean,
            squaredResidual
        )
        return SemanticNode.application(
            SemanticSymbols.calculusGradient,
            .variable("x"),
            loss
        )
    }
}

private struct RuntimeAdapterBoundaryView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label("Runtime Adapter Boundary", systemImage: "point.3.connected.trianglepath.dotted")
                .font(.largeTitle.bold())

            Text(
                "The former DiffLangDev application mixed Cormorant, LispKit, Emmy, "
                + "macOS, CLI, and visionOS experiments. Its complete Git history is "
                + "preserved as a runtime laboratory."
            )

            Text(
                "The new LanguageWorkbench package owns a language-neutral plugin contract "
                + "and in-app SwiftUI editor, console, outline, diagnostics, event feed, and "
                + "variable inspector. DiffLang now supplies the first executable adapter."
            )

            Text(
                "Cormorant, LispKit, and other engines can provide independent "
                + "plugins without becoming dependencies of DiffLangSwiftCore or teaching "
                + "the editor their runtime semantics."
            )

            RuntimeConsolePreview()
        }
        .padding(28)
        .frame(maxWidth: 900, maxHeight: .infinity, alignment: .topLeading)
        .navigationTitle("Runtime Adapters")
    }
}

private struct RuntimeConsolePreview: View {
    @State private var input = "(+ 2 3)"
    @State private var transcript = "No runtime is attached.\n"

    var body: some View {
        RuntimeConsoleView(
            title: "Unattached Runtime",
            status: "Adapter required",
            input: $input,
            transcript: $transcript,
            canRun: false,
            onRun: {},
            onClear: { transcript = "" },
            onReset: {
                input = "(+ 2 3)"
                transcript = "No runtime is attached.\n"
            }
        )
        .frame(minHeight: 360)
    }
}
