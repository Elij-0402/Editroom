import AppKit
import SwiftUI
import CodexSupport

/// Compiled only into scripts/test-magic-ui.py's isolated app copy.
/// Exercises the real presentation adapter, MagicAgent and native SwiftUI views.
@MainActor
enum MagicUIAcceptance {
    private static var checks: [String] = []
    private static var snapshots: [[String: Any]] = []
    private struct Failure: Error { let message: String }

    private static func check(_ condition: @autoclosure () -> Bool, _ name: String) throws {
        guard condition() else { throw Failure(message: name) }
        checks.append(name)
        print("PASS \(name)")
    }

    static func run() -> Never {
        do {
            _ = NSApplication.shared
            guard let path = ProcessInfo.processInfo.environment["EDITROOM_UI_ACCEPTANCE_DIR"],
                  let domain = Bundle.main.bundleIdentifier, domain.hasSuffix(".UIAcceptance") else {
                throw Failure(message: "Acceptance must run in its own bundle and output directory")
            }
            let output = URL(fileURLWithPath: path)
            let fixture = output.appendingPathComponent("fixtures")
            let codex = fixture.appendingPathComponent(".codex")
            let configFile = codex.appendingPathComponent("config.toml")
            let fm = FileManager.default
            try check(CodexConfiguration.defaultHome.standardizedFileURL.path == codex.standardizedFileURL.path,
                      "Configuration is isolated from the user's Codex settings")
            try fm.createDirectory(at: codex, withIntermediateDirectories: true)
            try fm.createDirectory(at: fixture.appendingPathComponent(".local/bin"), withIntermediateDirectories: true)
            for command in ["codex", "claude"] {
                let file = fixture.appendingPathComponent(".local/bin/\(command)")
                try "#!/bin/sh\nexit 97\n".write(to: file, atomically: true, encoding: .utf8)
                try fm.setAttributes([.posixPermissions: 0o700], ofItemAtPath: file.path)
            }
            try #"{"mcpServers":{"editroom":{}}}"#.write(to: fixture.appendingPathComponent(".claude.json"), atomically: true, encoding: .utf8)
            let defaults = UserDefaults.standard
            defaults.removePersistentDomain(forName: domain)
            defer { defaults.removePersistentDomain(forName: domain) }
            AgentConnect.shared.home = fixture
            AgentConnect.shared.openInClaude = false

            func writeConfig(name: String = "OmniAi", model: String = "gpt-6-astra", effort: String = "medium") throws {
                let config = """
                model = "\(model)"
                model_provider = "fixture"
                model_reasoning_effort = "\(effort)"
                [model_providers.fixture]
                name = "\(name)"
                base_url = "https://example.invalid/v1"
                wire_api = "responses"
                requires_openai_auth = false
                [mcp_servers.editroom]
                command = "/usr/bin/false"
                """
                try config.write(to: configFile, atomically: true, encoding: .utf8)
            }
            try writeConfig()
            try #"{"models":[{"slug":"gpt-6-astra","display_name":"gpt-6-astra","supported_reasoning_levels":[{"effort":"medium"},{"effort":"high"}],"default_reasoning_level":"medium"},{"slug":"fixture-second","display_name":"Second model","supported_reasoning_levels":[{"effort":"low"},{"effort":"high"}],"default_reasoning_level":"low"}]}"#
                .write(to: codex.appendingPathComponent("models_cache.json"), atomically: true, encoding: .utf8)
            let originalConfig = try Data(contentsOf: configFile)
            AgentConnect.shared.refresh()

            // Previously saved preferences must reopen the same backend without migration.
            for (tab, mode, expected) in [("chatgpt", true, MagicPanelTab.ccSwitch),
                                          ("chatgpt", false, .codex), ("claude", true, .claude),
                                          ("claude", false, .claude), ("local", true, .local), ("local", false, .local)] {
                defaults.set(tab, forKey: "magicTab")
                defaults.set(mode, forKey: "magicUseCodexConfiguration")
                try check(MagicPanelTab(agent: MagicAgent()) == expected, "Restore \(tab), provider mode \(mode)")
            }
            let ai = MagicAgent()
            ai.refreshCodexConfiguration()
            ai.prompt = "Keep this draft and @playhead while switching tabs"
            MagicPanelTab.ccSwitch.select(on: ai)
            ai.setModel("fixture-second", effort: "high", for: .chatgpt)
            try check(ai.tab == .chatgpt && ai.useCodexConfiguration, "CC Switch retains the Codex backend")
            try check(ai.connected(.chatgpt) && ai.runnable(.chatgpt), "Provider configuration uses the existing readiness path")
            MagicPanelTab.codex.select(on: ai)
            let officialModel = ai.models(for: .chatgpt).first!.id
            let officialEffort = ai.models(for: .chatgpt).first!.efforts.first ?? ""
            ai.setModel(officialModel, effort: officialEffort, for: .chatgpt)
            try check(ai.tab == .chatgpt && !ai.useCodexConfiguration, "Codex selects the existing official-account mode")
            MagicPanelTab.ccSwitch.select(on: ai)
            try check(ai.model(for: .chatgpt) == "fixture-second" && ai.effort(for: .chatgpt) == "high",
                      "Custom model and effort survive an official-account round trip")
            MagicPanelTab.codex.select(on: ai)
            try check(ai.model(for: .chatgpt) == officialModel && ai.effort(for: .chatgpt) == officialEffort,
                      "Official model and effort remain separate from custom-provider preferences")
            for mode in [false, true] {
                ai.useCodexConfiguration = mode
                MagicPanelTab.claude.select(on: ai)
                try check(ai.tab == .claude && ai.useCodexConfiguration == mode, "Claude preserves Codex mode \(mode)")
                MagicPanelTab.local.select(on: ai)
                try check(ai.tab == .local && ai.useCodexConfiguration == mode, "Local preserves Codex mode \(mode)")
                try check(ai.choice == nil, "Local stays on the local execution route (mode \(mode))")
            }
            try check(ai.prompt == "Keep this draft and @playhead while switching tabs", "Switching routes preserves prompt and mentions")
            try check(!ai.running, "Navigating never starts an AI run")
            let configAfterNavigation = try Data(contentsOf: configFile)
            try check(configAfterNavigation == originalConfig, "Navigation leaves provider configuration unchanged")

            // The old segmented picker was disabled during a run; both new routes honor that lock.
            try check(!MagicPanelTab.codex.canSelect(useCodexConfiguration: true, running: true), "Running provider mode cannot switch to official")
            try check(!MagicPanelTab.ccSwitch.canSelect(useCodexConfiguration: false, running: true), "Running official mode cannot switch to provider")
            try check(MagicPanelTab.codex.canSelect(useCodexConfiguration: false, running: true)
                      && MagicPanelTab.ccSwitch.canSelect(useCodexConfiguration: true, running: true),
                      "The current Codex route remains available during a run")
            for mode in [false, true] {
                for tab in MagicPanelTab.allCases {
                    try check(tab.canSelect(useCodexConfiguration: mode, running: false), "Idle permits \(tab.rawValue), provider mode \(mode)")
                }
                try check(MagicPanelTab.claude.canSelect(useCodexConfiguration: mode, running: true)
                          && MagicPanelTab.local.canSelect(useCodexConfiguration: mode, running: true),
                          "Running preserves existing Claude/Local navigation (\(mode))")
            }
            MagicPanelTab.ccSwitch.select(on: ai)
            let reloaded = MagicAgent()
            try check(MagicPanelTab(agent: reloaded) == .ccSwitch, "CC Switch selection persists using existing preference keys")
            try check(defaults.string(forKey: "magicTab") == "chatgpt", "No new execution/history tab identifier is stored")

            let editor = EditorModel(slot: "magic-ui-acceptance", background: true)
            ai.prompt = ""
            ai.setModel("gpt-6-astra", effort: "medium", for: .chatgpt)
            for theme in [AppTheme.dark, .grey, .amber, .light] {
                try snapshot("ccswitch-\(theme.rawValue)", theme: theme, model: editor, ai: ai, output: output)
            }
            for tab in [MagicPanelTab.codex, .claude, .local] {
                tab.select(on: ai)
                try snapshot(tab.rawValue.lowercased(), model: editor, ai: ai, output: output)
            }
            MagicPanelTab.ccSwitch.select(on: ai)
            try writeConfig(name: "OmniAi International Production Provider With A Very Long Display Name",
                            model: "an-unusually-long-custom-model-name-to-check-layout")
            ai.refreshCodexConfiguration()
            try check(ai.codexConfiguration?.providerName.contains("International") == true, "Refresh reads the newly selected provider")
            try snapshot("long-provider-and-model", model: editor, ai: ai, output: output)
            try writeConfig(model: "no-effort-model", effort: "")
            ai.refreshCodexConfiguration()
            ai.setModel("no-effort-model", effort: "", for: .chatgpt)
            try check(ai.effort(for: .chatgpt).isEmpty, "Models without effort keep the existing empty-effort behavior")
            try snapshot("no-effort", model: editor, ai: ai, output: output)
            try "not valid TOML = [".write(to: configFile, atomically: true, encoding: .utf8)
            ai.refreshCodexConfiguration()
            try check(ai.codexConfigurationError != nil && !ai.connected(.chatgpt), "Invalid provider stays blocked by existing validation")
            try snapshot("invalid-config", model: editor, ai: ai, output: output)
            MagicPanelTab.codex.select(on: ai)
            try check(!ai.useCodexConfiguration, "Official entry remains selectable when custom configuration is invalid")
            try writeConfig()
            MagicPanelTab.ccSwitch.select(on: ai)
            ai.refreshCodexConfiguration()
            ai.prompt = Array(repeating: "Keep @playhead and the selected clips. Preserve the original edit.", count: 12).joined(separator: "\n")
            try snapshot("long-prompt", model: editor, ai: ai, output: output)
            try check(!ai.running, "Acceptance never submits an AI request")
            let result: [String: Any] = ["passed": true, "checks": checks, "snapshots": snapshots]
            try JSONSerialization.data(withJSONObject: result, options: [.prettyPrinted, .sortedKeys])
                .write(to: output.appendingPathComponent("results.json"))
            defaults.removePersistentDomain(forName: domain)
            print("PASS \(checks.count) assertions; \(snapshots.count) native snapshots")
            exit(0)
        } catch {
            print("FAIL \(error)")
            exit(1)
        }
    }

    private static func snapshot(_ name: String, theme: AppTheme = .dark, model: EditorModel,
                                 ai: MagicAgent, output: URL) throws {
        Theme.current = theme
        NSApp.appearance = NSAppearance(named: theme.isLight ? .aqua : .darkAqua)
        let view = MagicPopover(model: model, ai: ai, close: {})
            .environment(\.colorScheme, theme.isLight ? .light : .dark)
        let host = NSHostingView(rootView: view)
        host.frame = NSRect(origin: .zero, size: host.fittingSize)
        host.layoutSubtreeIfNeeded()
        // Let SwiftUI's text-height measurement settle before checking long prompts.
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        let size = host.fittingSize
        host.frame = NSRect(origin: .zero, size: size)
        host.layoutSubtreeIfNeeded()
        try check(abs(size.width - 420) < 1 && size.height > 70 && size.height < 650,
                  "\(name) fits the 420-point popover (\(size.width) × \(size.height))")
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { throw Failure(message: "No bitmap for \(name)") }
        host.cacheDisplay(in: host.bounds, to: bitmap)
        guard let png = bitmap.representation(using: .png, properties: [:]) else { throw Failure(message: "No PNG for \(name)") }
        try png.write(to: output.appendingPathComponent("\(name).png"))
        snapshots.append(["name": name, "width": size.width, "height": size.height, "file": "\(name).png"])
    }
}
