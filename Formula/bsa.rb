class Bsa < Formula
  desc "Autonomous codebase improvement agent"
  homepage "https://github.com/tadija/boy-scout-agent"
  url "https://github.com/tadija/boy-scout-agent/archive/refs/tags/0.3.4.tar.gz"
  sha256 "5c4dc1dcf56de568784adefc337645362fd2d2acd00a301af85c3fc931a4c76f"
  license "MIT"

  depends_on "swift" => :build if OS.mac?
  depends_on "git"
  depends_on macos: :ventura

  on_linux do
    depends_on "swift"
  end

  def install
    # Upstream supports disabling self-update through product metadata.
    metadata_path = buildpath/"Sources/bsa/agent.json"
    metadata = JSON.parse(metadata_path.read)
    metadata.delete("update")
    File.write(metadata_path, JSON.generate(metadata))

    args = ["--disable-sandbox", "-c", "release", "--product", "bsa"]
    args << "--force-resolved-versions"
    # Use the stable opt path for Linux shared Swift libraries across upgrades.
    if OS.linux?
      args += ["-Xlinker", "-rpath", "-Xlinker", "#{formula_opt_libexec("swift")}/usr/lib/swift/linux"]
    end
    system "swift", "build", *args
    bin.install ".build/release/bsa"
  end

  def caveats
    <<~EOS
      Install and authenticate a supported agent CLI, or configure an Ollama server.
      Use `brew upgrade bsa` to update this installation; self-update is disabled.
    EOS
  end

  test do
    assert_path_exists bin/"bsa"
    assert_match(/^Boy Scout Agent #{Regexp.escape(version.to_s)} \(\d{14}\)$/,
                 shell_output("#{bin}/bsa --version").strip)
    assert_match "Usage:", shell_output("#{bin}/bsa --help")
    before = Digest::SHA256.file(bin/"bsa").hexdigest
    assert_match "Self-update is unavailable", shell_output("#{bin}/bsa update 2>&1", 1)
    assert_equal before, Digest::SHA256.file(bin/"bsa").hexdigest
  end
end
