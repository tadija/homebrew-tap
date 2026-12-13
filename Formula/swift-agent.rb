class SwiftAgent < Formula
  desc "Framework and CLI for autonomous workspace agents"
  homepage "https://github.com/tadija/swift-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.3/swag-0.3.3-macos-arm64.tar.gz"
      sha256 "8a3b2fe887067ae0ad0998f1d2c0677eb11d0a98e2080ab35308ab8d022e6627"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.3/swag-0.3.3-macos-x86_64.tar.gz"
      sha256 "dd825c3d3ef07ef53a67792226adbee3c0a3704f502559659e073bd6ba8f4081"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.3/swag-0.3.3-linux-arm64.tar.gz"
      sha256 "6f8a6524a7075ad9c36fb225aba022cd333aecca9683f3de929509339568804d"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.3/swag-0.3.3-linux-x86_64.tar.gz"
      sha256 "b30eb32e3eec2f509223fdc8ec3d8844f3cbc06f7d0338d6936c073b750c85dc"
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
