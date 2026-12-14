# Every module of this flake, loaded into a placeholder Mac and evaluated, so a broken module fails CI
# before a switch does. CI runs on Linux, which cannot build a Mac system, so the check builds nothing
# of it: it only forces the system's derivation path, which evaluates every module.
# builtins.seq forces that path without making the check depend on the Mac system's build.
{
  pkgs,
  self,
  nix-darwin,
  home-manager,
}:
let
  mac = nix-darwin.lib.darwinSystem {
    modules = [
      self.darwinModules.default
      home-manager.darwinModules.home-manager
      {
        nixpkgs.hostPlatform = "aarch64-darwin";
        system.primaryUser = "ci";
        system.stateVersion = 7;
        users.users.ci.home = "/Users/ci";
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.ci = {
          imports = [ self.homeModules.default ];
          home.stateVersion = "26.11";
        };
      }
    ];
  };
in
pkgs.runCommand "modules" { } (builtins.seq mac.config.system.build.toplevel.drvPath "touch $out")
