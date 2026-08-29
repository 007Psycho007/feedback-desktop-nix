# feedback-desktop-nix

NixOS packaging for [fee[dB]ack desktop](https://github.com/got-feedback/feedBack-desktop),
which currently only ships a prebuilt AppImage. This flake wraps that
AppImage with `appimageTools.wrapType2` rather than building from source.

## Usage

```
nix run github:007Psycho007/feedback-desktop-nix
```

Or add it as an input to a NixOS/home-manager flake:

```nix
inputs.feedback-desktop.url = "git+ssh://git@github.com/007Psycho007/feedback-desktop-nix.git";
```

then reference `feedback-desktop.packages.${system}.default` from an
overlay or `environment.systemPackages`.

If your flake already has its own `nixpkgs` input, add
`inputs.feedback-desktop.inputs.nixpkgs.follows = "nixpkgs";` to avoid
evaluating a second copy of nixpkgs.

Two channels are provided:

- `feedback-desktop` (default) — tracks upstream's versioned `alpha`
  releases.
- `feedback-desktop-unstable` — tracks upstream's rolling `nightly`
  release tag.

