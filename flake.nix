{
  description = "NixOS packaging for fee[dB]ack desktop (wraps the upstream prebuilt AppImage)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      packages.${system} = {
        feedback-desktop = pkgs.callPackage ./feedback-desktop.nix {
          version = "0.3.0-alpha.1";
          url = "https://github.com/got-feedback/feedBack-desktop/releases/download/v0.3.0-alpha.1/feedback-0.3.0-x86_64.AppImage";
          hash = "sha256-vq8IqVE6uXr7SUMndAbxWEuGxq1PWnAsFkZxKmANX4M=";
        };

        feedback-desktop-unstable = pkgs.callPackage ./feedback-desktop.nix {
          pname = "feedback-desktop-unstable";
          version = "0.3.0-nightly.20260722";
          url = "https://github.com/got-feedback/feedBack-desktop/releases/download/nightly/feedback-0.3.0-x86_64.AppImage";
          hash = "sha256-5VvadJ26XQa+MjgFW8tnmA4Bzjc6ScMUpL8uEeGW7/Y=";
        };

        default = self.packages.${system}.feedback-desktop;
      };

      apps.${system} = {
        feedback-desktop = {
          type = "app";
          program = "${self.packages.${system}.feedback-desktop}/bin/feedback-desktop";
        };
        feedback-desktop-unstable = {
          type = "app";
          program = "${self.packages.${system}.feedback-desktop-unstable}/bin/feedback-desktop-unstable";
        };
        default = self.apps.${system}.feedback-desktop;
      };
    };
}