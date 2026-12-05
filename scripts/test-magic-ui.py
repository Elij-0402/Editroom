#!/usr/bin/env python3
"""Build real app views with a test-only entry point; never edit the product checkout."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

from distribution import source_fingerprint

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build" / "magic-ui-acceptance"
SOURCE = BUILD / "source"
RESULTS = ROOT / "build" / "acceptance" / "magic-ui"


def copy_source(relative):
    source = ROOT / relative
    destination = SOURCE / relative
    if source.is_dir():
        for child in source.iterdir():
            if child.name not in {"xcuserdata", ".DS_Store"}:
                copy_source(child.relative_to(ROOT))
    elif not destination.exists() or source.read_bytes() != destination.read_bytes():
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, destination)


def run(command, log, **kwargs):
    print("Running:", command[0], flush=True)
    with log.open("w") as output:
        result = subprocess.run(command, stdout=output, stderr=subprocess.STDOUT, **kwargs)
    if result.returncode:
        print(log.read_text(errors="replace")[-18000:], file=sys.stderr)
        raise SystemExit(result.returncode)


def main():
    if not os.environ.get("DEVELOPER_DIR") and Path("/Applications/Xcode.app/Contents/Developer").exists():
        os.environ["DEVELOPER_DIR"] = "/Applications/Xcode.app/Contents/Developer"
    RESULTS.mkdir(parents=True, exist_ok=True)
    run(["swift", str(ROOT / "scripts/make-brand.swift"), str(ROOT), "--demo-only"],
        RESULTS / "demo-media.log", cwd=ROOT, timeout=120)
    for stale in [RESULTS / "results.json", RESULTS / "tests.log", *RESULTS.glob("*.png")]:
        stale.unlink(missing_ok=True)
    for relative in ["Editroom", "Editroom.xcodeproj", "Vendor", "Info.plist", "Package.swift", "Package.resolved", "Licenses"]:
        copy_source(Path(relative))
    harness = ROOT / "Tests" / "MagicUIAcceptance" / "Acceptance.swift"
    shutil.copy2(harness, SOURCE / "Editroom" / "App" / "MagicUIAcceptance.swift")
    entry = SOURCE / "Editroom" / "App" / "EditroomApp.swift"
    source = entry.read_text()
    marker = "        MCPBridge.runIfRequested()"
    if source.count(marker) != 1:
        raise SystemExit("Cannot locate the app entry point for the isolated UI acceptance build")
    entry.write_text(source.replace(marker,
        '        if CommandLine.arguments.contains("--magic-ui-acceptance") { MagicUIAcceptance.run() }\n' + marker))

    manifest = {
        "revision": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
        "source_fingerprint": source_fingerprint(ROOT),
        "product_sources": {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
                            for p in sorted((ROOT / "Editroom").rglob("*.swift"))},
        "entry_point": "A test call is injected only into the build copy, before app startup.",
    }
    (RESULTS / "source-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    # Match the shipping configuration. Debug compilation of the existing, very large
    # async engine self-test can exhaust memory in Xcode 27's coroutine lowering.
    run(["xcodebuild", "-project", str(SOURCE / "Editroom.xcodeproj"), "-scheme", "Editroom",
         "-configuration", "Release", "-destination", "generic/platform=macOS",
         "-derivedDataPath", str(BUILD / "derived"), "-jobs", "2", "ARCHS=arm64",
         "ONLY_ACTIVE_ARCH=YES", "CODE_SIGNING_ALLOWED=NO",
         "PRODUCT_BUNDLE_IDENTIFIER=io.github.elij0402.EditroomRelay.UIAcceptance", "build"],
        RESULTS / "build.log", cwd=ROOT, timeout=1200)
    executable = BUILD / "derived/Build/Products/Release/ZXQ Cut.app/Contents/MacOS/ZXQ Cut"
    environment = os.environ.copy()
    environment["EDITROOM_UI_ACCEPTANCE_DIR"] = str(RESULTS)
    # Use Codex's supported configuration override for this child process only.
    # No user config, credentials, global environment or real CLI is changed.
    environment["CODEX_HOME"] = str(RESULTS / "fixtures" / ".codex")
    environment["ZXQ_BRAND_MEDIA"] = str(ROOT / "build/brand-media")
    run([str(executable), "--magic-ui-acceptance", "--open"], RESULTS / "tests.log",
        cwd=ROOT, env=environment, timeout=120)
    print((RESULTS / "tests.log").read_text())
    print("Acceptance evidence:", RESULTS)


if __name__ == "__main__":
    main()
