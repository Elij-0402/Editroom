import Foundation
internal import TOMLKit

/// Edits only our delimited MCP block. Everything else, including upstream Editroom,
/// is preserved byte-for-byte. Ambiguous or manually edited blocks are never deleted.
public enum MCPConnectionConfiguration {
    public enum EditError: LocalizedError {
        case unsafe
        public var errorDescription: String? {
            "The Codex configuration could not be updated safely. Back it up, then review the zxq_cut MCP entry. Existing settings were not changed."
        }
    }
    private static let begin = "\n\n# BEGIN ZXQ CUT MANAGED MCP\n"
    private static let end = "# END ZXQ CUT MANAGED MCP\n"

    public static func isConnected(_ text: String) -> Bool {
        guard let config = try? TOMLTable(string: text) else { return false }
        return config["mcp_servers"]?.table?[ProductIdentity.mcpName]?.table != nil
    }

    public static func disconnect(_ text: String) throws -> String {
        do {
            let source = try TOMLTable(string: text)
            guard let first = text.range(of: begin) else {
                if source["mcp_servers"]?.table?[ProductIdentity.mcpName] != nil { throw EditError.unsafe }
                return text
            }
            guard let last = text.range(of: end, range: first.upperBound..<text.endIndex),
                  text.range(of: begin, range: first.upperBound..<text.endIndex) == nil,
                  text.range(of: end, range: last.upperBound..<text.endIndex) == nil,
                  source["mcp_servers"]?.table?[ProductIdentity.mcpName]?.table != nil else { throw EditError.unsafe }
            var remaining = text
            remaining.removeSubrange(first.lowerBound..<last.upperBound)
            let result = try TOMLTable(string: remaining)
            source["mcp_servers"]?.table?.remove(at: ProductIdentity.mcpName)
            // Empty parent tables carry no settings; normalize them for comparison.
            for table in [source, result] {
                if table["mcp_servers"]?.table?.isEmpty == true { table.remove(at: "mcp_servers") }
            }
            guard source.convert() == result.convert() else { throw EditError.unsafe }
            return remaining
        } catch { throw EditError.unsafe }
    }

    public static func connect(_ text: String, launcher: String) throws -> String {
        do {
            let base = try disconnect(text)
            let section = TOMLTable(["mcp_servers": TOMLTable([
                ProductIdentity.mcpName: TOMLTable([
                    "command": "/bin/sh", "args": TOMLArray([launcher]),
                    "startup_timeout_sec": 30, "tool_timeout_sec": 300,
                ]),
            ])]).convert()
            let updated = base + begin + section + (section.hasSuffix("\n") ? "" : "\n") + end
            _ = try TOMLTable(string: updated)
            guard try disconnect(updated) == base else { throw EditError.unsafe }
            return updated
        } catch { throw EditError.unsafe }
    }
}
