import Foundation

public enum GeometrySourceImport {
    /// A fresh manuscript, never an in-place conversion of a .dlgeo file.
    /// Choose a fence longer than any backtick run in the supplied source.
    public static func manuscript(from source: String) -> String {
        var longest = 0
        var current = 0
        for character in source {
            current = character == "`" ? current + 1 : 0
            longest = max(longest, current)
        }
        let fence = String(repeating: "`", count: max(3, longest + 1))
        return "# Imported DiffLang program\n\n\(fence)difflang\n\(source)\(source.hasSuffix("\n") ? "" : "\n")\(fence)\n"
    }
}
