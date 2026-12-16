class Aelab < Formula
  desc "Self-hosted lab playground"
  homepage "https://github.com/tadija/aelab"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/aelab/releases/download/0.2.1/aelab-0.2.1-macos-arm64.tar.gz"
      sha256 "cbc61349c173954f0809d1d4ae5edb305580566ac99183ef1a102492f741a274"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/aelab/releases/download/0.2.1/aelab-0.2.1-macos-x86_64.tar.gz"
      sha256 "56b65de0b5f85d3b598714d4358774097649bff4a81658fa720c4d9ef2b2b556"
    end
  end

  on_linux do
    on_arm do
      depends_on arch: :arm64

      url "https://github.com/tadija/aelab/releases/download/0.2.1/aelab-0.2.1-linux-arm64.tar.gz"
      sha256 "4a05c35fdf788b994d1c88ce977c3d40a8888bae5b96908149bf3789744bec6e"
    end

    on_intel do
      depends_on arch: :x86_64

      url "https://github.com/tadija/aelab/releases/download/0.2.1/aelab-0.2.1-linux-x86_64.tar.gz"
      sha256 "daa7987c51ccc56c1c1d6673eeda21a30142477afaab9ece1cfed8739929e726"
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
