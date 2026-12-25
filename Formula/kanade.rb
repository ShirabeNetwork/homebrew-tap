class Kanade < Formula
  desc "HTTP/3 proxy on Chromium's network stack with B2ON and UDP"
  homepage "https://github.com/ShirabeNetwork/Kanade"
  version "0.2.0"
  license :cannot_represent

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.2.0/kanade-client-0.2.0-macos-arm64.tar.gz"
      sha256 "a0487d9913a8235851c395b04e3e9b51e615362a73d6ac36a3e01fd4e557ba68"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-macos-arm64.tar.gz"
        sha256 "85c2099baa1b58fc26195a26a5750d9c5c39250db4a44040c7a74e4cd96fccb0"
      end
    end

    on_intel do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.2.0/kanade-client-0.2.0-macos-x64.tar.gz"
      sha256 "6c908d96283a9bf0010171ce74c89ee6725434018ecaa4a58dff210dda2c8861"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-macos-x64.tar.gz"
        sha256 "dc46ab62b38f7a6a8d9f3062c49d6d2ef8c2bc5703d02236e73fb907dae10bb6"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.2.0/kanade-client-0.2.0-linux-arm64.tar.gz"
      sha256 "5de6fb601350f5378008577ef3ab938018f9c8b21f1c689e67d5b58be5ccdffd"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-linux-arm64.tar.gz"
        sha256 "36d0d9a26fe43c5fdabd0e2dfbd15b9704b3f0a42cd2eb6bf34c1c074adbb652"
      end

      resource "kanade-server" do
        url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.2.0/kanade-server-0.2.0-linux-arm64.tar.gz"
        sha256 "890e384fa31a48825e6949dee527a2e6650f870dc4f6dc39dd7fb1f46bed0afd"
      end
    end

    on_intel do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.2.0/kanade-client-0.2.0-linux-x64.tar.gz"
      sha256 "f9e9d794a4b0e830914dedff1148d0319da61fd3c420df062d613bb63ed498f9"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-linux-x64.tar.gz"
        sha256 "a91d88109681594d68567a064e56fec0263442b07ba7747b20f461c2d6a8173e"
      end

      resource "kanade-server" do
        url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.2.0/kanade-server-0.2.0-linux-x64.tar.gz"
        sha256 "4c4526d9583b7b0f678cadb6452b0fbb70a7d6889721dd15c6833543c25e5884"
      end
    end
  end

  def install
    bin.install "kanade-client"
    pkgshare.install "client.toml", "LICENSE", "COPYING", "NOTICE", "licenses"

    resource("libcronet").stage do
      (libexec/"libcronet").install Dir["*"]
    end

    if OS.linux?
      resource("kanade-server").stage do
        bin.install "kanade-server"
        pkgshare.install "server.toml", "envoy.yaml", "envoy-front.yaml", "envoy-front-tcp.yaml"
        pkgshare.install "dual-envoy.md", "verify-deployment.py"
        (pkgshare/"server-licenses").install "licenses/rust-packages.txt"
      end
    end
  end

  def caveats
    lib_name = OS.mac? ? "libcronet.dylib" : "libcronet.so"
    notes = <<~EOS
      libcronet (v154.0.8037.49-2) is installed at:
        #{opt_libexec}/libcronet/#{lib_name}

      Set this path in your client.toml:
        [cronet]
        library = "#{opt_libexec}/libcronet/#{lib_name}"

      Sample configuration and license texts (AGPL-3.0 + No Capture):
        #{opt_pkgshare}
    EOS
    return notes unless OS.linux?

    notes + <<~EOS

      Upgrade 0.1.0 servers. Their fallback is unsafe against active probing.
      The recommended dual Envoy layout requires configuration changes.
      Read #{opt_pkgshare}/dual-envoy.md before switching the public listeners.
    EOS
  end

  test do
    lib_name = OS.mac? ? "libcronet.dylib" : "libcronet.so"
    assert_path_exists libexec/"libcronet"/lib_name
    assert_match version.to_s, shell_output("#{bin}/kanade-client --version")
    output = shell_output(
      "#{bin}/kanade-client --from-uri 'kanade://alice:secret@proxy.example.org:443?loss=b2on' --print-config",
    )
    assert_match 'name = "proxy.example.org"', output
    assert_match 'loss = "b2on"', output
    if OS.linux?
      assert_match version.to_s, shell_output("#{bin}/kanade-server --version")
      %w[server.toml envoy.yaml envoy-front.yaml envoy-front-tcp.yaml dual-envoy.md verify-deployment.py].each do |file|
        assert_path_exists pkgshare/file
      end
      assert_path_exists pkgshare/"server-licenses/rust-packages.txt"
    end
  end
end
