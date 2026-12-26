class Bsa < Formula
  desc "Autonomous codebase improvement agent"
  homepage "https://github.com/tadija/boy-scout-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.5.0/bsa-0.5.0-macos-arm64.tar.gz"
      sha256 "f67df649885240636d572b093530a7d71fb8ab51f1a63c485031f7594b9681d3"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.5.0/bsa-0.5.0-macos-x86_64.tar.gz"
      sha256 "118b912d66329d08d5612715c1cde290d85597d3985fdfcb43c5085762452dd4"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.5.0/bsa-0.5.0-linux-arm64.tar.gz"
      sha256 "d420a737ea3449ab7d10cc1631ac8a95a49cfe63b06832119bb72d530f95b5f2"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.5.0/bsa-0.5.0-linux-x86_64.tar.gz"
      sha256 "d29ac966df428a6a929a5a9b6d7c86ea0f2e46b69c66e1ea9350026ec1260605"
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
