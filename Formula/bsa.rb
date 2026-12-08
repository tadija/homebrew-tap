class Bsa < Formula
  desc "Autonomous codebase improvement agent"
  homepage "https://github.com/tadija/boy-scout-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.1/bsa-0.4.1-macos-arm64.tar.gz"
      sha256 "67e47741b27a837301767b7d3cd2b21c746f6dfcf4d346d9b6f3d0a8d384c804"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.1/bsa-0.4.1-macos-x86_64.tar.gz"
      sha256 "a8ab7499f6d11565f422e894279a0e8616215a1bae7db2ff6144903d59759aae"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.1/bsa-0.4.1-linux-arm64.tar.gz"
      sha256 "9110f8844773c436857d5caaa80b48b0b9d6e90cae49f7fee5515953b845f6f5"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/boy-scout-agent/releases/download/0.4.1/bsa-0.4.1-linux-x86_64.tar.gz"
      sha256 "c2165811585acc6353ae210d4cefce435728cfe8412aa707d4c11ebf1410d29c"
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
