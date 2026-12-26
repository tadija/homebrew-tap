class Aelab < Formula
  desc "Self-hosted lab playground"
  homepage "https://github.com/tadija/aelab"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/aelab/releases/download/0.2.2/aelab-0.2.2-macos-arm64.tar.gz"
      sha256 "070ecd671aacd73a1faa78b3efa4ab0f6abd636d60cd2e92edff604a8cd7104e"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/aelab/releases/download/0.2.2/aelab-0.2.2-macos-x86_64.tar.gz"
      sha256 "fd8e8f66140f9cf65da8c2cb9a8bf803e0f7c005bec4d9942a75c78aa87f8f3f"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/aelab/releases/download/0.2.2/aelab-0.2.2-linux-arm64.tar.gz"
      sha256 "560f4e293f767fbd9600ae43970e32d6791dcee52728f889ae521e84289d7a77"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/aelab/releases/download/0.2.2/aelab-0.2.2-linux-x86_64.tar.gz"
      sha256 "c1559917e387c5c8ea026ea7ed6d63a9c4f75f41d01d1e5310fd601746112ef0"
    end
  end

  def install
    if OS.linux? && OS::Linux::Glibc.system_version < Version.new("2.39")
      odie "Upstream Linux binaries require glibc 2.39 or newer (Ubuntu 24.04 or compatible)."
    end

    libexec.install "bin", "config", "public", "VERSION", "BUILD"
    bin.install_symlink libexec/"bin/aelab"
  end

  def caveats
    <<~EOS
      Run `aelab server`, then open http://localhost:2108.
      Use `aelab server --service` for a background user service.
      After `brew upgrade aelab`, restart aelab with your existing settings.
    EOS
  end

  test do
    build = (libexec/"BUILD").read.strip
    assert_equal "#{version} (#{build[0, 7]})", shell_output("#{bin}/aelab --version").strip
    assert_equal build, shell_output("#{bin}/aelab --build").strip
    assert_match "Usage: aelab", shell_output("#{bin}/aelab --help")
    assert_path_exists libexec/"public/index.html"

    home = testpath/"runtime"
    system bin/"aelab", "--home", home, "init"
    template = JSON.parse((libexec/"config/aelab.example.json").read)
    configuration = JSON.parse((home/"config/aelab.json").read)
    assert_equal template.fetch("ttyButtons"), configuration.fetch("ttyButtons")
    assert_equal "local", configuration.fetch("hosts").first.fetch("transport")
  end
end
