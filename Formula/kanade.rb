class Kanade < Formula
  desc "HTTP/3 proxy on Chromium's network stack with B2ON and UDP"
  homepage "https://github.com/ShirabeNetwork/Kanade"
  version "0.3.0"
  license :cannot_represent

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.3.0/kanade-client-0.3.0-macos-arm64.tar.gz"
      sha256 "2f076c64b8bee686c56a0f1297ac64de6cdda06b0d3703f8a574a474494e5a9b"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-macos-arm64.tar.gz"
        sha256 "85c2099baa1b58fc26195a26a5750d9c5c39250db4a44040c7a74e4cd96fccb0"
      end
    end

    on_intel do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.3.0/kanade-client-0.3.0-macos-x64.tar.gz"
      sha256 "bd188bc94aae3fa9106788ca74730bf05a48592b24308a2f29b25a88bfe3cbb3"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-macos-x64.tar.gz"
        sha256 "dc46ab62b38f7a6a8d9f3062c49d6d2ef8c2bc5703d02236e73fb907dae10bb6"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.3.0/kanade-client-0.3.0-linux-arm64.tar.gz"
      sha256 "92165ba086d258cf4798148329ec3e6aefa2bf038f2a7e50e59e7d8f441b5c61"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-linux-arm64.tar.gz"
        sha256 "36d0d9a26fe43c5fdabd0e2dfbd15b9704b3f0a42cd2eb6bf34c1c074adbb652"
      end

      resource "kanade-server" do
        url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.3.0/kanade-server-0.3.0-linux-arm64.tar.gz"
        sha256 "39215f295d307bcdeb11744e566233fdbb67ae3c1a0814c2459fb201880c854e"
      end
    end

    on_intel do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.3.0/kanade-client-0.3.0-linux-x64.tar.gz"
      sha256 "c326c2681301fc229fdeff3d8edb0899a0a9548f42abe758c1fb23bf43464f01"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-2/libcronet-154.0.8037.49-linux-x64.tar.gz"
        sha256 "a91d88109681594d68567a064e56fec0263442b07ba7747b20f461c2d6a8173e"
      end

      resource "kanade-server" do
        url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.3.0/kanade-server-0.3.0-linux-x64.tar.gz"
        sha256 "39cae2535360d7eabd97bf775036ea490234b014765616c9a8b42741a7d433c9"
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
        pkgshare.install "server.toml", "envoy-front.yaml", "envoy-front-tcp.yaml"
        pkgshare.install "dual-envoy.md", "verify-deployment.py"
        (pkgshare/"server-licenses").install "licenses/rust-packages.txt"
      end
    end
  end

  def caveats
    lib_name = OS.mac? ? "libcronet.dylib" : "libcronet.so"
    notes = <<~EOS
      Kanade 0.3.0 requires matching clients and servers. Replace old configs
      and regenerate all links. Both TOML files need min_version = "0.3.0"
      above the first table. Use b2on or b2on+recovery.
      Check Shirabe support before changing shared servers.

      Find libcronet (v154.0.8037.49-2) at the following path.
        #{opt_libexec}/libcronet/#{lib_name}

      Set the library path in client.toml.
        [cronet]
        library = "#{opt_libexec}/libcronet/#{lib_name}"

      Find sample configurations and license texts (AGPL-3.0 + No Capture) here.
        #{opt_pkgshare}
    EOS
    return notes unless OS.linux?

    notes + <<~EOS

      Linux servers now require two stock Envoy services, a private HTTP/2
      Unix socket and loopback HTTP/3. Remove [fallback] and regenerate the
      private HTTP/3 YAML. Keep the new YAML and share links confidential.
      Read #{opt_pkgshare}/dual-envoy.md before switching the public listeners.
    EOS
  end

  test do
    lib_name = OS.mac? ? "libcronet.dylib" : "libcronet.so"
    assert_path_exists libexec/"libcronet"/lib_name
    assert_match version.to_s, shell_output("#{bin}/kanade-client --version")
    assert_match 'min_version = "0.3.0"', (pkgshare/"client.toml").read
    ENV.delete "KANADE_URI"
    read_link = "#{bin}/kanade-client --from-uri - --print-config 2>&1"
    endpoint = "kanade://alice:secret@proxy.example.org:443"
    %w[b2on b2on+recovery].each do |mode|
      query = "min_version=0.3.0&loss=#{mode.sub("+", "%2B")}"
      output = pipe_output(read_link, "#{endpoint}?#{query}", 0)
      assert_match 'min_version = "0.3.0"', output
      assert_match 'name = "proxy.example.org"', output
      assert_match "loss = \"#{mode}\"", output
    end
    assert_match "min_version", pipe_output(read_link, "#{endpoint}?loss=b2on", 1)
    assert_match "loss must be", pipe_output(read_link, "#{endpoint}?min_version=0.3.0&loss=recovery", 1)
    if OS.linux?
      assert_match version.to_s, shell_output("#{bin}/kanade-server --version")
      assert_match 'min_version = "0.3.0"', (pkgshare/"server.toml").read
      assert_match "kanade-version", (pkgshare/"envoy-front.yaml").read
      %w[envoy-front.yaml envoy-front-tcp.yaml dual-envoy.md verify-deployment.py].each do |file|
        assert_path_exists pkgshare/file
      end
      assert_path_exists pkgshare/"server-licenses/rust-packages.txt"
    end
  end
end
