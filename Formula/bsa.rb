class Bsa < Formula
  desc "Autonomous codebase improvement agent"
  homepage "https://github.com/tadija/boy-scout-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.2/bsa-0.4.2-macos-arm64.tar.gz"
      sha256 "b4167764f373aa3af3d2cf3c83c816333c50b3280e87b93691b93a56ac1ec404"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.2/bsa-0.4.2-macos-x86_64.tar.gz"
      sha256 "328b43adc5188eddbec6c885c0f93003504121b4b909ae2e5a735c8b7b0fdc69"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.2/bsa-0.4.2-linux-arm64.tar.gz"
      sha256 "57795c804db77ed770058638a0d3046c458d854968481a97aa7164b2a3f3e864"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.2/bsa-0.4.2-linux-x86_64.tar.gz"
      sha256 "f73d453c8e27f69144c57c960d472818a1b1dd149c56201bc1a572db712bda20"
    end
  end

  def install
    if OS.linux? && OS::Linux::Glibc.system_version < Version.new("2.39")
      odie "Upstream Linux binaries require glibc 2.39 or newer (Ubuntu 24.04 or compatible)."
    end

    bin.install "bsa"
  end

  def caveats
    <<~EOS
      Install and authenticate a supported agent CLI, or configure an Ollama server.
      Use `brew upgrade bsa` to update this installation; self-update is disabled.
    EOS
  end

  test do
    assert_match(/^Boy Scout Agent #{Regexp.escape(version.to_s)} \([0-9a-f]+\)$/,
                 shell_output("#{bin}/bsa --version").strip)
    assert_match "Usage:", shell_output("#{bin}/bsa --help")
    system bin/"bsa", "init"
    assert_path_exists testpath/"bsa.json"
    assert_match "documentation", shell_output("#{bin}/bsa mission documentation").downcase
    before = Digest::SHA256.file(bin/"bsa").hexdigest
    assert_match "package manager", shell_output("#{bin}/bsa update 2>&1", 1)
    assert_equal before, Digest::SHA256.file(bin/"bsa").hexdigest
  end
end
