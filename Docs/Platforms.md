# Supported platforms

| OS | Architectures | Runtime requirements |
| --- | --- | --- |
| macOS | ARM64, x86-64 | Ventura (13) or later; system Swift runtime |
| Linux | ARM64, x86-64 | Ubuntu 24.04 or compatible glibc 2.39+ system; libcurl.so.4, libstdc++.so.6, CA certificates |

Other architectures, older macOS, and musl Linux (such as Alpine) are unsupported.
Linux installation rejects glibc versions below the supported baseline. Install the
Linux runtime libraries using your distribution's package manager, for example:

```sh
sudo apt-get install libcurl4t64 libstdc++6 ca-certificates
```

Linux archives bundle the Swift runtime, but are not fully static. Their published
`.dependencies.txt` assets list system library dependencies. macOS uses only system
frameworks/libraries. Homebrew selects the matching official archive and verifies
its published SHA-256 checksum.

See [installation instructions](../README.md#installation) and
[release maintenance](Release.md).
