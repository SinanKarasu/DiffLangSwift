import Foundation

struct PreparedInlineMath {
    var markdown: String
    var expressions: [String]
}

enum InlineMathProcessing {
    private static let tokenPrefix = "DIFFLANGINLINEMATH"
    private static let tokenSuffix = "PLACEHOLDER"

    static func prepare(_ source: String) -> PreparedInlineMath {
        var markdown = ""
        var expressions: [String] = []
        var cursor = source.startIndex

        while cursor < source.endIndex {
            if source[cursor] == "`",
               let codeEnd = endOfCodeSpan(in: source, startingAt: cursor) {
                markdown += source[cursor..<codeEnd]
                cursor = codeEnd
                continue
            }

            if source[cursor...].hasPrefix(#"\("#),
               !isEscaped(source, at: cursor),
               let close = source.range(
                   of: #"\)"#,
                   range: source.index(cursor, offsetBy: 2)..<source.endIndex
               ) {
                let mathStart = source.index(cursor, offsetBy: 2)
                let math = String(source[mathStart..<close.lowerBound])
                appendPlaceholder(
                    for: math,
                    to: &markdown,
                    expressions: &expressions
                )
                cursor = close.upperBound
                continue
            }

            if source[cursor] == "$",
               !isEscaped(source, at: cursor),
               isInlineDollar(in: source, at: cursor),
               let close = closingDollar(in: source, after: cursor) {
                let mathStart = source.index(after: cursor)
                let math = String(source[mathStart..<close])
                appendPlaceholder(
                    for: math,
                    to: &markdown,
                    expressions: &expressions
                )
                cursor = source.index(after: close)
                continue
            }

            markdown.append(source[cursor])
            cursor = source.index(after: cursor)
        }

        return PreparedInlineMath(
            markdown: markdown,
            expressions: expressions
        )
    }

    static func substitute(
        in source: String,
        expressions: [String],
        renderText: (String) -> String,
        renderMath: (String) -> String
    ) -> String {
        var output = ""
        var text = ""
        var cursor = source.startIndex

        func flushText() {
            guard !text.isEmpty else {
                return
            }
            output += renderText(text)
            text = ""
        }

        while cursor < source.endIndex {
            guard source[cursor...].hasPrefix(tokenPrefix),
                  let suffix = source.range(
                      of: tokenSuffix,
                      range: source.index(
                          cursor,
                          offsetBy: tokenPrefix.count
                      )..<source.endIndex
                  ) else {
                text.append(source[cursor])
                cursor = source.index(after: cursor)
                continue
            }

            let numberStart = source.index(
                cursor,
                offsetBy: tokenPrefix.count
            )
            guard let index = Int(source[numberStart..<suffix.lowerBound]),
                  expressions.indices.contains(index) else {
                text.append(source[cursor])
                cursor = source.index(after: cursor)
                continue
            }

            flushText()
            output += renderMath(expressions[index])
            cursor = suffix.upperBound
        }

        flushText()
        return output
    }

    private static func appendPlaceholder(
        for expression: String,
        to output: inout String,
        expressions: inout [String]
    ) {
        let index = expressions.count
        expressions.append(expression)
        output += "\(tokenPrefix)\(index)\(tokenSuffix)"
    }

    private static func isInlineDollar(
        in source: String,
        at index: String.Index
    ) -> Bool {
        let next = source.index(after: index)
        guard next < source.endIndex,
              source[next] != "$",
              !source[next].isWhitespace else {
            return false
        }
        return true
    }

    private static func closingDollar(
        in source: String,
        after opening: String.Index
    ) -> String.Index? {
        var cursor = source.index(after: opening)
        while cursor < source.endIndex {
            if source[cursor] == "$",
               !isEscaped(source, at: cursor) {
                let previous = source.index(before: cursor)
                let next = source.index(after: cursor)
                let followedByDigit = next < source.endIndex
                    && source[next].isNumber
                if source[previous] != "$",
                   !source[previous].isWhitespace,
                   !followedByDigit {
                    return cursor
                }
            }
            cursor = source.index(after: cursor)
        }
        return nil
    }

    private static func endOfCodeSpan(
        in source: String,
        startingAt opening: String.Index
    ) -> String.Index? {
        var delimiterEnd = opening
        while delimiterEnd < source.endIndex,
              source[delimiterEnd] == "`" {
            delimiterEnd = source.index(after: delimiterEnd)
        }
        let delimiter = source[opening..<delimiterEnd]
        guard let close = source.range(
            of: delimiter,
            range: delimiterEnd..<source.endIndex
        ) else {
            return nil
        }
        return close.upperBound
    }

    private static func isEscaped(
        _ source: String,
        at index: String.Index
    ) -> Bool {
        var slashCount = 0
        var cursor = index
        while cursor > source.startIndex {
            let previous = source.index(before: cursor)
            guard source[previous] == "\\" else {
                break
            }
            slashCount += 1
            cursor = previous
        }
        return slashCount % 2 == 1
    }
}
