# ShirabeNetwork Homebrew Tap

Official Homebrew tap for [ShirabeNetwork](https://github.com/ShirabeNetwork) command-line releases.

## Install `kanade`

```sh
brew tap shirabenetwork/tap
brew install kanade
```

Or in a single command:

```sh
brew install shirabenetwork/tap/kanade
```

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
