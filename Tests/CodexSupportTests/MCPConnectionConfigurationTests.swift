import XCTest
@testable import CodexSupport
import TOMLKit

final class MCPConnectionConfigurationTests: XCTestCase {
    func testConnectDisconnectPreservesUpstreamAndProviderBytes() throws {
        let original = """
        # My settings, including quoted upstream keys
        model = "example"
        [mcp_servers."editroom"]
        command = "/Applications/Editroom.app/Contents/MacOS/Editroom"
        [mcp_servers."editroom".env]
        KEEP = "yes"
        [model_providers.local]
        base_url = "https://example.invalid/v1"
        """
        let connected = try MCPConnectionConfiguration.connect(original, launcher: "/tmp/ZXQ Cut/'quoted'/launcher")
        XCTAssertTrue(connected.hasPrefix(original))
        let parsed = try TOMLTable(string: connected)
        XCTAssertEqual(parsed["mcp_servers"]?.table?["editroom"]?.table?["env"]?.table?["KEEP"]?.string, "yes")
        XCTAssertEqual(parsed["mcp_servers"]?.table?[ProductIdentity.mcpName]?.table?["args"]?.array?.first?.string,
                       "/tmp/ZXQ Cut/'quoted'/launcher")
        XCTAssertEqual(try MCPConnectionConfiguration.disconnect(connected), original)
        XCTAssertEqual(try MCPConnectionConfiguration.disconnect(original), original)
    }

    func testRepeatedConnectIsIdempotentAndHandlesNoTrailingNewline() throws {
        for original in ["", "model = \"x\"", "model = \"x\"\n", "model = \"x\"\r\n"] {
            let once = try MCPConnectionConfiguration.connect(original, launcher: "/tmp/first")
            XCTAssertEqual(try MCPConnectionConfiguration.connect(once, launcher: "/tmp/first"), once)
            let moved = try MCPConnectionConfiguration.connect(once, launcher: "/tmp/moved")
            XCTAssertEqual(try MCPConnectionConfiguration.disconnect(moved), original)
        }
    }

    func testManualCollisionAndMalformedConfigurationAreRefused() {
        for text in ["[mcp_servers.zxq_cut]\ncommand = 'mine'", "not valid TOML = ["] {
            XCTAssertThrowsError(try MCPConnectionConfiguration.connect(text, launcher: "/tmp/launcher"))
            XCTAssertThrowsError(try MCPConnectionConfiguration.disconnect(text))
        }
    }

    func testUnrelatedSettingsInsertedIntoManagedBlockCannotBeRemoved() throws {
        let connected = try MCPConnectionConfiguration.connect("model = 'x'", launcher: "/tmp/launcher")
        let edited = connected.replacingOccurrences(of: "# END ZXQ CUT MANAGED MCP", with: "[mcp_servers.editroom]\ncommand = 'upstream'\n# END ZXQ CUT MANAGED MCP")
        XCTAssertThrowsError(try MCPConnectionConfiguration.disconnect(edited))
    }

    func testMarkersInsideMultilineStringCannotDeleteUserContent() throws {
        let connected = try MCPConnectionConfiguration.connect("", launcher: "/tmp/launcher")
        let text = "notes = '''" + connected + "'''\n[mcp_servers.zxq_cut]\ncommand = 'manual'\n"
        XCTAssertThrowsError(try MCPConnectionConfiguration.disconnect(text))
    }
}
