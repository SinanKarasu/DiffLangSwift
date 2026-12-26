import Foundation

public struct DiffLangParserEngine {
    public init() {}

    public func parse(source: String, sourcePath: String? = nil) -> ProgramUnit {
        let rawLines = source.components(separatedBy: .newlines)

        var modules: [ModuleDecl] = []
        var activeModule: ModuleDecl?
        var activeStatements: [Statement] = []
        var activeStatementLocations: [SourceLocation] = []

        for (index, rawLine) in rawLines.enumerated() {
            let lineNumber = index + 1
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)

            guard !line.isEmpty else {
                continue
            }

            if line.hasPrefix("//") {
                continue
            }

            if let header = parseModuleHeader(line: line, lineNumber: lineNumber) {
                if var existing = activeModule {
                    existing.body = activeStatements
                    existing.statementLocations = activeStatementLocations
                    modules.append(existing)
                }
                activeModule = header
                activeStatements = []
                activeStatementLocations = []
                continue
            }

            if line.lowercased().hasPrefix("end") {
                if var existing = activeModule {
                    existing.body = activeStatements
                    existing.statementLocations = activeStatementLocations
                    modules.append(existing)
                    activeModule = nil
                    activeStatements = []
                    activeStatementLocations = []
                }
                continue
            }

            activeStatements.append(parseStatement(line))
            activeStatementLocations.append(SourceLocation(line: lineNumber, column: 1))
        }

        if var existing = activeModule {
            existing.body = activeStatements
            existing.statementLocations = activeStatementLocations
            modules.append(existing)
        }

        if modules.isEmpty {
            let sourceStatements: [(statement: Statement, location: SourceLocation)] = rawLines
                .enumerated().compactMap { index, rawLine in
                let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !line.isEmpty, !line.hasPrefix("//") else { return nil }
                return (
                    statement: parseStatement(line),
                    location: SourceLocation(line: index + 1, column: 1)
                )
            }
            modules = [ModuleDecl(
                kind: .unknown,
                name: "anonymous",
                parameters: [],
                body: sourceStatements.map(\.statement),
                statementLocations: sourceStatements.map(\.location)
            )]
        }

        return ProgramUnit(modules: modules, sourcePath: sourcePath)
    }

    private func parseModuleHeader(line: String, lineNumber: Int) -> ModuleDecl? {
        let pattern = #"^(program|sub|function)\s+([A-Za-z_][A-Za-z0-9_$]*)(\((.*)\))?$"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }

        let range = NSRange(line.startIndex..<line.endIndex, in: line)
        guard let match = regex.firstMatch(in: line, options: [], range: range) else {
            return nil
        }

        let kindText = capture(match: match, in: line, group: 1).lowercased()
        let name = capture(match: match, in: line, group: 2)
        let paramText = capture(match: match, in: line, group: 4)
        let parameters = paramText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let kind: ModuleKind
        switch kindText {
        case "program":
            kind = .program
        case "sub":
            kind = .subroutine
        case "function":
            kind = .function
        default:
            kind = .unknown
        }

        return ModuleDecl(
            kind: kind,
            name: name,
            parameters: parameters,
            body: [],
            location: SourceLocation(line: lineNumber, column: 1)
        )
    }

    private func parseStatement(_ line: String) -> Statement {
        let lower = line.lowercased()

        for (keyword, mutability) in [
            ("let ", DiffLangBindingMutability.immutable),
            ("var ", DiffLangBindingMutability.mutable)
        ] where lower.hasPrefix(keyword) {
            let declaration = String(line.dropFirst(keyword.count))
            if let assignment = topLevelAssignment(
                in: declaration,
                operators: ["="]
            ) {
                let name = declaration[..<assignment.range.lowerBound]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                let value = declaration[assignment.range.upperBound...]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty, !value.isEmpty {
                    return .binding(
                        name: name,
                        mutability: mutability,
                        value: parseExpression(value)
                    )
                }
            }
            return .raw(line)
        }

        if lower.hasPrefix("print ") {
            let payload = String(line.dropFirst(6))
            let items = splitTopLevelCSV(payload).map(parseExpression)
            return .print(items: items)
        }

        if lower.hasPrefix("if "), let thenRange = lower.range(of: " then ") {
            let condStart = line.index(line.startIndex, offsetBy: 3)
            let conditionText = String(line[condStart..<thenRange.lowerBound])
            let thenTail = String(line[thenRange.upperBound...])

            if let elseRange = thenTail.range(of: " else ", options: [.caseInsensitive]) {
                let lhs = String(thenTail[..<elseRange.lowerBound])
                let rhs = String(thenTail[elseRange.upperBound...])
                return .ifThen(
                    condition: parseExpression(conditionText),
                    thenBody: [parseStatement(lhs)],
                    elseBody: [parseStatement(rhs)]
                )
            }

            return .ifThen(
                condition: parseExpression(conditionText),
                thenBody: [parseStatement(thenTail)],
                elseBody: []
            )
        }

        if lower.hasPrefix("for "),
           let loop = parseForHeader(line) {
            return .forLoop(
                variable: loop.variable,
                start: loop.start,
                end: loop.end,
                step: loop.step,
                body: []
            )
        }

        // Return becomes a first-class runtime control-flow node when the
        // provisional AST is expanded. Preserve it as raw source for now so a
        // function call in its expression is not mistaken for the statement.
        if lower == "return" || lower.hasPrefix("return ") {
            return .raw(line)
        }

        let assignmentOps = ["<<=", ">>=", "+=", "-=", "*=", "&=", "|=", "^=", "="]
        if let assignment = topLevelAssignment(in: line, operators: assignmentOps) {
            let target = line[..<assignment.range.lowerBound]
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let rhs = line[assignment.range.upperBound...]
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !target.isEmpty {
                return .assignment(
                    target: target,
                    op: assignment.operation,
                    value: parseExpression(rhs)
                )
            }
        }

        if let call = parseCall(line) {
            return .call(name: call.name, args: call.args)
        }

        return .raw(line)
    }

    private func parseExpression(_ text: String) -> Expression {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return .raw("")
        }

        if trimmed.first == "\"", trimmed.last == "\"", trimmed.count >= 2 {
            return .stringLiteral(String(trimmed.dropFirst().dropLast()))
        }

        if let number = Double(trimmed) {
            return .numberLiteral(number)
        }

        let lower = trimmed.lowercased()
        if lower == "true" {
            return .booleanLiteral(true)
        }
        if lower == "false" {
            return .booleanLiteral(false)
        }

        if let tensor = parseTensorLiteral(trimmed) {
            return .tensorLiteral(tensor)
        }

        if trimmed.range(of: #"^[A-Za-z_][A-Za-z0-9_$]*$"#, options: .regularExpression) != nil {
            return .identifier(trimmed)
        }

        if let call = parseCall(trimmed) {
            return .call(name: call.name, args: call.args)
        }

        return .raw(trimmed)
    }

    private func parseTensorLiteral(_ text: String) -> TensorLiteral? {
        // Accepts forms like: g^ij, T_ij, R^i_j
        let pattern = #"^([A-Za-z][A-Za-z0-9]*)([\^_][A-Za-z]+)+$"#
        guard text.range(of: pattern, options: .regularExpression) != nil else {
            return nil
        }

        var symbol = ""
        var indices: [TensorIndex] = []
        var mode: Variance = .covariant

        for ch in text {
            if ch == "^" {
                mode = .contravariant
                continue
            }
            if ch == "_" {
                mode = .covariant
                continue
            }
            if ch.isLetter {
                if symbol.isEmpty || !indices.isEmpty {
                    if symbol.isEmpty {
                        symbol.append(ch)
                    } else {
                        indices.append(TensorIndex(symbol: String(ch), variance: mode))
                    }
                } else {
                    symbol.append(ch)
                }
            }
        }

        guard !symbol.isEmpty, !indices.isEmpty else {
            return nil
        }

        return TensorLiteral(symbol: symbol, indices: indices)
    }

    private func parseCall(_ text: String) -> (name: String, args: [Expression])? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        if let open = trimmed.firstIndex(of: "("), trimmed.last == ")", open < trimmed.endIndex {
            let name = trimmed[..<open].trimmingCharacters(in: .whitespacesAndNewlines)
            let inside = trimmed[trimmed.index(after: open)..<trimmed.index(before: trimmed.endIndex)]
            if name.isEmpty {
                return nil
            }
            let args = splitTopLevelCSV(String(inside)).map(parseExpression)
            return (String(name), args)
        }

        // bare call fallback: identifier without assignment
        if trimmed.range(of: #"^[A-Za-z_][A-Za-z0-9_$]*$"#, options: .regularExpression) != nil {
            return (trimmed, [])
        }

        return nil
    }

    private func splitTopLevelCSV(_ text: String) -> [String] {
        var parts: [String] = []
        var current = ""
        var depth = 0

        for ch in text {
            if ch == "(" {
                depth += 1
                current.append(ch)
                continue
            }
            if ch == ")" {
                depth = max(0, depth - 1)
                current.append(ch)
                continue
            }
            if ch == ",", depth == 0 {
                parts.append(current.trimmingCharacters(in: .whitespacesAndNewlines))
                current = ""
                continue
            }
            current.append(ch)
        }

        if !current.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            parts.append(current.trimmingCharacters(in: .whitespacesAndNewlines))
        }

        return parts
    }

    private func topLevelAssignment(
        in line: String,
        operators: [String]
    ) -> (operation: String, range: Range<String.Index>)? {
        var depth = 0
        var quoted = false
        var escaped = false
        var index = line.startIndex

        while index < line.endIndex {
            let character = line[index]
            if quoted {
                if escaped {
                    escaped = false
                } else if character == "\\" {
                    escaped = true
                } else if character == "\"" {
                    quoted = false
                }
                index = line.index(after: index)
                continue
            }

            if character == "\"" {
                quoted = true
            } else if character == "(" || character == "[" || character == "{" {
                depth += 1
            } else if character == ")" || character == "]" || character == "}" {
                depth = max(0, depth - 1)
            } else if depth == 0 {
                for operation in operators where line[index...].hasPrefix(operation) {
                    let end = line.index(index, offsetBy: operation.count)
                    if operation == "=", isComparisonEquals(in: line, at: index, end: end) {
                        continue
                    }
                    return (operation, index ..< end)
                }
            }
            index = line.index(after: index)
        }
        return nil
    }

    private func isComparisonEquals(
        in line: String,
        at index: String.Index,
        end: String.Index
    ) -> Bool {
        if end < line.endIndex, line[end] == "=" { return true }
        guard index > line.startIndex else { return false }
        return ["=", "!", "<", ">"].contains(line[line.index(before: index)])
    }

    private func parseForHeader(_ line: String) -> (variable: String, start: Expression, end: Expression, step: Expression?)? {
        let pattern = #"^for\s+([A-Za-z_][A-Za-z0-9_$]*)\s*=\s*(.+?)\s+to\s+(.+?)(?:\s+step\s+(.+))?$"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }

        let nsRange = NSRange(line.startIndex..<line.endIndex, in: line)
        guard let match = regex.firstMatch(in: line, options: [], range: nsRange) else {
            return nil
        }

        let variable = capture(match: match, in: line, group: 1)
        let startText = capture(match: match, in: line, group: 2)
        let endText = capture(match: match, in: line, group: 3)
        let stepText = capture(match: match, in: line, group: 4)

        let stepExpr = stepText.isEmpty ? nil : parseExpression(stepText)

        return (
            variable: variable,
            start: parseExpression(startText),
            end: parseExpression(endText),
            step: stepExpr
        )
    }

    private func capture(match: NSTextCheckingResult, in source: String, group: Int) -> String {
        guard group < match.numberOfRanges else { return "" }
        let range = match.range(at: group)
        guard range.location != NSNotFound,
              let swiftRange = Range(range, in: source) else {
            return ""
        }
        return String(source[swiftRange]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
