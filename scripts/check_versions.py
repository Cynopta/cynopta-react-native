#!/usr/bin/env python3
"""Checks that the README and CHANGELOG name the plugin version in package.json, and that the README names the iOS SDK
that cynopta-react-native.podspec pins. Warns when a newer Android or iOS SDK is released.

Run it locally with `python3 scripts/check_versions.py`. CI runs it on every push, pull request and tag.
"""

CONFIG = {
    # The version of this repository, and where it is set.
    "version_source": ("package.json", r"\"version\": \"{V}\""),
    # Each pattern must match at least `min` times, and every match must carry the version above.
    "files": {
        "README.md": [
            {"pattern": r"cynopta-react-native\.git#v{V}", "what": "the install line", "min": 2},
        ],
        "CHANGELOG.md": [
            {"pattern": r"\A## {V}", "what": "the newest CHANGELOG entry"},
        ],
    },
    # The native SDKs: files that name them must agree with the pin, and a newer release only warns.
    "dependencies": [
        {
            "name": "Cynopta Android SDK",
            "source": ("android/build.gradle", r"com\.github\.Cynopta:android-sdk-dist:{V}"),
            "latest_from": "https://github.com/Cynopta/android-sdk-dist",
        },
        {
            "name": "Cynopta iOS SDK",
            "source": ("cynopta-react-native.podspec", r"cynopta_ios_sdk_version = \"{V}\""),
            "latest_from": "https://github.com/Cynopta/ios-sdk-dist",
            "files": {
                "README.md": [{"pattern": r"Cynopta iOS SDK {V}, from", "what": "the iOS SDK line"}],
            },
        },
    ],
}

# ---------------------------------------------------------------------------------------------------------------------
# The check itself is the same in every Cynopta SDK repository; only CONFIG above changes.
# ---------------------------------------------------------------------------------------------------------------------

import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERSION_RE = r"\d+\.\d+\.\d+"
errors = []
warnings = []


def read(path):
    try:
        with open(os.path.join(ROOT, path), encoding="utf-8") as f:
            return f.read()
    except OSError as error:
        errors.append(f"{path}: cannot read it ({error.strerror}).")
        return ""


def parse(version):
    return tuple(int(part) for part in version.split("."))


def line_of(text, index):
    return text.count("\n", 0, index) + 1


def check_refs(path, refs, expected, label):
    """Every match of each pattern must carry `expected`, and each pattern must match at least `min` times."""
    text = read(path)
    for ref in refs:
        pattern = ref["pattern"].replace("{V}", f"({VERSION_RE})")
        matches = list(re.finditer(pattern, text))
        if len(matches) < ref.get("min", 1):
            errors.append(f"{path}: expected at least {ref.get('min', 1)} match(es) of /{ref['pattern']}/ "
                          f"({ref['what']}), found {len(matches)}. Update the pattern in scripts/check_versions.py "
                          f"if the text changed on purpose.")
        for match in matches:
            if match.group(1) != expected:
                errors.append(f"{path}:{line_of(text, match.start())}: {ref['what']} says {match.group(1)}, "
                              f"but {label} is {expected}.")


def newest_tag():
    try:
        out = subprocess.run(["git", "tag", "--list"], cwd=ROOT, capture_output=True, text=True, check=True).stdout
    except (OSError, subprocess.CalledProcessError):
        return None
    tags = [t.strip() for t in out.splitlines() if re.fullmatch(r"v?" + VERSION_RE, t.strip())]
    return max(tags, key=lambda t: parse(t.lstrip("v"))) if tags else None


def remote_newest_tag(url):
    try:
        out = subprocess.run(["git", "ls-remote", "--tags", "--refs", url], capture_output=True, text=True,
                             check=True, timeout=60).stdout
    except (OSError, subprocess.SubprocessError):
        return None
    tags = [line.split("refs/tags/")[1] for line in out.splitlines() if "refs/tags/" in line]
    tags = [t for t in tags if re.fullmatch(r"v?" + VERSION_RE, t)]
    return max(tags, key=lambda t: parse(t.lstrip("v"))).lstrip("v") if tags else None


def main():
    source_path, source_pattern = CONFIG["version_source"]
    found = re.search(source_pattern.replace("{V}", f"({VERSION_RE})"), read(source_path))
    if not found:
        print(f"::error::Cannot find the version in {source_path}.")
        return 1
    version = found.group(1)
    print(f"Version from {source_path}: {version}")

    for path, refs in CONFIG["files"].items():
        check_refs(path, refs, version, f"the version in {source_path}")

    for dep in CONFIG.get("dependencies", []):
        dep_found = re.search(dep["source"][1].replace("{V}", f"({VERSION_RE})"), read(dep["source"][0]))
        if not dep_found:
            errors.append(f"{dep['source'][0]}: cannot find the {dep['name']} version.")
            continue
        dep_version = dep_found.group(1)
        print(f"{dep['name']} version from {dep['source'][0]}: {dep_version}")
        for path, refs in dep.get("files", {}).items():
            check_refs(path, refs, dep_version, f"the {dep['name']} version in {dep['source'][0]}")
        latest = remote_newest_tag(dep["latest_from"])
        if latest and parse(dep_version) < parse(latest):
            warnings.append(f"{dep['name']} {dep_version} is used, but {latest} is released in {dep['latest_from']}.")

    # A pushed tag must name the version in the files. Elsewhere, the files must not be behind the newest tag:
    # that means a release was tagged on a branch that never came back to the default branch.
    ref = os.environ.get("GITHUB_REF", "")
    if ref.startswith("refs/tags/"):
        tag = ref[len("refs/tags/"):]
        if tag.lstrip("v") != version:
            errors.append(f"Tag {tag} does not match the version {version} in {source_path}.")
    else:
        tag = newest_tag()
        if tag is None:
            warnings.append("No release tags found; fetch tags (actions/checkout with fetch-depth: 0) to compare.")
        elif parse(version) < parse(tag.lstrip("v")):
            errors.append(f"{source_path} says {version}, but the newest release tag is {tag}. Merge that release "
                          f"into this branch, or release a newer version from it.")

    for warning in warnings:
        print(f"::warning::{warning}")
    for error in errors:
        print(f"::error::{error}")
    if errors:
        print(f"{len(errors)} version problem(s) found.")
        return 1
    print("All version references match.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
