class Kat < Formula
  desc "macOS terminal UI for quitting apps and stopping processes on listening ports"
  homepage "https://github.com/pregnantboy/kat#readme"
  version "0.2.0"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/pregnantboy/kat/releases/download/v0.2.0/kat-aarch64-apple-darwin.tar.xz"
      sha256 "17525fc7bb5ec07938e716294e662ec425bedd5cd5a1dd212cc53f35afdb46a8"
    end
    if Hardware::CPU.intel?
      url "https://github.com/pregnantboy/kat/releases/download/v0.2.0/kat-x86_64-apple-darwin.tar.xz"
      sha256 "d219f9009b6fa8f364699a1e098c5ee1fcace74b5b93f9493c0b2638618e0cab"
    end
  end

  BINARY_ALIASES = {
    "aarch64-apple-darwin": {},
    "x86_64-apple-darwin":  {},
  }.freeze

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    if OS.mac? && Hardware::CPU.arm?
      bin.install "kat"
    end
    if OS.mac? && Hardware::CPU.intel?
      bin.install "kat"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end

  service do
    run [opt_bin/"kat", "ui", "--foreground"]
    keep_alive crashed: true
  end

  def caveats
    <<~EOS
      To open the kat menu bar now:
        kat ui

      To keep it running at login:
        brew services start kat

      After an upgrade, restart it with:
        brew services restart kat
    EOS
  end
end
