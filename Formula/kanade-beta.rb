class KanadeBeta < Formula
  desc "HTTP/3 proxy on Chromium's network stack, the newest version with betas"
  homepage "https://github.com/ShirabeNetwork/Kanade"
  license :cannot_represent

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.4.0-beta/kanade-client-0.4.0-beta-macos-arm64.tar.gz"
      sha256 "be338f03731b3253ce62f7554fa6cc70edeeee519c6b2c1a186c94451ae6254c"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-3/libcronet-154.0.8037.49-macos-arm64.tar.gz"
        sha256 "6285b3de6d5e7ce103e16921317cf8cd44c87ec596953963c48807e6853c8b6e"
      end
    end

    on_intel do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.4.0-beta/kanade-client-0.4.0-beta-macos-x64.tar.gz"
      sha256 "da8c08f7e458b5c138bad0f3a34bfa3a1754880aa9f2a42d6f2c026f6f34cb84"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-3/libcronet-154.0.8037.49-macos-x64.tar.gz"
        sha256 "42df01c77e39d6e1ccd8bc4eeee4b83298455a8d4e344caa1a74cdc5b7bafede"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.4.0-beta/kanade-client-0.4.0-beta-linux-arm64.tar.gz"
      sha256 "3ded4a91bde275db45dcdd067c869322897fa94a0c2b7b3367dd9f5762d32a2b"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-3/libcronet-154.0.8037.49-linux-arm64.tar.gz"
        sha256 "a5efed3758c4dece0a626081bdd8b434b93d267676d3855ff499a55c6579374d"
      end

      resource "kanade-server" do
        url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.4.0-beta/kanade-server-0.4.0-beta-linux-arm64.tar.gz"
        sha256 "0b64b2d67937323f2f398a7f6397fb06cf45925a748f2da912791541069b146b"
      end
    end

    on_intel do
      url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.4.0-beta/kanade-client-0.4.0-beta-linux-x64.tar.gz"
      sha256 "1ab608f52b86dc03989f29c2a18a76d69891bd0c20b0f9465609860ca5cb2d55"

      resource "libcronet" do
        url "https://github.com/ShirabeNetwork/Kanade-Cronet/releases/download/v154.0.8037.49-3/libcronet-154.0.8037.49-linux-x64.tar.gz"
        sha256 "679b197c2eca30e31128ce5a300764605be8dd72789bebd59ab0b86f4b7091d4"
      end

      resource "kanade-server" do
        url "https://github.com/ShirabeNetwork/Kanade/releases/download/v0.4.0-beta/kanade-server-0.4.0-beta-linux-x64.tar.gz"
        sha256 "e61103259e7422785bbb60edec826abc528306c38590be2a2d9bbfa8c4a18bbe"
      end
    end
  end

  conflicts_with "shirabenetwork/tap/kanade", because: "both install the same programs"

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
      This may be a beta. What is new in it can change in incompatible ways, so
      read the notes before each upgrade.
        https://github.com/ShirabeNetwork/Kanade/releases

      Coming from a version before 0.3.0, upgrade clients and servers together,
      replace old configs and regenerate all links. Both TOML files need
      min_version = "0.3.0" above the first table. Use b2on or b2on+recovery.
      Check Shirabe support before changing shared servers.

      Find libcronet (v154.0.8037.49-3) at the following path.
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
    # The key of a device for private networks.
    assert_match(/\h{64}/, shell_output("#{bin}/kanade-client --device-key #{testpath}/device.key"))
    assert_path_exists testpath/"device.key"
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
    relay = "kanade://alice:secret@192.0.2.1:8443?min_version=0.3.0&loss=b2on&sni=proxy.example.org"
    assert_match 'sni = "proxy.example.org"', pipe_output(read_link, relay, 0)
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
