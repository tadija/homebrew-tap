#!/usr/bin/env python3
"""Update existing release URLs/checksums only after verifying all four archives."""
import hashlib
import json
import os
from pathlib import Path
import re
import urllib.request

PROJECTS = {
    "aelab": ("aelab", "aelab"),
    "bsa": ("boy-scout-agent", "bsa"),
    "swift-agent": ("swift-agent", "swag"),
}
PLATFORMS = ("macos-arm64", "macos-x86_64", "linux-arm64", "linux-x86_64")
ROOT = Path(__file__).resolve().parents[1]


def fetch(url, api=False):
    headers = {"User-Agent": "tadija-homebrew-tap"}
    if api and os.environ.get("GH_TOKEN"):
        headers["Authorization"] = "Bearer " + os.environ["GH_TOKEN"]
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=120) as response:
        return response.read()


def update(name, repository, archive_name):
    release = json.loads(fetch(f"https://api.github.com/repos/tadija/{repository}/releases/latest", api=True))
    version = release["tag_name"]
    if release["draft"] or release["prerelease"] or not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise ValueError(f"Unsupported release: {version}")
    path = ROOT / "Formula" / f"{name}.rb"
    original = path.read_text()
    current = re.search(r'/releases/download/(\d+\.\d+\.\d+)/', original).group(1)
    if tuple(map(int, version.split('.'))) < tuple(map(int, current.split('.'))):
        raise ValueError(f"Refusing downgrade: {name} {current} -> {version}")
    assets = {asset["name"]: asset for asset in release["assets"]}
    base = f"https://github.com/tadija/{repository}/releases/download/{version}/"
    def asset_url(filename):
        url = assets[filename]["browser_download_url"]
        if url != base + filename:
            raise ValueError(f"Unexpected asset URL: {url}")
        return url
    manifest = {}
    for line in fetch(asset_url("SHA256SUMS")).decode().splitlines():
        digest, filename = line.split()
        filename = filename.lstrip('*')
        if filename in manifest or not re.fullmatch(r"[0-9a-f]{64}", digest):
            raise ValueError("Invalid or duplicate checksum")
        manifest[filename] = digest
    updated = original
    for platform in PLATFORMS:
        filename = f"{archive_name}-{version}-{platform}.tar.gz"
        url = asset_url(filename)  # Missing platforms/checksums fail closed.
        digest = manifest[filename]
        actual = hashlib.sha256(fetch(url)).hexdigest()
        if actual != digest or assets[filename].get("digest") not in (None, "sha256:" + digest):
            raise ValueError(f"Checksum mismatch: {filename}")
        pattern = (r'url "https://github.com/tadija/' + re.escape(repository)
                   + r'/releases/download/[^/]+/' + r"[^/]+"
                   + r'-[^/]+-' + re.escape(platform) + r'\.tar\.gz"\n      sha256 "[0-9a-f]{64}"')
        updated, count = re.subn(pattern, f'url "{url}"\n      sha256 "{digest}"', updated)
        if count != 1:
            raise ValueError(f"Expected one formula entry for {name}/{platform}")
    return path, updated


def update_readme(updates):
    path = ROOT / "README.md"
    updated = path.read_text()
    for formula_path, content in updates:
        name = formula_path.stem
        repository, _ = PROJECTS[name]
        version = re.search(r'/releases/download/(\d+\.\d+\.\d+)/', content).group(1)
        link = f"[{version}](https://github.com/tadija/{repository}/releases/tag/{version})"
        pattern = r'^(\| `' + re.escape(name) + r'` \| [^\n|]+ \| )[^\n|]* \|$'
        updated, count = re.subn(pattern, lambda match: match[1] + link + " |", updated, flags=re.MULTILINE)
        if count != 1:
            raise ValueError(f"Expected one README release entry for {name}")
    return path, updated


def main():
    # Validate all releases and README entries before writing any files.
    updates = [update(name, repository, archive_name) for name, (repository, archive_name) in PROJECTS.items()]
    releases = []
    for path, content in updates:
        if path.read_text() != content:
            version = re.search(r'/releases/download/(\d+\.\d+\.\d+)/', content).group(1)
            releases.append(f"- {path.stem} | {version}")
    updates.append(update_readme(updates))
    for path, content in updates:
        if path.read_text() != content:
            path.write_text(content)
            print(f"Updated {path.name}")
        else:
            print(f"Verified {path.name}: already current")
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a") as output:
            output.write("releases<<RELEASES\n" + "\n".join(releases) + "\nRELEASES\n")


if __name__ == "__main__":
    main()
