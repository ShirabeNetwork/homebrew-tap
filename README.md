# ShirabeNetwork Homebrew Tap

Official Homebrew tap for [ShirabeNetwork](https://github.com/ShirabeNetwork) command-line releases.

## Upgrade Kanade servers

**Upgrade all 0.1.0 servers to [0.2.0](https://github.com/ShirabeNetwork/Kanade/releases/tag/v0.2.0) or later.** The old fallback architecture must be treated as unsafe against active probing. Upgrading a client alone leaves the server unchanged.

```sh
brew update
brew upgrade shirabenetwork/tap/kanade
```

If Homebrew reports an untrusted formula during an upgrade, review [the formula](Formula/kanade.rb), run `brew trust --formula shirabenetwork/tap/kanade`, then retry the upgrade.

On Linux the recommended [dual Envoy deployment](https://github.com/ShirabeNetwork/Kanade/blob/v0.2.0/skills/kanade/references/dual-envoy.md) uses stock Envoy for both public listeners, with Kanade on loopback. Homebrew installs the templates, guide and verifier under `$(brew --prefix kanade)/share/kanade`. Install Envoy separately. Copy and edit the examples in a private configuration directory before switching services. Upgrading the formula does not change running services or rewrite your configuration.

## Install `kanade`

```sh
brew install shirabenetwork/tap/kanade
```

On [Homebrew 6 and later](https://docs.brew.sh/Tap-Trust), installing by the full name grants trust only to this formula.

### What gets installed

- **macOS (Apple Silicon & Intel, macOS 13+):** `kanade-client` + matching `libcronet.dylib` (`Kanade-Cronet v154.0.8037.49-2` under `$(brew --prefix kanade)/libexec/libcronet/libcronet.dylib`) + sample `client.toml` and license files.
- **Linux (x64 & arm64, glibc 2.34+):** `kanade-client`, `kanade-server`, matching `libcronet.so` (`$(brew --prefix kanade)/libexec/libcronet/libcronet.so`), sample configs, and license files.

Point your `client.toml` to the installed `libcronet`:

```toml
[cronet]
library = "/opt/homebrew/opt/kanade/libexec/libcronet/libcronet.dylib" # run `brew info kanade` for your exact path
```

## License

- `kanade` is source-available under **AGPL-3.0 + No Capture** (not OSI-compatible); see [ShirabeNetwork/Kanade](https://github.com/ShirabeNetwork/Kanade/blob/main/LICENSE).
- `libcronet` is built from Chromium / NaiveProxy sources under BSD-3-Clause and third-party licenses; see [ShirabeNetwork/Kanade-Cronet](https://github.com/ShirabeNetwork/Kanade-Cronet).
