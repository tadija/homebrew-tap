class Bsa < Formula
  desc "Autonomous codebase improvement agent"
  homepage "https://github.com/tadija/boy-scout-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.4/bsa-0.4.4-macos-arm64.tar.gz"
      sha256 "38b20173ffac4146d83601d344c2a2b6983b8bd104fb4f8e85387d017c248cee"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.4/bsa-0.4.4-macos-x86_64.tar.gz"
      sha256 "554c25abfdde3e39f503668f1062bd708476bdeeecd0691a25cbe3757179900e"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.4/bsa-0.4.4-linux-arm64.tar.gz"
      sha256 "93a30e27928fa541b225ad1b99962965991a0b76ab7a55987bb2ba213375a776"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.4/bsa-0.4.4-linux-x86_64.tar.gz"
      sha256 "621b575f035e7d7fd3fd167769ae832d0897885f0094aac8dd32eea24556a871"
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
