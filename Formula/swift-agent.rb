class SwiftAgent < Formula
  desc "Framework and CLI for autonomous workspace agents"
  homepage "https://github.com/tadija/swift-agent"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :ventura

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.1/swag-0.3.1-macos-arm64.tar.gz"
      sha256 "0aa8b35d72e39864022cc2806792062bbf39bc121bbcbb180849065c876f8363"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.1/swag-0.3.1-macos-x86_64.tar.gz"
      sha256 "6060f4ea15e3899480ef812cff75908cf9d3985f41f5a4687c285e7fd159e6bf"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.1/swag-0.3.1-linux-arm64.tar.gz"
      sha256 "13575709920c26d757efbc52d04f0ca59c35e13638269655068e959a56a9ef7a"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/swift-agent/releases/download/0.3.1/swag-0.3.1-linux-x86_64.tar.gz"
      sha256 "888e4c5eda5091d75021e3235541c4fd8ca5749d4d52099b24ec5c8a4e261768"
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
