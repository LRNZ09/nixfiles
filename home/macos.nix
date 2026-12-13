# The macOS settings that only `defaults -currentHost` writes. nix-darwin has no such write (modules/macos.nix).
# On each switch, activation runs `defaults -currentHost import <domain> <plist>` once per domain,
# with a plist of the keys below.
# Home Manager does not restart Control Center or the menu bar, so these show after a logout.
# These keys are the same on every Mac. A Host file adds the keys of its own Mac to the same option.
# For a global key, a Host file uses the domain NSGlobalDomain (-g), as in home-manager's own options.
#
# Option source: targets.darwin.currentHostDefaults, in modules/targets/darwin/user-defaults/default.nix
# in nix-community/home-manager at release-26.11.
{
  targets.darwin.currentHostDefaults = {
    # --- Menu bar and Control Center
    "com.apple.controlcenter".BatteryShowPercentage = true; # Show battery percentage in the menu bar
    "com.apple.Spotlight".MenuItemHidden = true; # Hide the Spotlight icon from the menu bar

    # --- Sharing
    "com.apple.controlcenter".AirplayReceiverEnabled = false; # Turn off AirPlay Receiver on this Mac
  };
}
