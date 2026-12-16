# Supported platforms

| OS | Architectures | Runtime requirements |
| --- | --- | --- |
| macOS | ARM64, x86-64 | Sequoia (15) or later; system Swift runtime |
| Linux | ARM64, x86-64 | Ubuntu 24.04 or compatible glibc 2.39+ system; libcurl.so.4, libstdc++.so.6, CA certificates |

Other architectures, older macOS, and musl Linux (such as Alpine) are unsupported.
Linux installation rejects glibc versions below the supported baseline. Install the
Linux runtime libraries using your distribution's package manager, for example:

```sh
sudo apt-get install libcurl4t64 libstdc++6 ca-certificates
```

Linux archives bundle the Swift runtime, but are not fully static. macOS uses the
system runtime and frameworks, with compatibility libraries bundled where needed.
Published `.dependencies.txt` assets list each archive's library dependencies.
Homebrew selects the matching archive and verifies its published SHA-256 checksum.

See each project's documentation for configuration and optional external tools,
[installation instructions](../README.md#installation) for setup, and
[release maintenance](Release.md) for verification and updates.
