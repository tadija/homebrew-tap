class SwiftAgent < Formula
  desc "Framework and CLI for autonomous workspace agents"
  homepage "https://github.com/tadija/swift-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.4.0/swag-0.4.0-macos-arm64.tar.gz"
      sha256 "e745cb1437d1312812796cf486a10e730b430d28a1f04f3f7911487c2f4a6437"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.4.0/swag-0.4.0-macos-x86_64.tar.gz"
      sha256 "097ee48f86c6c54c661ca1a04b8bfa2ea8269fe4376523a6b8e162b2d4de03b4"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.4.0/swag-0.4.0-linux-arm64.tar.gz"
      sha256 "bfb23297a16514f23dac4018c2eb20fdd1010b22f7d22965df12d862a460c26f"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.4.0/swag-0.4.0-linux-x86_64.tar.gz"
      sha256 "53268cf5098817a25f58edba1818b5ea3093478859b5dd3e819278885768a665"
    end
  end

  def executable_name
    "swag"
  end

  def install
    if OS.linux? && OS::Linux::Glibc.system_version < Version.new("2.39")
      odie "Upstream Linux binaries require glibc 2.39 or newer (Ubuntu 24.04 or compatible)."
    end

    bin.install executable_name
  end

  def caveats
    <<~EOS
      Run `#{executable_name}` to use SwiftAgent.
      Install and authenticate a supported agent CLI, or configure an Ollama server.
      Use `brew upgrade swift-agent` to update this installation; self-update is disabled.
    EOS
  end

  test do
    assert_match(/^Swift Agent #{Regexp.escape(version.to_s)} \([0-9a-f]+\)$/,
                 shell_output("#{bin}/#{executable_name} --version").strip)
    assert_match "Usage:", shell_output("#{bin}/#{executable_name} --help")
    system bin/executable_name, "init"
    assert_path_exists testpath/"#{executable_name}.json"
    assert_match "documentation", shell_output("#{bin}/#{executable_name} mission documentation").downcase
    before = Digest::SHA256.file(bin/executable_name).hexdigest
    assert_match "package manager", shell_output("#{bin}/#{executable_name} update 2>&1", 1)
    assert_equal before, Digest::SHA256.file(bin/executable_name).hexdigest
  end
end
