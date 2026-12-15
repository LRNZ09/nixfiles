# Fish: ~/.config/fish. plugin-git from nixpkgs is the only plugin, with no plugin manager.
# Each file in ./fish/conf.d goes to ~/.config/fish/conf.d. Fish runs those files in name
# order, before config.fish: brew.fish runs before nix.fish, as fish-brew's file did.
#
# Option sources, all in nix-community/home-manager at release-26.11:
#   programs.fish (plugins, shellInit, interactiveShellInit, functions): modules/programs/fish.nix.
#   xdg.configFile.<name>.source: modules/misc/xdg/default.nix.
{ lib, pkgs, ... }:
{
  programs.fish = {
    enable = true;
    plugins = [
      {
        name = "plugin-git";
        src = pkgs.fishPlugins.plugin-git.src;
      }
    ];

    shellInit = ''
      # Added by OrbStack: command-line tools and integration
      # This won't be added again if you remove it.
      source ~/.orbstack/shell/init2.fish 2>/dev/null || :
      set -gx PATH $HOME/.local/bin $PATH

      set -gx HOMEBREW_NO_ENV_HINTS 1
      # npm and npx take only releases at least 7 days old, like agents.toml's
      # minimum_release_age (skills such as modern-web-guidance run `npx …@latest`).
      # An env var, not ~/.npmrc, because npm writes login tokens there.
      set -gx npm_config_min_release_age 7
    '';
    interactiveShellInit = "fastfetch";

    functions.gfu = {
      description = "git commit and push all the way";
      body = "git commit --all --amend --no-edit --no-verify; git push --force-with-lease --no-verify";
    };
  };

  xdg.configFile = lib.mapAttrs' (
    name: _: lib.nameValuePair "fish/conf.d/${name}" { source = ./fish/conf.d/${name}; }
  ) (builtins.readDir ./fish/conf.d);
}
