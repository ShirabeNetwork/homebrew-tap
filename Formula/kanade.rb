class Kanade < Formula
  desc "HTTP/3 proxy on Chromium's network stack with B2ON and UDP"
  homepage "https://github.com/ShirabeNetwork/Kanade"
  version "0.1.0"
  license :cannot_represent

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.1.0/kanade-client-0.1.0-macos-arm64.tar.gz"
      sha256 "2029c5df2ea21ee8e73c3711a43ed0631665a8caed32a03eca801ad6b902e805"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-macos-arm64.tar.gz"
        sha256 "85c2099baa1b58fc26195a26a5750d9c5c39250db4a44040c7a74e4cd96fccb0"
      end
    end

    on_intel do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.1.0/kanade-client-0.1.0-macos-x64.tar.gz"
      sha256 "1281d2c87744e6f83904dae97b365a7ed05ffbddc411c2635a2d7b49eeb77d9b"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-macos-x64.tar.gz"
        sha256 "dc46ab62b38f7a6a8d9f3062c49d6d2ef8c2bc5703d02236e73fb907dae10bb6"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.1.0/kanade-client-0.1.0-linux-arm64.tar.gz"
      sha256 "d90c698dd6b8d67a316a34a9fe603e73838282abcde77cfbd45a5be9b9000e7d"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-linux-arm64.tar.gz"
        sha256 "36d0d9a26fe43c5fdabd0e2dfbd15b9704b3f0a42cd2eb6bf34c1c074adbb652"
      end

      resource "kanade-server" do
        url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.1.0/kanade-server-0.1.0-linux-arm64.tar.gz"
        sha256 "79347c8e3a028decf022d40d94d692f57a8eecc717524b3f8eeb54258ea04e3a"
      end
    end

    on_intel do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.1.0/kanade-client-0.1.0-linux-x64.tar.gz"
      sha256 "92d3ca8d0018faebb3c8c4c0bae22e53832ff2ca5534f5b1019fa9ff568956d2"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-linux-x64.tar.gz"
        sha256 "a91d88109681594d68567a064e56fec0263442b07ba7747b20f461c2d6a8173e"
      end

      resource "kanade-server" do
        url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.1.0/kanade-server-0.1.0-linux-x64.tar.gz"
        sha256 "6f85826c4bfe7e659506b7198a40e87bf1a8c2e48e6ca557d41999e0a601aaac"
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
        pkgshare.install "server.toml" if File.exist?("server.toml")
      end
    end
  end

  def caveats
    lib_name = OS.mac? ? "libcronet.dylib" : "libcronet.so"
    <<~EOS
      libcronet (v154.0.8037.49-2) is installed at:
        #{opt_libexec}/libcronet/#{lib_name}

      Set this path in your client.toml:
        [cronet]
        library = "#{opt_libexec}/libcronet/#{lib_name}"

      Sample configuration and license texts (AGPL-3.0 + No Capture):
        #{opt_pkgshare}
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
    assert_match version.to_s, shell_output("#{bin}/kanade-server --version") if OS.linux?
  end
end
