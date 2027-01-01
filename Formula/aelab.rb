class Aelab < Formula
  desc "Self-hosted lab playground"
  homepage "https://github.com/tadija/aelab"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/aelab/releases/download/0.2.3/aelab-0.2.3-macos-arm64.tar.gz"
      sha256 "b7b4fc581d223500cb74a00cd4fca79ca2faf2516b9bf008d30cd672e8894276"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/aelab/releases/download/0.2.3/aelab-0.2.3-macos-x86_64.tar.gz"
      sha256 "06ff9cc83a90fb5407121b79ac541512bef54ea89328a64b004912258affdf03"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/aelab/releases/download/0.2.3/aelab-0.2.3-linux-arm64.tar.gz"
      sha256 "c586775f15c2859ffc5ea6c6a7c3639105605b628096c9d1f8c123a6ba49c9df"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/aelab/releases/download/0.2.3/aelab-0.2.3-linux-x86_64.tar.gz"
      sha256 "8e5497d5cc8f0a0948217c10ed2470e820f82cd44b9618ed09e841a46920aa9d"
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
