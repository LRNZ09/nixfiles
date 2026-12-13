# Orders the nix folders on PATH for Nix's fish: nix-darwin's profiles first, in
# the order nix-darwin gives zsh and bash. On a Mac without Nix it does nothing.
test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish; or return
source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish

# nix and darwin-rebuild then come from the switched system, not from the
# installer's profile. fish_add_path skips a folder that does not exist.
fish_add_path --global --move --path $HOME/.nix-profile/bin /etc/profiles/per-user/$USER/bin /run/current-system/sw/bin
