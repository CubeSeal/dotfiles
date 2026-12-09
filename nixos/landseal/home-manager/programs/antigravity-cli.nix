# vim: set tabstop=2 shiftwidth=2 expandtab:
{ pkgs, inputs, ... }:
{
  programs.antigravity-cli = {
    enable = true;
    # Point at the flake's package on both hosts (nixpkgs-stable on steambox
    # lacks pkgs.antigravity-cli, and this keeps both hosts on the same build
    # as ai/antigravity/server.nix).
    package = inputs.antigravity-cli.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
}
