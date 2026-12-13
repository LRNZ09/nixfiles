# The macOS settings that nix-darwin cannot write: the four per-host keys,
# which only defaults -currentHost writes. nix-darwin writes every other
# setting I keep, and turns the firewall on, from modules/macos.nix in
# nixfiles on each switch.
#
# Run it once on each Mac, after the first switch:
#   fish configs/macos/defaults.fish
# The last two lines restart the menu bar and Control Center. Then log out
# and back in once: the keyboard line needs it.
#
# The Razer line acts only while that keyboard model (vendor 5426, product
# 614) is connected.

# --- Keyboard and text input
defaults -currentHost write -g com.apple.keyboard.modifiermapping.5426-614-0 -array '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771302</integer><key>HIDKeyboardModifierMappingSrc</key><integer>30064771303</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771299</integer><key>HIDKeyboardModifierMappingSrc</key><integer>30064771298</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771072</integer><key>HIDKeyboardModifierMappingSrc</key><integer>280379760050179</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771303</integer><key>HIDKeyboardModifierMappingSrc</key><integer>30064771302</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771298</integer><key>HIDKeyboardModifierMappingSrc</key><integer>30064771299</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771072</integer><key>HIDKeyboardModifierMappingSrc</key><integer>1095216660483</integer></dict>'  # One external keyboard model: swap Option and Command, fn does nothing

# --- Menu bar and Control Center
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true  # Show battery percentage in the menu bar
defaults -currentHost write com.apple.Spotlight MenuItemHidden -bool true  # Hide the Spotlight icon from the menu bar

# --- Sharing
defaults -currentHost write com.apple.controlcenter AirplayReceiverEnabled -bool false  # Turn off AirPlay Receiver on this Mac

# --- Restart what reads these settings, then log out and back in once
killall SystemUIServer  # applies the Spotlight menu bar line
killall ControlCenter  # applies the battery and AirPlay lines
