import SwiftUI

/// A runtime-neutral console surface extracted from the earlier Cormorant and
/// LispKit experiments.
///
/// Engine adapters own sessions, evaluation, cancellation, and licensing. This
/// view owns only presentation and user actions.
public struct RuntimeConsoleView: View {
    public var title: String
    public var status: String
    @Binding public var input: String
    @Binding public var transcript: String
    public var canRun: Bool
    public var onRun: () -> Void
    public var onClear: () -> Void
    public var onReset: () -> Void

    public init(
        title: String,
        status: String,
        input: Binding<String>,
        transcript: Binding<String>,
        canRun: Bool,
        onRun: @escaping () -> Void,
        onClear: @escaping () -> Void,
        onReset: @escaping () -> Void
    ) {
        self.title = title
        self.status = status
        _input = input
        _transcript = transcript
        self.canRun = canRun
        self.onRun = onRun
        self.onClear = onClear
        self.onReset = onReset
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.title2.weight(.semibold))
                Spacer()
                Text(status)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                Text(transcript)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.secondary.opacity(0.35), lineWidth: 1)
            )

            HStack(alignment: .bottom, spacing: 10) {
                TextEditor(text: $input)
                    .font(.system(.body, design: .monospaced))
                    .frame(minHeight: 56, maxHeight: 90)
                    .padding(4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.secondary.opacity(0.45), lineWidth: 1)
                    )

                Button("Run", action: onRun)
                    .buttonStyle(.borderedProminent)
                    .disabled(!canRun)

                Button("Clear", action: onClear)
                    .buttonStyle(.bordered)

                Button("Reset", action: onReset)
                    .buttonStyle(.bordered)
            }
        }
        .padding(14)
    }
}

@MainActor
public final class ScratchPadModel: ObservableObject {
    public static let defaultText = """
    ;; DiffLang scratch pad
    ;; This editor is deliberately runtime-neutral.

    (define (square x)
      (* x x))

    ((compose square square) 3)
    """

    @Published public var text: String

    public init(text: String = ScratchPadModel.defaultText) {
        self.text = text
    }

    public var lineCount: Int {
        max(text.reduce(into: 1) { count, character in
            if character == "\n" {
                count += 1
            }
        }, 1)
    }

    public var characterCount: Int { text.count }

    public func clear() { text = "" }
    public func resetSample() { text = Self.defaultText }
}

public struct ScratchPadView: View {
    @StateObject private var model: ScratchPadModel

    public init(model: @autoclosure @escaping () -> ScratchPadModel = ScratchPadModel()) {
        _model = StateObject(wrappedValue: model())
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Scratch Editor")
                .font(.title2.bold())
                .frame(maxWidth: .infinity, alignment: .center)

            HStack(spacing: 10) {
                Button("Reset Sample") { model.resetSample() }
                    .buttonStyle(.borderedProminent)
                Button("Clear") { model.clear() }
                    .buttonStyle(.bordered)
                Spacer()
                Text("\(model.lineCount) lines")
                    .foregroundStyle(.secondary)
                Text("\(model.characterCount) chars")
                    .foregroundStyle(.secondary)
            }
            .font(.footnote)

            TextEditor(text: $model.text)
                .font(.system(.body, design: .monospaced))
                .padding(8)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.black.opacity(0.06))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.secondary.opacity(0.35), lineWidth: 1)
                )
        }
        .padding(14)
        .navigationTitle("Scratch Pad")
    }
}
