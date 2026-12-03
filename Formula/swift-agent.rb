class SwiftAgent < Formula
  desc "Framework and CLI for autonomous workspace agents"
  homepage "https://github.com/tadija/swift-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.2.5/swift-agent-0.2.5-macos-arm64.tar.gz"
      sha256 "db31606860b185af84f6240df83f9b356f7c66ae0630f8858028adb98cbdafe1"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.2.5/swift-agent-0.2.5-macos-x86_64.tar.gz"
      sha256 "0e6dac5a985293912c2ba37227888facea6d002a91ac70409023b33efca29b2a"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.2.5/swift-agent-0.2.5-linux-arm64.tar.gz"
      sha256 "72581d3b42c51f50816ee40a196444351fa7db9ab79a73c1781bf5b565fc719f"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.2.5/swift-agent-0.2.5-linux-x86_64.tar.gz"
      sha256 "13415bb9a94d4c552ae3ae859be92639ff8f53e1fcc18c105f32d8b924ed4656"
    end
  end

  def install
    if OS.linux? && OS::Linux::Glibc.system_version < Version.new("2.39")
      odie "Upstream Linux binaries require glibc 2.39 or newer (Ubuntu 24.04 or compatible)."
    end

    bin.install "swift-agent"
  end

  def caveats
    <<~EOS
      Install and authenticate a supported agent CLI, or configure an Ollama server.
      Use `brew upgrade swift-agent` to update this installation; self-update is disabled.
    EOS
  end

  test do
    assert_match(/^Swift Agent #{Regexp.escape(version.to_s)} \([0-9a-f]+\)$/,
                 shell_output("#{bin}/swift-agent --version").strip)
    assert_match "Usage:", shell_output("#{bin}/swift-agent --help")
    system bin/"swift-agent", "init"
    assert_path_exists testpath/"swift-agent.json"
    assert_match "documentation", shell_output("#{bin}/swift-agent missions documentation").downcase
    before = Digest::SHA256.file(bin/"swift-agent").hexdigest
    assert_match "package manager", shell_output("#{bin}/swift-agent update 2>&1", 1)
    assert_equal before, Digest::SHA256.file(bin/"swift-agent").hexdigest
  end
end
