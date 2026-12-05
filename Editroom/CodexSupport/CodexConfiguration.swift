import Foundation
internal import TOMLKit

/// Imports only inference settings. Personal MCP servers, hooks, shell permissions and instructions
/// must not become part of a video-editing run. Credentials never go into command-line arguments.
public struct CodexConfiguration {
    public struct Model {
        public let id: String
        public let name: String
        public let efforts: [String]
        public let defaultEffort: String
    }

    enum ConfigurationError: LocalizedError {
        case invalid(String)
        var errorDescription: String? {
            switch self { case .invalid(let message): return message }
        }
    }

    public let home: URL
    public let providerID: String
    public let providerName: String
    public let model: String
    public let effort: String
    public let models: [Model]
    private let inference: String

    public static var defaultHome: URL {
        if let path = ProcessInfo.processInfo.environment["CODEX_HOME"], !path.isEmpty {
            return URL(fileURLWithPath: (path as NSString).expandingTildeInPath, isDirectory: true)
        }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex", isDirectory: true)
    }

    public init(home: URL = Self.defaultHome) throws {
        self.home = home
        let source: TOMLTable
        do { source = try TOMLTable(string: String(contentsOf: home.appendingPathComponent("config.toml"), encoding: .utf8)) }
        catch { throw ConfigurationError.invalid("Could not read Codex config.toml. Select a Codex provider in CC Switch, then refresh.") }
        // Do not silently run a different provider than the one a selected profile would use.
        if source["profile"]?.string != nil {
            throw ConfigurationError.invalid("Codex profiles are not supported here yet. Select the provider in the base config.toml using CC Switch.")
        }
        guard let id = source["model_provider"]?.string, id != "openai",
              let provider = source["model_providers"]?.table?[id]?.table,
              let selectedModel = source["model"]?.string, !selectedModel.isEmpty else {
            throw ConfigurationError.invalid("Select a custom Codex provider and model in CC Switch first, or use Official account mode.")
        }
        guard let endpoint = provider["base_url"]?.string, let url = URL(string: endpoint),
              ["http", "https"].contains(url.scheme ?? ""), url.host != nil else {
            throw ConfigurationError.invalid("The selected Codex provider needs a valid HTTP(S) base_url.")
        }
        guard (provider["wire_api"]?.string ?? "responses") == "responses" else {
            throw ConfigurationError.invalid("This Codex integration requires a Responses-compatible provider.")
        }
        guard provider["requires_openai_auth"]?.bool != true else {
            throw ConfigurationError.invalid("This provider requires official OpenAI authentication. Configure API-key authentication in CC Switch, or use Official account mode.")
        }
        providerID = id
        providerName = provider["name"]?.string ?? id
        model = selectedModel
        effort = source["model_reasoning_effort"]?.string ?? ""
        let output = TOMLTable()
        for key in ["model", "model_provider", "model_reasoning_effort", "model_reasoning_summary",
                    "model_verbosity", "model_context_window", "model_auto_compact_token_limit",
                    "model_supports_reasoning_summaries"] {
            if let value = source[key] { output[key] = value }
        }
        // Explicit API authentication for custom providers; never start a browser login.
        provider["requires_openai_auth"] = false
        output["model_providers"] = TOMLTable([id: provider])
        output["cli_auth_credentials_store"] = "file"
        output["approval_policy"] = "never"
        output["sandbox_mode"] = "read-only"
        output["web_search"] = "disabled"
        output["features"] = TOMLTable(["shell_tool": false])

        var entries: [[String: Any]] = []
        let catalogPath = source["model_catalog_json"]?.string
        let catalog: URL
        if let catalogPath {
            let expanded = (catalogPath as NSString).expandingTildeInPath
            catalog = expanded.hasPrefix("/") ? URL(fileURLWithPath: expanded) : home.appendingPathComponent(expanded)
            // Keep the user's catalog (including capabilities) available in the isolated run.
            output["model_catalog_json"] = catalog.path
        } else {
            catalog = home.appendingPathComponent("models_cache.json")
        }
        if let data = try? Data(contentsOf: catalog),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            entries = json["models"] as? [[String: Any]] ?? []
        }
        var seen = Set<String>()
        var choices = entries.compactMap { entry -> Model? in
            guard let slug = entry["slug"] as? String, !slug.isEmpty, seen.insert(slug).inserted else { return nil }
            let levels = (entry["supported_reasoning_levels"] as? [[String: Any]])?
                .compactMap { $0["effort"] as? String }.filter { $0 != "ultra" } ?? []
            let preferred = entry["default_reasoning_level"] as? String ?? ""
            return Model(id: slug, name: entry["display_name"] as? String ?? slug, efforts: levels,
                         defaultEffort: levels.contains(preferred) ? preferred : levels.first ?? "")
        }
        if !seen.contains(selectedModel) {
            let selectedEffort = source["model_reasoning_effort"]?.string ?? ""
            choices.insert(Model(id: selectedModel, name: selectedModel,
                                 efforts: selectedEffort.isEmpty ? [] : [selectedEffort], defaultEffort: selectedEffort), at: 0)
        }
        models = choices
        inference = output.convert()
    }

    /// A private, temporary Codex home. It is removed when the process finishes or fails to start.
    public func prepare(model: String, effort: String, endpoint: String,
                 environment: [String: String] = ProcessInfo.processInfo.environment) throws -> CodexRun {
        let config = try TOMLTable(string: inference)
        config["model"] = model
        if effort.isEmpty { config.remove(at: "model_reasoning_effort") }
        else { config["model_reasoning_effort"] = effort }
        config["mcp_servers"] = TOMLTable([ProductIdentity.mcpName: TOMLTable([
            "url": endpoint, "startup_timeout_sec": 30, "tool_timeout_sec": 300,
        ])])
        if let key = config["model_providers"]?.table?[providerID]?.table?["env_key"]?.string,
           environment[key]?.isEmpty != false {
            throw ConfigurationError.invalid("The provider's API-key environment variable is unavailable to ZXQ Cut. Configure the credential in CC Switch or launch ZXQ Cut with that variable set.")
        }
        let runHome = FileManager.default.temporaryDirectory.appendingPathComponent("zxq-cut-codex-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: runHome, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        let run = CodexRun(home: runHome)
        do {
            try Self.writePrivate(Data(config.convert().utf8), to: runHome.appendingPathComponent("config.toml"))
            // Only API-key auth is copied; official account tokens never go to a custom endpoint.
            if let data = try? Data(contentsOf: home.appendingPathComponent("auth.json")),
               let auth = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let key = auth["OPENAI_API_KEY"] as? String, !key.isEmpty {
                let filtered = try JSONSerialization.data(withJSONObject: ["OPENAI_API_KEY": key])
                try Self.writePrivate(filtered, to: runHome.appendingPathComponent("auth.json"))
            }
            return run
        } catch {
            run.cleanUp()
            throw ConfigurationError.invalid("Could not prepare the private Codex configuration.")
        }
    }

    private static func writePrivate(_ data: Data, to url: URL) throws {
        guard FileManager.default.createFile(atPath: url.path, contents: data, attributes: [.posixPermissions: 0o600]) else {
            throw ConfigurationError.invalid("Could not write the private Codex configuration.")
        }
    }
}

public final class CodexRun {
    public let home: URL
    init(home: URL) { self.home = home }
    public func cleanUp() { try? FileManager.default.removeItem(at: home) }
    deinit { cleanUp() }
}
