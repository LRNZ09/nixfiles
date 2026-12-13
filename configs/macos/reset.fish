# The old Mac's settings that the record left out, set back to their factory
# values. nixfiles holds the settings I keep: modules/macos.nix, and
# home/macos.nix for the -currentHost ones. The private flake's Host file
# holds the per-host keys. This file deletes the keys for the other settings
# the old Mac had changed, and macOS then uses its factory value for each one.
#
# Opt-in: run it only on a Mac that is already set up, and only after I say
# OK. Quit Mail, Calendar, Music and Messages first, or they may write their
# old values back when they quit:
#   fish configs/macos/reset.fish
# The last four lines restart the Dock, Finder, the menu bar and Control
# Center. Then switch nixfiles again, and log out and back in once: the
# keyboard settings need it.
#
# Mail's lines need Full Disk Access for the terminal, as a nixfiles switch does.
# Safari has no line here, because the record keeps all its settings.
# defaults delete fails on a key that is not set, so the block hides errors.
# That also hides a missing Full Disk Access, so give it first.
#
# The comment on each line names the old Mac's setting that the line undoes.

begin
    # --- Appearance and windows
    defaults delete -g AppleInterfaceStyle  # Use Dark appearance
    defaults delete -g AppleIconAppearanceTheme  # Set icon and widget style to Dark
    defaults delete -g NSGlassDiffusionSetting  # Use Tinted Liquid Glass instead of Clear
    defaults delete -g NSInitialToolTipDelay  # Show tooltips after 1.5 seconds (hidden preference)

    # --- Keyboard and text input
    defaults delete -g InitialKeyRepeat  # Delay before a held key starts repeating
    defaults delete -g KeyRepeat  # Key repeat rate while a key is held down
    defaults delete -g AppleKeyboardUIMode  # Keyboard navigation: Tab moves focus between all controls

    # --- Keyboard shortcuts
    defaults delete com.apple.Siri KeyboardShortcutSAE  # Siri keyboard shortcut: press the right Command key twice

    # --- Sound
    defaults delete -g com.apple.sound.beep.sound  # Use Bottle as the alert sound

    # --- Mouse and scrolling
    defaults delete -g com.apple.mouse.scaling  # Set mouse tracking speed
    defaults delete -g com.apple.mouse.doubleClickThreshold  # Faster double-click speed
    defaults delete -g com.apple.scrollwheel.scaling  # Set mouse scrolling speed
    defaults delete -g com.apple.springing.delay  # Shorter spring-loading delay when dragging onto folders

    # --- Dock, Mission Control and hot corners
    defaults delete com.apple.dock autohide  # Hide the Dock automatically
    defaults delete com.apple.dock autohide-time-modifier  # Set Dock show and hide animation duration (hidden setting)
    defaults delete com.apple.dock tilesize  # Set Dock icon size to 80
    defaults delete com.apple.dock largesize  # Set magnified Dock icon size to 82
    defaults delete com.apple.dock showhidden  # Show hidden apps with translucent Dock icons (hidden setting)
    defaults delete com.apple.dock wvous-bl-corner  # Bottom-left hot corner shows the Desktop

    # --- Desktop and window tiling
    defaults delete com.apple.WindowManager EnableStandardClickToShowDesktop  # Click wallpaper to show desktop only in Stage Manager
    defaults delete com.apple.WindowManager EnableTiledWindowMargins  # No gaps between tiled windows

    # --- Menu bar and Control Center
    defaults -currentHost delete com.apple.controlcenter WiFi  # Hide Wi-Fi from the menu bar
    defaults -currentHost delete com.apple.controlcenter FocusModes  # Never show Focus in the menu bar
    defaults -currentHost delete com.apple.controlcenter NowPlaying  # Never show Now Playing in the menu bar
    defaults delete com.apple.TextInputMenu visible  # Hide the Input menu in the menu bar
    defaults delete com.apple.systemuiserver 'NSStatusItem VisibleCC com.apple.menuextra.TimeMachine'  # Show Time Machine in the menu bar

    # --- Finder
    defaults delete com.apple.finder FXPreferredViewStyle  # Use Gallery view for new Finder windows
    defaults delete com.apple.finder FXPreferredGroupBy  # Group items by Kind in Finder windows
    defaults delete com.apple.finder NewWindowTarget  # New Finder windows open the Computer view

    # --- Screenshots
    defaults delete com.apple.screencapture target  # Copy screenshots to the clipboard instead of saving files
    defaults delete com.apple.screencapture show-thumbnail  # Do not show the floating thumbnail after a screenshot

    # --- Screen saver
    defaults -currentHost delete com.apple.screensaver showClock  # Show a clock on the screen saver

    # --- Sharing
    defaults delete com.apple.sharingd DiscoverableMode  # AirDrop accepts files from everyone, not only contacts

    # --- Mail
    defaults delete com.apple.mail ShowReplyToHeader  # Show the Reply-To field in new Mail messages
    defaults delete com.apple.mail ShowPriorityControl  # Show the priority control in new Mail messages
    defaults delete com.apple.mail ShowComposeFormatInspectorBar  # Show the format bar in Mail compose windows

    # --- Calendar
    defaults delete com.apple.iCal 'TimeZone support enabled'  # Turn on time zone support in Calendar
    defaults delete com.apple.iCal 'first minute of day time range'  # Calendar day starts at midnight
    defaults delete com.apple.iCal 'last minute of day time range'  # Calendar day ends at midnight

    # --- Music
    defaults delete com.apple.Music allow-half-stars  # Allow half-star song ratings in Music

    # --- Other apps
    defaults delete com.apple.MobileSMS DeleteVerificationCodes  # Delete verification codes from Messages after AutoFill uses them
    defaults delete com.apple.archiveutility dearchive-move-after  # Move the archive to the Trash after Archive Utility expands it
    defaults delete com.apple.archiveutility dearchive-move-after-location  # Archive Utility menu choice: after expanding, move archive to Trash
end 2>/dev/null

# --- Not reset here. A delete would not give the factory value, or would
# remove more than the old line set, so undo these in System Settings.
# Keep what the record keeps: Spotlight's Cmd-Space off (30), the
# Switzerland region (38) and Pinyin (25).
# The numbers are lines in the old Mac's settings list.
# 25: input sources US Extended and Pinyin. Remove only US Extended. Setup
#     Assistant writes this key, and a delete removes every input source.
# 26: switch to a document's input source automatically. It adds one entry
#     to a dict that holds other input settings.
# 30, 31: Cmd-Space and Option-Cmd-Space turned off. Each adds one entry to
#     the dict that holds all keyboard shortcuts.
# 32, 33: Ctrl-1 and Ctrl-2 switch to Desktop 1 and 2. Same shortcut dict.
# 38: English language with Switzerland region formats. Setup Assistant
#     writes this key.
# 77: load the Time Machine menu bar item. The key is the list of all older
#     menu bar items.
# 95: Desktop Stacks grouped by Kind, icons sorted by Date Added. It adds
#     entries to a dict that holds other desktop view settings.

# --- Restart what reads these settings, then log out and back in once
killall Dock  # applies the Dock, hot corner and Mission Control lines
killall Finder  # applies the Finder lines
killall SystemUIServer  # applies the screenshot and menu bar lines
killall ControlCenter  # applies the Control Center lines
