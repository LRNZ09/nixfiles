# The work-term guard's hooks, tested against the git config that home/git.nix renders.
# It renders the module for a throwaway user, with nixpkgs' gitleaks in the hooks,
# and runs bin/gitleaks-hooks.bats on the result and on this repo's own pre-push script.
{ pkgs, home-manager }:
let
  guard = home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      ../home/git.nix
      {
        home.username = "guard";
        home.homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/guard" else "/home/guard";
        home.stateVersion = "26.11";
        nixfiles.gitleaks = "${pkgs.gitleaks}/bin/gitleaks";
      }
    ];
  };
in
pkgs.runCommand "guard"
  {
    nativeBuildInputs = [
      pkgs.bats
      pkgs.git
      pkgs.gitleaks
    ];
    GUARD_CONFIG = guard.config.xdg.configFile."git/config".source;
    PUSH_SCRIPT = ../.lefthook/pre-push/gitleaks.sh;
  }
  ''
    bats ${../bin/gitleaks-hooks.bats}
    touch $out
  ''
