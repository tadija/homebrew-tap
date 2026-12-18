# tadija/tap

Official precompiled binaries for macOS and Linux on ARM64 and x86-64.
No Swift compiler is required.

| Formula | Project | Latest release |
| --- | --- | --- |
| `aelab` | [aelab](https://github.com/tadija/aelab) — self-hosted lab playground | [0.2.1](https://github.com/tadija/aelab/releases/tag/0.2.1) |
| `bsa` | [Boy Scout Agent](https://github.com/tadija/boy-scout-agent) — autonomous codebase improvement agent | [0.4.6](https://github.com/tadija/boy-scout-agent/releases/tag/0.4.6) |
| `swift-agent` | [SwiftAgent](https://github.com/tadija/swift-agent) — framework and CLI for autonomous workspace agents | [0.4.2](https://github.com/tadija/swift-agent/releases/tag/0.4.2) |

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
brew trust --formula tadija/tap/aelab
# or
brew trust --formula tadija/tap/bsa
# or
brew trust --formula tadija/tap/swift-agent
```

Install the tools you need:

```sh
brew install aelab
brew install bsa
brew install swift-agent
```

The `aelab` and `bsa` formulae install matching commands. The `swift-agent` formula
installs the `swag` command.

Run `aelab server`, then open <http://localhost:2108>. First start asks for an admin
password. See [aelab installation](https://github.com/tadija/aelab/blob/main/Docs/Installation.md)
for background services and configuration.

`bsa` and `swag` need an authenticated agent CLI or an Ollama server. Homebrew
installs Git; see [supported platforms and runtime requirements](Docs/Platforms.md)
for OS requirements and Linux libraries.

## Updates

```sh
brew update
brew upgrade aelab bsa swift-agent
```

Homebrew manages upgrades; agent self-update is disabled for Homebrew installations.
Restart aelab after upgrading, repeating your custom settings when applicable.

For automated release PRs, repository setup, and verification, see
[release maintenance](Docs/Release.md).
