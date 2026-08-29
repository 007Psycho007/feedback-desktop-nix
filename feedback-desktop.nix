# Packages the upstream fee[dB]ack AppImage release for NixOS.

{
  lib,
  appimageTools,
  fetchurl,
  pname ? "feedback-desktop",
  version,
  url,
  hash,
}:

let
  src = fetchurl { inherit url hash; };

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
      $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}' \
      --replace-fail 'Icon=feedback' 'Icon=${pname}'

    install -m 444 -D \
      ${appimageContents}/usr/share/icons/hicolor/512x512/apps/feedback.png \
      $out/share/icons/hicolor/512x512/apps/${pname}.png
  '';

  meta = {
    description = "fee[dB]ack desktop app with integrated audio engine, VST hosting, and amp modeling";
    homepage = "https://github.com/got-feedback/feedBack-desktop";
    license = lib.licenses.agpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}