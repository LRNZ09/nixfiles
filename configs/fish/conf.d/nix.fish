# Nix, with nix-darwin's profiles first on PATH, in the order nix-darwin gives
# zsh and bash. It has the same name as the file the Nix installer puts in
# Homebrew fish's conf.d (/opt/homebrew/etc/fish/conf.d/nix.fish), so fish runs
# this one instead. On a Mac without Nix it does nothing.
test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish; or return
source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish

# nix and darwin-rebuild then come from the switched system, not from the
# installer's profile. fish_add_path skips a folder that does not exist.
fish_add_path --global --move --path $HOME/.nix-profile/bin /etc/profiles/per-user/$USER/bin /run/current-system/sw/bin
