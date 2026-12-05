class SwiftAgent < Formula
  desc "Framework and CLI for autonomous workspace agents"
  homepage "https://github.com/tadija/swift-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.0/swag-0.3.0-macos-arm64.tar.gz"
      sha256 "f65fec9c42955f99bc0122813e9860e6af0b68d41521d542664c0d271ac03734"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.0/swag-0.3.0-macos-x86_64.tar.gz"
      sha256 "f52b8f477a812dae0c37f537d94c0efd39514a609acffd932d9cba246f35c034"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.0/swag-0.3.0-linux-arm64.tar.gz"
      sha256 "0b818ed97873d6ec95140a6b5252a03ae3890c3035b55abb0a805e8fad906376"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.0/swag-0.3.0-linux-x86_64.tar.gz"
      sha256 "54d95b6768543ce7d14d3de4eb726751be2dec301fa85d0b6b4adb1b29cc30f5"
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
