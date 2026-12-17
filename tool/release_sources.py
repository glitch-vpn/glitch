"""Archive a release's corresponding source: the app, the plugin and the core, each at its tag, the core with its
Go modules vendored.

    python3 -I tool/release_sources.py v<version> <output folder>

Prints the tags and commits as JSON, which tool/release_files.dart puts into the release's description. Why the
release carries it: docs/map/release.md, «Corresponding source».
"""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tarfile
from tempfile import TemporaryDirectory


TAG_PATTERN = r"v[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.]+)?"
REPOSITORY_ROOT = "https://github.com/glitch-vpn"
APP = "glitch"
PLUGIN = "glitch_vpn_core_plugin"
CORE = "libglitchcore"


def git_output(repository, *arguments):
    return subprocess.check_output(
        ["git", *arguments], cwd=repository, encoding="utf-8"
    ).strip()


def pinned_value(document, key, pattern):
    match = re.search(
        rf"(?m)^[ \t]*{key}:[ \t]*(['\"]?)({pattern})\1[ \t]*(?:#.*)?$",
        document,
    )
    if match is None:
        raise ValueError(f"Expected a pinned {key} in the tagged source")
    return match[2]


def plugin_pin(document):
    block = re.search(
        r"(?m)^  glitch_vpn_core:[ \t]*\n((?: {4,}[^\n]*(?:\n|$))+)", document
    )
    if block is None:
        raise ValueError("Expected glitch_vpn_core in the tagged dependency file")
    return block[1]


def fetch_tag(staging, repository, tag):
    checkout = staging / repository
    subprocess.run(["git", "init", "--bare", "--quiet", checkout], check=True)
    subprocess.run(
        ["git", "fetch", "--quiet", "--no-tags", "--depth=1",
         f"{REPOSITORY_ROOT}/{repository}.git", f"refs/tags/{tag}"],
        cwd=checkout, check=True,
    )
    return checkout, git_output(checkout, "rev-parse", "FETCH_HEAD^{commit}")


def vendor_modules(core):
    go_module = (core / "go.mod").read_text(encoding="utf-8")
    version = re.search(r"(?m)^go ([0-9]+\.[0-9]+\.[0-9]+)$", go_module)
    if version is None:
        raise ValueError("Expected a Go toolchain version in the tagged go.mod")
    subprocess.run(
        ["go", "mod", "vendor"],
        cwd=core, check=True, stdout=sys.stderr,
        env={
            **os.environ,
            "GOENV": "off",
            "GOFLAGS": "",
            "GONOPROXY": "",
            "GONOSUMDB": "",
            "GOPRIVATE": "",
            "GOPROXY": "https://proxy.golang.org",
            "GOSUMDB": "sum.golang.org",
            "GOTOOLCHAIN": f"go{version[1]}",
            "GOWORK": "off",
        },
    )


def write_readme(staging, sources):
    readme = staging / "README"
    lines = ["Glitch corresponding source", ""]
    for repository, description in (
        (APP, "VPN client. See glitch/README.md and glitch/.github/workflows/release.yml."),
        (PLUGIN, "Flutter plugin. See glitch_vpn_core_plugin/README.md."),
        (CORE, "Native core. See libglitchcore/README.md, Makefile and Dockerfile."),
    ):
        source = sources[repository]
        lines += [f"{repository}/  {source['tag']}  {source['commit']}", f"  {description}"]
    lines += [
        "",
        "For an offline core build, use the platform's go build command in the Makefile",
        "with GOFLAGS=-mod=vendor and GOPROXY=off. Use the Go version in go.mod and",
        "the Dart SDK include path as shown in the Dockerfile.",
        "",
        "For a local combined build, override glitch_vpn_core in glitch/pubspec_overrides.yaml",
        "with the path ../glitch_vpn_core_plugin. Set LIBGLITCHCORE_LOCAL to the core's FFI",
        "output as shown in the plugin's android/build.gradle and windows/CMakeLists.txt.",
    ]
    readme.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    return readme


def build_archive(tag, output):
    app_repository = Path(__file__).resolve().parent.parent
    app_ref = "HEAD" if tag == "HEAD" else f"refs/tags/{tag}"
    app_commit = git_output(app_repository, "rev-parse", "--verify", f"{app_ref}^{{commit}}")
    manifest = git_output(app_repository, "show", f"{app_commit}:pubspec.yaml")
    lockfile = git_output(app_repository, "show", f"{app_commit}:pubspec.lock")
    plugin_tag = pinned_value(plugin_pin(manifest), "ref", TAG_PATTERN)
    locked_commit = pinned_value(plugin_pin(lockfile), "resolved-ref", r"[0-9a-f]{40}")
    version = (
        pinned_value(manifest, "version", r"[0-9]+\.[0-9]+\.[0-9]+(?:\+[0-9]+)?").split("+")[0]
        if tag == "HEAD" else tag[1:]
    )
    archive_path = output / f"Glitch-{version}-sources.tar.gz"

    output.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory() as staging_directory, TemporaryDirectory(dir=output) as archive_staging:
        staging = Path(staging_directory)
        plugin_repository, plugin_commit = fetch_tag(staging, PLUGIN, plugin_tag)
        if plugin_commit != locked_commit:
            raise ValueError(f"Plugin tag {plugin_tag} resolves to {plugin_commit}, expected {locked_commit}")
        plugin_manifest = git_output(plugin_repository, "show", f"{plugin_commit}:pubspec.yaml")
        core_tag = pinned_value(plugin_manifest, "libglitchcore_version", TAG_PATTERN)
        core_repository, core_commit = fetch_tag(staging, CORE, core_tag)

        sources = {}
        exports = []
        for name, checkout, source_tag, commit in (
            (APP, app_repository, tag, app_commit),
            (PLUGIN, plugin_repository, plugin_tag, plugin_commit),
            (CORE, core_repository, core_tag, core_commit),
        ):
            sources[name] = {"tag": source_tag, "commit": commit}
            export = staging / f"{name}.tar"
            subprocess.run(
                ["git", "archive", "--format=tar", f"--prefix={name}/", f"--output={export}", commit],
                cwd=checkout, check=True,
            )
            exports.append(export)

        extracted = staging / "source"
        with tarfile.open(exports[-1]) as core_export:
            core_export.extractall(extracted, filter="data")
        vendor_modules(extracted / CORE)

        partial_archive = Path(archive_staging) / archive_path.name
        with tarfile.open(partial_archive, "w:gz", compresslevel=6) as archive:
            archive.add(write_readme(staging, sources), arcname="README")
            for export in exports:
                with tarfile.open(export) as source:
                    for member in source:
                        archive.addfile(member, source.extractfile(member) if member.isfile() else None)
            archive.add(extracted / CORE / "vendor", arcname=f"{CORE}/vendor")
        partial_archive.replace(archive_path)

    print(f"{archive_path}: {archive_path.stat().st_size:,} bytes", file=sys.stderr)
    print(json.dumps(sources))


def main():
    parser = argparse.ArgumentParser(description="Archive a Glitch release's corresponding source")
    parser.add_argument("tag", help="App release tag, or HEAD for a local rehearsal")
    parser.add_argument("output", type=Path, help="Folder for the source archive")
    arguments = parser.parse_args()
    if arguments.tag != "HEAD" and re.fullmatch(TAG_PATTERN, arguments.tag) is None:
        parser.error("expected a tag such as v1.2.3 or HEAD for a rehearsal")
    try:
        build_archive(arguments.tag, arguments.output)
    except (OSError, ValueError, subprocess.CalledProcessError, tarfile.TarError) as error:
        parser.exit(1, f"Cannot archive release sources: {error}\n")


if __name__ == "__main__":
    main()
