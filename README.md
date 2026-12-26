# ShirabeNetwork Homebrew Tap

Official Homebrew tap for [ShirabeNetwork](https://github.com/ShirabeNetwork) command-line releases.

## Upgrade to Kanade 0.3.0

**[Kanade 0.3.0](https://github.com/ShirabeNetwork/Kanade/releases/tag/v0.3.0) is a breaking security upgrade.** The 0.1.0 server fallback is unsafe against active probing. Plan the switch for the server and all its clients together. The standalone 0.3.0 programs work together. If anyone uses Shirabe, wait for a Shirabe release that explicitly supports this wire revision before switching the server.

- Start from the new templates. Both TOML files require `min_version = "0.3.0"` above the first table. Regenerate all `kanade://` links. Keep them private.
- Use `b2on` (default) or `b2on+recovery`. The client always requests B2ON on the main connection. Old links, the standalone `recovery` mode and the previous UDP and repair formats are incompatible.
- Linux servers require the [dual Envoy layout](https://github.com/ShirabeNetwork/Kanade/blob/v0.3.0/skills/kanade/references/dual-envoy.md). Install stock Envoy separately. Use the private HTTP/2 Unix socket and loopback HTTP/3. Remove `[fallback]` and regenerate the private HTTP/3 YAML.

```sh
brew update
brew upgrade shirabenetwork/tap/kanade
```

If Homebrew reports an untrusted formula during an upgrade, review [the formula](Formula/kanade.rb), run `brew trust --formula shirabenetwork/tap/kanade`, then retry the upgrade.

Homebrew installs examples under `$(brew --prefix kanade)/share/kanade`. Linux packages also include both Envoy templates, `dual-envoy.md` and `verify-deployment.py`. Copy the examples to a private configuration directory before editing. The formula leaves existing configurations and running services unchanged.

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
