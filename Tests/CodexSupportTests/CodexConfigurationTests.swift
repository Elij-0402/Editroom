import Foundation
import XCTest
import TOMLKit
@testable import CodexSupport

final class CodexConfigurationTests: XCTestCase {
    private var home: URL!
    override func setUpWithError() throws {
        home = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try FileManager.default.removeItem(at: home) }

    private func write(_ value: String, _ name: String = "config.toml") throws {
        try value.write(to: home.appendingPathComponent(name), atomically: true, encoding: .utf8)
    }
    private var config: String {
        """
        model = 'test-model'
        model_provider = 'relay.with.dots'
        model_reasoning_effort = 'high'
        model_catalog_json = 'catalog.json'
        approval_policy = 'never'
        sandbox_mode = 'danger-full-access'
        developer_instructions = 'do not import these instructions'
        [model_providers.'relay.with.dots']
        name = 'Test Relay'
        base_url = 'https://example.invalid/v1'
        wire_api = 'responses'
        requires_openai_auth = false
        experimental_bearer_token = 'fixture-secret'
        [model_providers.unselected]
        name = 'Do not import'
        base_url = 'https://other.invalid'
        [mcp_servers.unrelated]
        command = 'do-not-run'
        [hooks]
        command = 'do-not-run'
        """
    }

    func testImportsCCSwitchCatalogAndPreservesConfiguredModel() throws {
        try write(config)
        try write(#"{"models":[{"slug":"other-model","display_name":"Other","supported_reasoning_levels":[{"effort":"low"},{"effort":"high"}],"default_reasoning_level":"high"},{"slug":"other-model"}]}"#, "catalog.json")
        let c = try CodexConfiguration(home: home)
        XCTAssertEqual(c.providerName, "Test Relay")
        XCTAssertEqual(c.models.map(\.id), ["test-model", "other-model"])
        XCTAssertEqual(c.models[1].efforts, ["low", "high"])
        XCTAssertEqual(c.models[1].defaultEffort, "high")
    }

    func testRunKeepsOnlySelectedProviderAndEditroomTools() throws {
        try write(config)
        try write(#"{"OPENAI_API_KEY":"fixture-key","tokens":{"access_token":"never-copy"}}"#, "auth.json")
        let before = try Data(contentsOf: home.appendingPathComponent("config.toml"))
        let c = try CodexConfiguration(home: home)
        let run = try c.prepare(model: "other-model", effort: "", endpoint: "http://127.0.0.1:1234/mcp?draft=fixture")
        let runHome = run.home
        let generated = try TOMLTable(string: String(contentsOf: runHome.appendingPathComponent("config.toml"), encoding: .utf8))
        XCTAssertEqual(generated["model"]?.string, "other-model")
        XCTAssertNil(generated["model_reasoning_effort"])
        XCTAssertEqual(generated["sandbox_mode"]?.string, "read-only")
        XCTAssertEqual(generated["features"]?.table?["shell_tool"]?.bool, false)
        XCTAssertEqual(generated["web_search"]?.string, "disabled")
        XCTAssertEqual(generated["model_providers"]?.table?.count, 1)
        XCTAssertEqual(generated["model_providers"]?.table?["relay.with.dots"]?.table?["experimental_bearer_token"]?.string, "fixture-secret")
        XCTAssertEqual(generated["mcp_servers"]?.table?.count, 1)
        XCTAssertEqual(generated["mcp_servers"]?.table?[ProductIdentity.mcpName]?.table?["url"]?.string, "http://127.0.0.1:1234/mcp?draft=fixture")
        XCTAssertNil(generated["hooks"])
        XCTAssertNil(generated["developer_instructions"])
        XCTAssertEqual(generated["model_catalog_json"]?.string, home.appendingPathComponent("catalog.json").path)
        let auth = try JSONSerialization.jsonObject(with: Data(contentsOf: runHome.appendingPathComponent("auth.json"))) as! [String: Any]
        XCTAssertEqual(auth.count, 1)
        XCTAssertEqual(auth["OPENAI_API_KEY"] as? String, "fixture-key")
        for (path, permission) in [(runHome, 0o700), (runHome.appendingPathComponent("config.toml"), 0o600), (runHome.appendingPathComponent("auth.json"), 0o600)] {
            let attrs = try FileManager.default.attributesOfItem(atPath: path.path)
            XCTAssertEqual((attrs[.posixPermissions] as? NSNumber)?.intValue, permission)
        }
        XCTAssertEqual(try Data(contentsOf: home.appendingPathComponent("config.toml")), before)
        run.cleanUp()
        XCTAssertFalse(FileManager.default.fileExists(atPath: runHome.path))
    }

    func testProviderSwitchIsReadFresh() throws {
        try write(config)
        XCTAssertEqual(try CodexConfiguration(home: home).providerName, "Test Relay")
        try write(config.replacingOccurrences(of: "Test Relay", with: "New Relay").replacingOccurrences(of: "test-model", with: "new-model"))
        let c = try CodexConfiguration(home: home)
        XCTAssertEqual(c.providerName, "New Relay")
        XCTAssertEqual(c.model, "new-model")
    }

    func testInvalidConfigDoesNotExposeSecretsInError() throws {
        try write("experimental_bearer_token = fixture-secret-invalid")
        XCTAssertThrowsError(try CodexConfiguration(home: home)) { error in
            XCTAssertFalse(error.localizedDescription.contains("fixture-secret"))
        }
    }

    func testOfficialAuthAndUnsupportedProtocolsAreNotSilentlyAccepted() throws {
        for invalid in [config.replacingOccurrences(of: "requires_openai_auth = false", with: "requires_openai_auth = true"),
                        config.replacingOccurrences(of: "wire_api = 'responses'", with: "wire_api = 'chat'"),
                        "profile = 'work'\n" + config] {
            try write(invalid)
            XCTAssertThrowsError(try CodexConfiguration(home: home))
        }
    }

    func testMissingEnvironmentCredentialFailsBeforeLaunching() throws {
        try write(config.replacingOccurrences(of: "experimental_bearer_token = 'fixture-secret'", with: "env_key = 'EDITROOM_TEST_KEY'"))
        let c = try CodexConfiguration(home: home)
        XCTAssertThrowsError(try c.prepare(model: c.model, effort: c.effort, endpoint: "http://localhost/mcp", environment: [:]))
        let run = try c.prepare(model: c.model, effort: c.effort, endpoint: "http://localhost/mcp", environment: ["EDITROOM_TEST_KEY": "fixture"])
        run.cleanUp()
    }
}
