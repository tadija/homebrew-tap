class SwiftAgent < Formula
  desc "Framework and CLI for autonomous workspace agents"
  homepage "https://github.com/tadija/swift-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.5.0/swag-0.5.0-macos-arm64.tar.gz"
      sha256 "852523cff24356f5c29ac864511af9a88232a52c2f8339571c338159018f80c4"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.5.0/swag-0.5.0-macos-x86_64.tar.gz"
      sha256 "0b5fb30045d5781e596361946a8c21d8cd393f92df118c91e2ab8eae294c129a"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.5.0/swag-0.5.0-linux-arm64.tar.gz"
      sha256 "9895b048a4af6ad8a74bb6fd9cc575b4ea548ff2193bf73198d77444b4af7779"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.5.0/swag-0.5.0-linux-x86_64.tar.gz"
      sha256 "77c923f99a2ee3beb5a7247cbdd82128536906588fc1f1dd8db2aa545700259e"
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
