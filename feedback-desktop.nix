# Packages the upstream fee[dB]ack AppImage release for NixOS.
#
# This does NOT build from source — it wraps the prebuilt x86_64 AppImage
# electron-builder produces (see got-feedback/feedBack-desktop's
# docs/BUILD_ARCHITECTURE.md) using appimageTools, the same way nixpkgs
# packages most other AppImage-only upstream releases. The AppImage already
# bundles its own Electron/Chromium, ffmpeg, fluidsynth, ONNX runtime, and
# Python runtime — only the system libraries those binaries dlopen/link
# against at runtime need to be supplied via extraPkgs, mirroring
# .packages/apt.txt in the app repo plus what Electron's Chromium needs
# (verified against `ldd` on the extracted feedback, slopsmith-vst-host,
# and slopsmith_audio.node binaries).
#
# To bump the version: update `version`/`src` below, then run
#   nix-prefetch-url --type sha256 <url>
# and paste the resulting hash (nix32, as returned) into `hash`
# (or convert with `nix hash to-sri --type sha256 <hash>`).
{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "feedback-desktop";
  version = "0.3.0-nightly.20260722";

  src = fetchurl {
    url = "https://github.com/got-feedback/feedBack-desktop/releases/download/nightly/feedback-0.3.0-x86_64.AppImage";
    hash = "sha256-5VvadJ26XQa+MjgFW8tnmA4Bzjc6ScMUpL8uEeGW7/Y=";
  };

  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = pkgs: with pkgs; [
    # Electron/Chromium runtime deps
    glib
    nss
    nspr
    dbus
    at-spi2-atk
    at-spi2-core
    atk
    cups
    gtk3
    pango
    cairo
    mesa
    expat
    libxkbcommon
    systemd
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxcb

    # JUCE audio engine + VST sandbox host — matches .packages/apt.txt
    # in the app repo
    alsa-lib
    libjack2
    fontconfig
    freetype
    libxcursor
    libxinerama
    libxi
    libxscrnsaver
    libxtst
    curl
    stdenv.cc.cc.lib
  ];

  extraInstallCommands = ''
    install -m 444 -D ${appimageContents}/feedback.desktop \
      $out/share/applications/feedback-desktop.desktop
    substituteInPlace $out/share/applications/feedback-desktop.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}' \
      --replace-fail 'Icon=feedback' 'Icon=${pname}'

    install -m 444 -D \
      ${appimageContents}/usr/share/icons/hicolor/512x512/apps/feedback.png \
      $out/share/icons/hicolor/512x512/apps/feedback-desktop.png
  '';

  meta = {
    description = "fee[dB]ack desktop app with integrated audio engine, VST hosting, and amp modeling";
    homepage = "https://github.com/got-feedback/feedBack-desktop";
    license = lib.licenses.agpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "feedback-desktop";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}