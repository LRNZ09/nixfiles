# Shared nix-darwin and home-manager modules for the owner's Macs.
#
# This flake builds no system itself. A private flake takes it as an input and builds each Mac from
# darwinModules.default and homeModules.default, plus its own host files. It also uses this flake's
# nixpkgs, nix-darwin and home-manager inputs, so both flakes share one set of pins.
# Nix sees only files that git tracks. Run git add first.
{
  description = "Shared nix-darwin and home-manager modules for the owner's Macs";

  inputs = {
    # Since 26.11, nixpkgs has no -darwin channel. See doc/release-notes/rl-2611.section.md in NixOS/nixpkgs at release-26.11.
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    # The home-manager release that matches nixpkgs, with nixpkgs followed so there is one nixpkgs.
    # Sources, in nix-community/home-manager at release-26.11: docs/manual/nix-flakes/nix-darwin.md
    # (input and darwinModules.home-manager) and docs/manual/nix-flakes.md (follows).
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, nix-darwin, home-manager, ... }: {
    darwinModules.default = {
      imports = [
        ./modules/macos.nix
        ./modules/homebrew.nix
        ./modules/shells.nix
      ];
    };
    homeModules.default = ./home;

    checks = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (system: {
      guard = import ./checks/guard.nix {
        pkgs = nixpkgs.legacyPackages.${system};
        inherit home-manager;
      };
      modules = import ./checks/modules.nix {
        pkgs = nixpkgs.legacyPackages.${system};
        inherit self nix-darwin home-manager;
      };
    });
  };
}
