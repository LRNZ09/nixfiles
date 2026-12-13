# macOS settings for every Mac. Ported from the full configs/macos/defaults.fish that dotconfigs had before 2026-12-13.
# The comment after each option is the comment from that script.
#
# Option sources, all in nix-darwin/nix-darwin at nix-darwin-26.11:
#   system.defaults.<domain>.<key>: modules/system/defaults/*.nix. Typed, so a build checks the value.
#   system.defaults.CustomUserPreferences: modules/system/defaults/CustomPreferences.nix. Any domain and key, no check.
#   How both are written: modules/system/defaults-write.nix.
#   networking.applicationFirewall: modules/networking/applicationFirewall.nix.
#
# On each switch, activation runs `defaults write` as system.primaryUser (set in the host file).
# It never runs `defaults delete`. Removing a line here does not undo the setting on a Mac.
# Quit Safari, Mail, Calendar and Music before a switch.
# Safari's and Mail's lines need Full Disk Access for the terminal.
# Activation runs with set -e. If one defaults write fails, the switch stops there.
# The later defaults, the Dock restart, the firewall, Homebrew and home-manager then do not run.
# After the first switch, log out and back in once: the keyboard, quote and language settings need it.
#
# The -currentHost lines stay here as comments only. nix-darwin has no -currentHost write
# (open issue: https://github.com/nix-darwin/nix-darwin/issues/1721).
# home-manager writes them, through targets.darwin.currentHostDefaults.
# home/macos.nix has the keys for every Mac. The private flake's Host file adds the keys of one Mac.
{ ... }:
{
  system.defaults = {
    # --- Appearance and windows
    NSGlobalDomain.AppleScrollerPagingBehavior = true; # Click in the scroll bar jumps to the clicked spot
    NSGlobalDomain.AppleWindowTabbingMode = "always"; # Always prefer tabs when opening documents
    CustomUserPreferences.NSGlobalDomain.NSCloseAlwaysConfirmsChanges = true; # Ask to keep changes when closing documents

    # --- Keyboard and text input
    CustomUserPreferences.NSGlobalDomain.KB_DoubleQuoteOption = "\"abc\""; # Double quote style set to straight quotes in Keyboard settings
    CustomUserPreferences.NSGlobalDomain.KB_SingleQuoteOption = "'abc'"; # Single quote style set to straight quotes in Keyboard settings
    CustomUserPreferences.NSGlobalDomain.NSUserQuotesArray = [ "\"" "\"" "'" "'" ]; # Smart quote substitution inserts straight quotes
    # Not set, -currentHost: com.apple.keyboard.modifiermapping.5426-614-0 in the global domain.
    # One external keyboard model: swap Option and Command, fn does nothing.
    # system.keyboard.* does not match: it maps the keys on every keyboard (modules/system/keyboard.nix).

    # --- Language and region
    CustomUserPreferences.NSGlobalDomain.AppleLanguages = [ "en-US" "de-CH" "fr-CH" "it-CH" "zh-Hans-CH" ]; # Preferred languages: English, German, French, Italian, Simplified Chinese

    # --- Sound
    NSGlobalDomain."com.apple.sound.beep.feedback" = 1; # Play feedback sound when volume is changed

    # --- Mouse and scrolling
    CustomUserPreferences.NSGlobalDomain."com.apple.mouse.linear" = true; # Turn off mouse pointer acceleration

    # --- Dock, Mission Control and hot corners
    dock.magnification = true; # Magnify Dock icons on hover
    dock.minimize-to-application = true; # Minimize windows into their app icon
    dock.mru-spaces = false; # Do not rearrange Spaces by most recent use
    dock.expose-group-apps = true; # Group windows by app in Mission Control

    # --- Menu bar and Control Center
    menuExtraClock.IsAnalog = true; # Show an analog clock in the menu bar
    # Not set, -currentHost: com.apple.controlcenter BatteryShowPercentage = true.
    # Show battery percentage in the menu bar.
    # controlcenter.BatteryShowPercentage writes ByHost/com.apple.controlcenter.plist, with no hardware UUID.
    # That is not the file -currentHost writes.
    # Not set, -currentHost: com.apple.Spotlight MenuItemHidden = true.
    # Hide the Spotlight icon from the menu bar.
    CustomUserPreferences."com.apple.Siri".StatusMenuVisible = false; # Hide the Siri icon in the menu bar

    # --- Finder
    NSGlobalDomain.AppleShowAllExtensions = true; # Show all filename extensions
    finder.AppleShowAllFiles = true; # Show hidden files in Finder
    finder.FXDefaultSearchScope = "SCcf"; # Search the current folder by default
    finder.FXRemoveOldTrashItems = true; # Remove items from the Trash after 30 days
    finder.ShowHardDrivesOnDesktop = true; # Show internal hard disks on the desktop
    finder.ShowMountedServersOnDesktop = true; # Show connected servers on the desktop
    finder.ShowPathbar = true; # Show the path bar in Finder windows
    finder._FXShowPosixPathInTitle = true; # Show the full folder path in the Finder title bar
    finder._FXSortFoldersFirst = true; # Keep folders on top when sorting by name in windows
    finder._FXSortFoldersFirstOnDesktop = true; # Keep folders on top when sorting on the desktop
    finder._FXEnableColumnAutoSizing = true; # Auto-size column widths in Finder column view
    CustomUserPreferences."com.apple.finder".QLHidePanelOnDeactivate = true; # Hide the Quick Look panel when Finder is not active
    desktopservices.DSDontWriteNetworkStores = true; # Do not create .DS_Store files on network volumes

    # --- Screenshots
    # screencapture.target writes the older key "target", so the new key goes here.
    CustomUserPreferences."com.apple.screencapture"."target-screenshot" = "clipboard"; # Copy screenshots to the clipboard (per-type key in newer macOS)
    CustomUserPreferences."com.apple.screencapture".showsClicks = true; # Show mouse clicks in screen recordings

    # --- Sharing
    # Not set, -currentHost: com.apple.controlcenter AirplayReceiverEnabled = false.
    # Turn off AirPlay Receiver on this Mac.

    # --- Safari
    CustomUserPreferences."com.apple.Safari".ShowFullURLInSmartSearchField = true; # Show the full website address in the Safari address bar
    CustomUserPreferences."com.apple.Safari".AlwaysShowTabBar = true; # Always show the Safari tab bar, even with one tab
    CustomUserPreferences."com.apple.Safari".NewTabBehavior = 1; # Safari new tabs open with an empty page
    CustomUserPreferences."com.apple.Safari".AlwaysRestoreSessionAtLaunch = true; # Safari opens with the windows from the last session
    CustomUserPreferences."com.apple.Safari".ExcludePrivateWindowWhenRestoringSessionAtLaunch = true; # Restore only non-private windows when Safari opens
    CustomUserPreferences."com.apple.Safari".AutoOpenSafeDownloads = false; # Do not open safe files automatically after Safari downloads them
    CustomUserPreferences."com.apple.Safari".ReadingListSaveArticlesOfflineAutomatically = true; # Save Reading List articles for offline reading automatically
    CustomUserPreferences."com.apple.Safari".IncludeDevelopMenu = true; # Show the Develop menu in Safari
    CustomUserPreferences."com.apple.Safari.SandboxBroker".ShowDevelopMenu = true; # Show the Safari Develop menu (sandbox helper copy of the setting)
    CustomUserPreferences."com.apple.Safari".WebKitDeveloperExtrasEnabledPreferenceKey = true; # Enable Web Inspector in Safari pages (legacy key)
    CustomUserPreferences."com.apple.Safari"."WebKitPreferences.developerExtrasEnabled" = true; # Enable Web Inspector in Safari pages
    CustomUserPreferences."com.apple.Safari".PrintHeadersAndFooters = false; # Do not print headers and footers from Safari
    CustomUserPreferences."com.apple.Safari".WebKitShouldPrintBackgroundsPreferenceKey = true; # Print web page backgrounds from Safari (legacy key)
    CustomUserPreferences."com.apple.Safari"."WebKitPreferences.shouldPrintBackgrounds" = true; # Print web page backgrounds from Safari
    CustomUserPreferences."com.apple.Safari".WebKitDefaultTextEncodingName = "utf-8"; # Use UTF-8 as the Safari default text encoding (legacy key)
    CustomUserPreferences."com.apple.Safari"."WebKitPreferences.defaultTextEncodingName" = "utf-8"; # Use UTF-8 as the Safari default text encoding

    # --- Mail
    CustomUserPreferences."com.apple.mail".SendFormat = "Plain"; # Compose Mail messages in plain text instead of rich text
    CustomUserPreferences."com.apple.mail".ConversationViewSortDescending = true; # Show the most recent message at the top of Mail conversations
    CustomUserPreferences."com.apple.mail".ShouldShowUnreadMessagesInBold = true; # Show unread Mail messages in bold
    CustomUserPreferences."com.apple.mail".ShowBccHeader = 1; # Show the Bcc field in new Mail messages

    # --- Calendar
    CustomUserPreferences."com.apple.iCal".CALPrefOverlayCalendarIdentifier = "chinese"; # Show the Chinese calendar as an alternate calendar in Calendar
    CustomUserPreferences."com.apple.iCal"."Show heat map in Year View" = true; # Show events as a heat map in Calendar Year view

    # --- Music
    CustomUserPreferences."com.apple.Music".eqEnabled = true; # Turn on the Music equalizer
    CustomUserPreferences."com.apple.Music".eqName = "Loudness"; # Use the Loudness equalizer preset in Music
    CustomUserPreferences."com.apple.Music".losslessEnabled = true; # Turn on Lossless audio in Music
    CustomUserPreferences."com.apple.Music".preferredDownloadAudioQuality = 20; # Download Music songs at the highest lossless quality tier

    # --- Other apps
    CustomUserPreferences."com.apple.QuickTimePlayerX".MGRecordingCompressionPresetIdentifier = "MGCompressionPresetMaximumQuality"; # Record in QuickTime Player at Maximum quality instead of High
    CustomUserPreferences."com.apple.DiskUtility".SidebarShowAllDevices = true; # Show all devices, not only volumes, in the Disk Utility sidebar
    CustomUserPreferences."com.apple.dt.Xcode".IDEFileExtensionDisplayMode = 1; # Show all file extensions in Xcode navigators
  };

  # --- Firewall, on every Mac. Signed apps stay allowed; any other program that
  # listens makes macOS ask once whether to allow incoming connections.
  # Activation runs socketfilterfw --setglobalstate on, as root.
  networking.applicationFirewall.enable = true; # Turn on the application firewall

  # --- Restarts. Activation restarts the Dock when any dock option is set (modules/system/defaults-write.nix).
  # That covers the Dock, hot corner and Mission Control lines.
  # It does not restart Finder, SystemUIServer or ControlCenter. Their lines apply after the next log in.
}
