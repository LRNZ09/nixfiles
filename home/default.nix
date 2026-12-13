# Shared home-manager settings for the owner's Macs: homeModules.default.
# A private flake imports it for a user, next to the Host file of that Mac.
# This module sets no home.stateVersion. Each Host file sets it.
{
  imports = [
    ./activation.nix
    ./fish.nix
    ./ghostty.nix
    ./git.nix
    ./live-links.nix
    ./macos.nix
  ];

  # No apps here, so no Home Manager Apps folder in ~/Applications.
  # It is on by default for stateVersion 25.11 and later.
  # Source: modules/targets/darwin/copyapps.nix in nix-community/home-manager at release-26.11.
  targets.darwin.copyApps.enable = false;
}
