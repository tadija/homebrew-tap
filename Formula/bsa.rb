class Bsa < Formula
  desc "Autonomous codebase improvement agent"
  homepage "https://github.com/tadija/boy-scout-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.3/bsa-0.4.3-macos-arm64.tar.gz"
      sha256 "be0238baf68f533c1fe9ade69fe1852e71a9a458ad26cb2649ad223df36d9c8b"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.3/bsa-0.4.3-macos-x86_64.tar.gz"
      sha256 "f2cc03c6d9378fb63c65214cab85dd3d00e4a5bf018045970dcfa0a83447e67e"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.3/bsa-0.4.3-linux-arm64.tar.gz"
      sha256 "ad540909c69c102b5d3e9b5bd54790eea3e3a0af153e84e1ec1ed90b576d054f"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.3/bsa-0.4.3-linux-x86_64.tar.gz"
      sha256 "6aa10c77e63d6ad27be313e72024cb8a7a79be4397599de824f02eb07b74ca67"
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
