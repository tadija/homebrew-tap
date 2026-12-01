class SwiftAgent < Formula
  desc "Framework and CLI for autonomous workspace agents"
  homepage "https://github.com/tadija/swift-agent"
  url "https://github.com/tadija/swift-agent/archive/refs/tags/0.2.4.tar.gz"
  sha256 "bf81647c5cfdf635879251619f8997d434ddfb416697bb41d0172f3aef6b7f66"
  license "MIT"

  depends_on "swift" => :build if OS.mac?
  depends_on "git"
  depends_on macos: :ventura

  on_linux do
    depends_on "swift"
  end

  def install
    # Upstream supports disabling self-update through product metadata.
    metadata_path = buildpath/"Sources/swift-agent/agent.json"
    metadata = JSON.parse(metadata_path.read)
    metadata.delete("update")
    File.write(metadata_path, JSON.generate(metadata))

    args = ["--disable-sandbox", "-c", "release", "--product", "swift-agent"]
    # Use the stable opt path for Linux shared Swift libraries across upgrades.
    if OS.linux?
      args += ["-Xlinker", "-rpath", "-Xlinker", "#{formula_opt_libexec("swift")}/usr/lib/swift/linux"]
    end
    system "swift", "build", *args
    bin.install ".build/release/swift-agent"
  end

  def caveats
    <<~EOS
      Install and authenticate a supported agent CLI, or configure an Ollama server.
      Use `brew upgrade swift-agent` to update this installation; self-update is disabled.
    EOS
  end

  test do
    assert_path_exists bin/"swift-agent"
    assert_match(/^Swift Agent #{Regexp.escape(version.to_s)} \(\d{14}\)$/,
                 shell_output("#{bin}/swift-agent --version").strip)
    assert_match "Usage:", shell_output("#{bin}/swift-agent --help")
    before = Digest::SHA256.file(bin/"swift-agent").hexdigest
    assert_match "Self-update is unavailable", shell_output("#{bin}/swift-agent update 2>&1", 1)
    assert_equal before, Digest::SHA256.file(bin/"swift-agent").hexdigest
  end
end
