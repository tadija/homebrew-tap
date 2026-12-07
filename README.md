# tadija/tap

Official precompiled binaries for macOS and Linux on ARM64 and x86-64.
No Swift compiler is required.

| Formula | Project | Latest release |
| --- | --- | --- |
| `bsa` | [Boy Scout Agent](https://github.com/tadija/boy-scout-agent) — autonomous codebase improvement agent | [0.4.0](https://github.com/tadija/boy-scout-agent/releases/tag/0.4.0) |
| `swift-agent` | [SwiftAgent](https://github.com/tadija/swift-agent) — framework and CLI for autonomous workspace agents | [0.3.0](https://github.com/tadija/swift-agent/releases/tag/0.3.0) |

## Installation

```sh
brew tap tadija/tap
```

If Homebrew requires trust, trust the whole tap (including future packages):

```sh
brew trust tadija/tap
```

Or trust only the tool you want to install:

```sh
brew trust --formula tadija/tap/bsa
# or
brew trust --formula tadija/tap/swift-agent
```

Install either or both tools:

```sh
brew install bsa
brew install swift-agent
```

The `swift-agent` formula installs the `swag` command. The `bsa` formula installs
the `bsa` command.

Both tools need an authenticated agent CLI or an Ollama server. Homebrew installs
Git; see [supported platforms and runtime requirements](Docs/Platforms.md) for OS
requirements and Linux libraries.

## Updates

```sh
brew update
brew upgrade bsa swift-agent
```

Homebrew manages upgrades; self-update is disabled for Homebrew installations.

For automated release PRs, repository setup, and verification, see
[release maintenance](Docs/Release.md).
