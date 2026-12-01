# tadija/tap

Homebrew formulae for macOS (Ventura or later) and Linux.

## Formulae

| Formula | Project |
| --- | --- |
| `bsa` | [Boy Scout Agent](https://github.com/tadija/boy-scout-agent) — autonomous codebase improvement agent |
| `swift-agent` | [SwiftAgent](https://github.com/tadija/swift-agent) — framework and CLI for autonomous workspace agents |

## Installation

```sh
brew tap tadija/tap
```

If Homebrew requires trust, trust all current and future packages in this tap:

```sh
brew trust tadija/tap
```

Or trust only the formulae you want to install:

```sh
brew trust --formula tadija/tap/bsa
brew trust --formula tadija/tap/swift-agent
```

Install any of the available formulae:

```sh
brew install bsa
brew install swift-agent
```

Homebrew installs build dependencies. SwiftAgent and BSA require a separately
configured agent CLI or Ollama; see their project documentation.

## Updates

```sh
brew update
brew upgrade bsa swift-agent
```

Self-update is disabled for Homebrew installations.

## Maintenance

Update the formula's stable source URL and SHA-256 (`shasum -a 256`). Review
upstream requirements and preserve dependency lockfiles. Validate locally and
require macOS/Linux CI to pass before merging:

```sh
brew style tadija/tap
brew audit --strict tadija/tap/bsa tadija/tap/swift-agent
brew reinstall --build-from-source tadija/tap/bsa tadija/tap/swift-agent
brew test tadija/tap/bsa
brew test tadija/tap/swift-agent
brew linkage --test tadija/tap/bsa tadija/tap/swift-agent
```

Add future products as independent formulae in `Formula/`.
