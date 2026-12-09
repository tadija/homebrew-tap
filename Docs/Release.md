# Release maintenance

The [release updater](../.github/workflows/update-formulae.yml) runs daily at 04:00 CET
(03:00 UTC; 05:00 CEST during summer) and can be
started manually in Actions. It uses Python's standard library to inspect the latest
stable releases in both upstream repositories, require all four platform archives,
and verify their downloads against published `SHA256SUMS` and GitHub asset digests
when present. It updates formula version, URL, and checksum fields, and the README's
latest release numbers and links in the same PR. It refuses downgrades
and opens or refreshes one PR on `automation/release-binaries`. It does not merge
or publish changes. A failed/incomplete release leaves the formulae unchanged.

SwiftAgent archives use the `swag` prefix; BSA archives use `bsa`.

## Repository setup

Enable Actions and **Settings → Actions → General → Workflow permissions → Allow
GitHub Actions to create and approve pull requests**. The workflow requests
`contents: write` and `pull-requests: write` and uses the built-in `GITHUB_TOKEN`;
no additional secret or service is required. GitHub may require a maintainer to
approve CI runs on token-created PRs. See [GitHub's workflow trigger documentation](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow).
Scheduled workflows run from the default branch and can be disabled by GitHub
after prolonged repository inactivity.

## Updating locally

Run the same updater locally (GitHub CLI authentication is optional, but avoids
anonymous API rate limits):

```sh
GH_TOKEN="$(gh auth token)" python3 Scripts/update-formulae.py
python3 -m unittest discover -s Scripts -p 'test_*.py'
```

## Reviewing and verifying updates

Review release notes, platform support, minimum OS versions, and runtime dependency
reports before merging update PRs; these requirements are deliberately not changed
automatically. Formula CI installs and tests both products on macOS ARM64 and
Linux ARM64 and x86-64, and checks that no Swift compiler dependency is declared.

```sh
brew ruby Scripts/check-platforms.rb
brew style tadija/tap
brew audit --strict tadija/tap/bsa tadija/tap/swift-agent
brew install tadija/tap/bsa tadija/tap/swift-agent
brew test tadija/tap/bsa
brew test tadija/tap/swift-agent
brew ruby Scripts/check-linkage.rb
brew upgrade tadija/tap/bsa tadija/tap/swift-agent
```

The linkage check uses Homebrew's checker with the same checks as
`brew linkage --test`. On Linux, it permits only the upstream binaries' documented
system `libcurl.so.4` dependency, which Homebrew normally flags as unwanted.
Missing libraries (including libcurl), other unwanted system libraries, undeclared
dependencies, and version conflicts still fail. macOS has no exceptions.

Formula tests check version/help, configuration initialization, bundled missions,
and refusal to self-update without changing the executable. An already-current
`brew upgrade` should leave the selected versions unchanged. When testing a real
version transition, start from the previous installed release and check the new
version and `brew --prefix` symlinks after upgrading.

Add future products as independent formulae in `Formula/`.

See [supported platforms and runtime requirements](Platforms.md).
