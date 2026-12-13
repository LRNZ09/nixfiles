# Lists Nix's fish in /etc/shells, so chsh accepts it as a login shell.
# With home-manager.useUserPackages = true, which the Host file must set, home-manager's fish module
# installs fish into the user profile (/etc/profiles/per-user/<user>/bin/fish). Without it, that path does not exist.
# nix-darwin does not manage the admin user's login shell, so run chsh once by hand.
#
# Option source: modules/system/shells.nix in nix-darwin/nix-darwin at nix-darwin-26.11.
# It writes /etc/shells with the macOS default shells plus the ones listed here.
# It aborts activation if an existing /etc/shells has an unknown hash (see knownSha256Hashes there).
{ config, ... }:
{
  environment.shells = [ "/etc/profiles/per-user/${config.system.primaryUser}/bin/fish" ];
}
