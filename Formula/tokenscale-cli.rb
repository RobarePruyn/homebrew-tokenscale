class TokenscaleCli < Formula
  desc "Command-line entrypoint for the tokenscale dashboard."
  homepage "https://github.com/RobarePruyn/tokenscale"
  version "0.1.33"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/RobarePruyn/tokenscale/releases/download/v0.1.33/tokenscale-cli-aarch64-apple-darwin.tar.xz"
      sha256 "65e3f21cf83728581435955f827243162aecb18636790b7e59c36bfb82f63204"
    end
    if Hardware::CPU.intel?
      url "https://github.com/RobarePruyn/tokenscale/releases/download/v0.1.33/tokenscale-cli-x86_64-apple-darwin.tar.xz"
      sha256 "9a7c5cd1ef7753edfabb42670922022007d1b9e21c672cc1300b152dd394658d"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/RobarePruyn/tokenscale/releases/download/v0.1.33/tokenscale-cli-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "5634f7ce6551b3a099efef6f10373de71ddd1875746b2444afc8e35c4c3fb122"
    end
    if Hardware::CPU.intel?
      url "https://github.com/RobarePruyn/tokenscale/releases/download/v0.1.33/tokenscale-cli-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "875ba5ff2b918f18add22b5effe13ad6262ef25a7119601c45d5ad5d123098ad"
    end
  end
  license "Apache-2.0"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":      {},
    "aarch64-unknown-linux-gnu": {},
    "x86_64-apple-darwin":       {},
    "x86_64-pc-windows-gnu":     {},
    "x86_64-unknown-linux-gnu":  {},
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
      bin.install "tokenscale"
    end
    if OS.mac? && Hardware::CPU.intel?
      bin.install "tokenscale"
    end
    if OS.linux? && Hardware::CPU.arm?
      bin.install "tokenscale"
    end
    if OS.linux? && Hardware::CPU.intel?
      bin.install "tokenscale"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end
  # BEGIN-tokenscale-amendment — see .github/workflows/amend-formula.yml
  def caveats
    <<~EOS
      tokenscale is installed. It is designed to run on demand:

        tokenscale serve        # dashboard at http://127.0.0.1:8787; scans on startup and every minute while running

      Stop it with Ctrl-C when you are done. Nothing runs at login unless you opt in.

      Optional background service (opt in):

        brew services start tokenscale-cli

      The service restarts only after a crash, at most once per 5 minutes. A
      deliberate refusal (exit code 3: the database was migrated by a newer
      tokenscale) does not restart; the fix is `brew upgrade tokenscale-cli`.

      Config (created on first run):
        ~/Library/Application Support/tokenscale/config.toml   (macOS)
        ~/.config/tokenscale/config.toml                       (Linux)

      Service log (only when running under brew services; WARN level and above):
        #{var}/log/tokenscale.log
    EOS
  end

  service do
    run [opt_bin/"tokenscale", "serve"]
    # Restart only after a crash (signal exit), never after a deliberate
    # non-zero exit such as the schema-newer-than-binary refusal (code 3),
    # and never more often than every 5 minutes. Incident 2026-10-07:
    # keep_alive true hot-looped a stale binary 41,095 times and grew a
    # 529 MB log.
    keep_alive crashed: true
    throttle_interval 300
    environment_variables RUST_LOG: "warn"
    working_dir HOMEBREW_PREFIX
    log_path var/"log/tokenscale.log"
    error_log_path var/"log/tokenscale.log"
  end
  # END-tokenscale-amendment

end
