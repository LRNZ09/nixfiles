# Homebrew entries that every Mac gets.
# Each Mac adds its own entries in its Host file, in the private flake.
# Option source: modules/homebrew.nix in nix-darwin/nix-darwin at nix-darwin-26.11.
{
  homebrew = {
    enable = true;

    # "check" (Lorenzo's choice, 2026-12-13): before activation, nix-darwin runs a bare
    # brew bundle cleanup against the Brewfile these files build. If anything installed is
    # not listed here (formula, cask, tap or App Store app), the whole switch stops and
    # changes nothing. Add the package here, or remove it by hand, then switch again.
    # "uninstall" would remove such packages; "zap" would also delete their data.
    onActivation.cleanup = "check";

    taps = [
      # My own tap, so all of it is trusted
      {
        name = "beautifoo/tap";
        trusted = true;
      }
      "incoai/tap"
      "teamookla/speedtest"
    ];

    brews = [
      # Simple, modern, secure file encryption
      "age"
      # Plugin for encrypting files with age and PIV tokens such as YubiKeys
      "age-plugin-yubikey"
      # Markdown‑native Task Manager & Kanban visualizer for any Git repository
      "backlog-md"
      # Clone of cat(1) with syntax highlighting and Git integration
      "bat"
      # Bash Automated Testing System
      "bats-core"
      # Implementation of the DNS protocols
      "bind"
      # Toolchain of the web
      "biome"
      # Secure and free password manager for all of your devices
      "bitwarden-cli"
      # Dependency manager for Cocoa projects
      "cocoapods"
      # Defines a standard way of committing rules and communicating it
      "commitizen"
      # GNU File, Shell, and Text utilities
      "coreutils"
      # Apjanke's fork of the classic cowsay project
      "cowsay"
      # Like neofetch, but much faster because written mostly in C
      "fastfetch"
      # Simple, fast and user-friendly alternative to find
      "fd"
      # Play, record, convert, and stream select audio and video codecs
      "ffmpeg"
      # Infamous electronic fortune-cookie generator
      "fortune"
      # GitHub command-line tool
      "gh"
      # Interpreter for PostScript and PDF
      "ghostscript"
      # Distributed revision control system
      "git"
      # Git credential helper that authenticates in browser using OAuth
      "git-credential-oauth"
      # Git extension for versioning large files
      "git-lfs"
      # Audit git repos for secrets
      "gitleaks"
      # GNU Privacy Guard (OpenPGP)
      "gnupg"
      # Popular GNU data compression program
      "gzip"
      # Improved top (interactive process viewer)
      "htop"
      # Tools and libraries to manipulate images in select formats
      "imagemagick"
      # Update of iperf: measures TCP, UDP, and SCTP bandwidth
      "iperf3"
      # Lightweight and flexible command-line JSON processor
      "jq"
      # Fast and powerful Git hooks manager for any type of projects
      "lefthook"
      # Rainbows and unicorns in your console!
      "lolcat"
      # Fast, flexible, config-based cli for linting Markdown/CommonMark files
      "markdownlint-cli2"
      # Mac App Store command-line interface
      "mas"
      # Modern and intuitive terminal-based text editor
      "micro"
      # Collection of tools that nobody wrote when UNIX was young
      "moreutils"
      # Port scanning utility for large networks
      "nmap"
      # AI agent toolkit
      "pi-coding-agent"
      # Pinentry for GPG on Mac
      "pinentry-mac"
      # PDF rendering library (based on the xpdf-3.0 code base)
      "poppler"
      # Pluggable multi-language version manager
      "proto"
      # Tools for and transforming and inspecting PDF files
      "qpdf"
      # Search tool like grep and The Silver Searcher
      "ripgrep"
      # Static analysis and lint tool, for (ba)sh scripts
      "shellcheck"
      # Autoformat shell script source code
      "shfmt"
      # Editor of encrypted files
      "sops"
      # Extraction utility for .zip compressed archives
      "unzip"
      # Executes a program periodically, showing output fullscreen
      "watch"
      # Watch files and take action when they change
      "watchman"
      # Internet file retriever
      "wget"
      # Keeps your emails, home path, login and machine name out of what you push
      "beautifoo/tap/angerona"
      # Ookla Speedtest
      {
        name = "teamookla/speedtest/speedtest";
        trusted = true;
      }
      # Local inference engine for Apple silicon, built around the model
      {
        name = "incoai/tap/splash";
        trusted = true;
      }
    ];

    casks = [
      # Stand alone ad blocker
      "adguard"
      # Display management tool
      "betterdisplay"
      # OpenAI's official ChatGPT desktop app
      "chatgpt"
      # Free app that makes your Internet safer
      "cloudflare-warp"
      # Web browser
      "firefox@developer-edition"
      # Web browser
      "google-chrome"
      # Graphically shows disk usage within a file system
      "grandperspective"
      # Free and open-source media player
      "iina"
      # Free and open-source RSS reader
      "netnewswire"
      # Knowledge base that works on top of a local folder of plain text Markdown files
      "obsidian"
      # Replacement for Docker Desktop
      "orbstack"
      # Utility to uninstall apps and remove leftover files from old/uninstalled apps
      "pearcleaner"
      # AI-powered answer engine with Personal Computer agent
      "perplexity"
      # HTTP debugging proxy
      "proxyman"
      # Control your tools with a few keystrokes
      "raycast"
      # Terminal multiplexer with persistent sessions
      "rex-app"
      # Tool that provides consistent, highly configurable symbols for apps
      "sf-symbols"
      # Team communication and collaboration software
      "slack"
      # Music streaming service
      "spotify"
      # App to switch hosts
      "switchhosts"
      # Mesh VPN based on WireGuard
      "tailscale-app"
      # Messaging app with a focus on speed and security
      "telegram"
      # Virtual machines UI using QEMU
      "utm"
      # Menu bar toolkit with keep-awake, system monitor and volume mixer
      "vorssaint"
      # Multiplayer code editor
      "zed"
    ];

    masApps = {
      "Baking Soda" = 1601151613;
      "Consent-O-Matic" = 1606897889;
      "CrystalFetch" = 6454431289;
      "Dato" = 1470584107;
      "Folder Quick Look" = 6753110395;
      "GarageBand" = 682658836;
      "HP" = 1474276998;
      "Hush" = 1544743900;
      "iMovie" = 408981434;
      "JSON Peep" = 1458969831;
      "Keynote" = 361285480;
      "Numbers" = 361304891;
      "Pages" = 361309726;
      "Plain Text Editor" = 1572202501;
      "Velja" = 1607635845;
      "Vinegar" = 1591303229;
      "Xcode" = 497799835;
    };
  };
}
