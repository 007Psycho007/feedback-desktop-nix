# feedback-desktop-nix

NixOS packaging for [fee[dB]ack desktop](https://github.com/got-feedback/feedBack-desktop),
which currently only ships a prebuilt AppImage. This flake wraps that
AppImage with `appimageTools.wrapType2` rather than building from source.

## Usage

```
nix run github:<you>/feedback-desktop-nix
```

Or add it as an input to a NixOS/home-manager flake:

```nix
inputs.feedback-desktop.url = "git+https://code.linklair.dev/psycho/feedback-desktop-nix";
```

then reference `feedback-desktop.packages.${system}.default` from an
overlay or `environment.systemPackages`.

## Bumping the version

1. Update `version` and the release URL in `feedback-desktop.nix`.
2. Run `nix-prefetch-url --type sha256 <url>` to get the new hash.
3. Convert it with `nix hash to-sri --type sha256 <hash>` and paste the
   `sha256-...` value into `hash`.
4. `nix build .#feedback-desktop` to confirm it still resolves cleanly.