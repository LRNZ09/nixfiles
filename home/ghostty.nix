# Ghostty: home-manager writes ~/.config/ghostty/config.
# package is null: Homebrew installs Ghostty as a cask (modules/homebrew.nix), so home-manager installs none.
#
# Option source: programs.ghostty (settings) in modules/programs/ghostty.nix
# in nix-community/home-manager at release-26.11.
{
  programs.ghostty = {
    enable = true;
    package = null;

    settings = {
      shell-integration = "fish";
      shell-integration-features = "sudo,title,ssh-terminfo,ssh-env";
      window-save-state = "always";

      # Optional per-machine overrides. The ? prefix makes a missing target exit 0
      # with no diagnostic, while a present one still loads and still wins on
      # precedence. The config file itself must stay loadable even when
      # local.ghostty is absent.
      config-file = "?~/.config/ghostty/local.ghostty";
    };
  };
}
