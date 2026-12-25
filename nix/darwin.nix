{
  pkgs,
  secretsPath,
  ...
}:

let
  home = "/Users/nik";
  configDir = "${home}/dotfiles";
  appicon = name: {
    path = "/Applications/${name}.app";
    icon = "${configDir}/macos/icons/${name}.icns";
  };
in
{
  # Disable management of the nix installation via nix-darwin since I'm using Determinate Nix
  nix.enable = false;

  sops = {
    defaultSopsFile = "${secretsPath}/secrets.yaml";
    age.keyFile = "${home}/.config/sops/age/keys.txt";

    # Disable automatic key generation
    age.sshKeyPaths = [ ];
    gnupg.sshKeyPaths = [ ];
  };

  # Create sourcings for zsh and fish
  programs.zsh.enable = true;
  programs.fish.enable = true;

  users.users.nik.home = home;

  # Your Terminal emulator might need Full Disk Access to change icons for all applications
  environment.customIcons = {
    enable = true;
    icons = map appicon [
      "calibre"
      "ImageOptim"
      "kitty"
      "LogSeq"
      "Microsoft Excel"
      "Microsoft OneNote"
      "Microsoft Teams"
      "Microsoft Word"
      "Missive"
      "Notion Calendar"
      "Spotify"
      "Telegram"
      "Visual Studio Code"
    ];
  };

  system.primaryUser = "nik";

  # Enable Touch ID for sudo
  security.pam.services.sudo_local = {
    enable = true;
    touchIdAuth = true;
    reattach = true; # Fixes Touch ID for sudo inside tmux and screen
  };

  system.defaults.finder = {
    FXPreferredViewStyle = "Nlsv"; # Always open everything in list view
    ShowStatusBar = true; # Show status bar
    ShowPathbar = true; # Show path bar
    _FXSortFoldersFirst = true; # Keep folders on top when sorting by name
    FXEnableExtensionChangeWarning = false; # Disable the warning when changing a file extension
    FXDefaultSearchScope = "SCcf"; # When performing a search, search the current folder by default
  };

  system.defaults.trackpad = {
    Clicking = true; # Enable tap to click
    TrackpadThreeFingerDrag = true; # Enable three finger drag
  };

  system.defaults.NSGlobalDomain = {
    # Enable key repeat when pressing and holding a key and set a fast repeat rate
    ApplePressAndHoldEnabled = false;
    InitialKeyRepeat = 16;
    KeyRepeat = 2;

    AppleShowAllExtensions = true; # Show all filename extensions in Finder

    AppleSpacesSwitchOnActivate = false; # Disable switching to a space when an application is activated
  };

  system.activationScripts.postActivation = {
    text = ''
      # Set default shell to fish
      sudo chsh -s /run/current-system/sw/bin/fish nik

      # Run the following script as user nik
      sudo -i -u nik bash <<'EOF'

        # Disable 'Select the previous input source', because I use Ctrl + Space in Tmux
        defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 '<dict><key>enabled</key><false/></dict>'

        # Disable 'Show Spotlight search', because I use Cmd + Space for Raycast
        defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 '<dict><key>enabled</key><false/></dict>'

        # Activate settings so we don't have to restart
        /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

        # Install keyboard shortcuts
        ${pkgs.bun}/bin/bun run --cwd=${configDir}/macos/karabiner/ build
        ${pkgs.bun}/bin/bun run --cwd=${configDir}/macos/phoenix/ build

        # Configure Final Cut to enable timeline rendering during playback
        defaults write com.apple.FinalCut FFSuspendBGOpsDuringPlay 0

        # Always keep these apps in light mode
        defaults write com.apple.mail NSRequiresAquaSystemAppearance -bool yes

        # Configure Apple Mail
        defaults write com.apple.mail ShowCcHeader 0
        defaults write com.apple.mail EnableContactPhotos 1
        defaults write com.apple.mail NSFont SFPro-Regular
        defaults write com.apple.mail NSFontSize 12

        # Disable autoupgrade - Use `brew cu -aqy` to upgrade apps
        defaults write com.DanPristupov.Fork SUEnableAutomaticChecks -bool false
        defaults write com.proxyman.NSProxy isUsingSystemStatusBar -bool false
        defaults write com.proxyman.NSProxy shouldShowUpdatePopup -bool false

      EOF
    '';
  };

  homebrew = {
    enable = true;

    onActivation = {
      # `zap` will move related files of apps that are removed to the trash
      cleanup = "zap";
      # This will force an overwrite of apps already present
      extraFlags = [ "--force" ];
    };

    taps = [
      # Upgrade casks with `brew cu -aqy`
      "buo/cask-upgrade"
    ];

    brews = [
      "gnupg" # Although we already have it in home-manager, this gpg binary is the only one that Fork can find
      "herdr" # Agent multiplexer for the terminal
      "terminal-notifier" # I use this to notify me when my opencode session is done
      "python" # Needed for claude and other agent stuff
    ];

    casks = [
      # Fonts
      "font-dm-sans"
      "font-inter"
      "font-kumbh-sans"
      "font-lexend"
      "font-montserrat"
      "font-open-sans"
      "font-palanquin"
      "font-poppins"
      "font-roboto"
      "font-sf-pro"
      "font-source-sans-3"
      "font-space-grotesk"

      # Nerd Fonts
      "font-anonymous-pro"
      "font-hack-nerd-font"
      "font-jetbrains-mono-nerd-font"
      "font-sauce-code-pro-nerd-font"

      # Applications
      "adobe-digital-editions" # E-book verifier and reader
      "beeper" # Universal chat app
      "calibre" # E-books management software
      "deskpad" # A virtual monitor for screen sharing
      "dropbox" # Client for the Dropbox cloud storage service
      "iina" # Multimedia player
      "karabiner-elements" # Keyboard customizer
      "legcord" # Discord client
      "macshot" # Utility for taking screenshots
      "monitorcontrol" # Utility to control external monitors
      "niklasravnsborg/tap/hidenotch" # Utility to hide the notch
      "numi" # Calculator and converter application
      "phoenix" # Window and app manager scriptable with JavaScript
      "protonvpn" # VPN client focusing on security
      "raycast" # Control your tools with a few keystrokes
      "scroll-reverser" # Set mouse scroll directions independently
      "signal" # Instant messaging application focusing on security
      "space-rabbit" # Remove animations when switching macOS Spaces
      "spotify" # Music streaming service
      "stats" # System monitor for the menu bar
      "telegram" # Messaging app with a focus on speed and security
      "the-unarchiver" # Unpacks archive files
      "timemator" # Automatic time-tracking application
      "yubico-authenticator" # Application for configuring YubiKeys

      # Extensions
      "macfuse" # File system integration
      "qlmarkdown" # Quick Look extension for Markdown files
      "rwts-pdfwriter" # Print driver for printing documents directly to a pdf file
      "syntax-highlight" # Quick Look extension for Code files

      # AI Apps
      "chatgpt" # ChatGPT macOS app
      "chatwise" # AI chat app
      "claude" # Claude macOS app
      "opensuperwhisper" # Whisper client for macOS

      # Web browser
      "ardia" # Helium based browser, like Arc and Dia
      "finicky" # Utility for customizing which browser to start
      "firefox" # Web browser
      "helium-browser" # Chromium based browser
      "search-browser" # Webkit based browser
      "ungoogled-chromium" # Chromium based browser with privacy in mind

      # Graphic & Image Applications
      "affinity" # Image editing and design software
      "figma" # Collaborative team software
      "imageoptim" # Tool to optimise images to a smaller size

      # Audio & Music Applications
      "ableton-live-standard" # Live music performance
      "ableset" # Setlist manager for Ableton
      "audacity" # Audio editing
      "musescore" # Music notation
      "blackhole-2ch" # Virtual Audio Driver with 2 channels
      "blackhole-64ch" # Virtual Audio Driver with 64 channels
      "mixing-station" # Audio mixer controller
      "motu-m-series" # Driver for Motu M-Series audio interfaces
      "soundsource" # Audio device driver

      # Audio product managers
      "ik-product-manager" # Installer IK Multimedia software
      "izotope-product-portal" # Installer for Izotope software
      "native-access" # Installer for Native Instruments software

      # Audio Plugins
      "fabfilter-pro-q" # Equalizer
      "fabfilter-pro-l" # Limiter
      "fabfilter-pro-c" # Compressor
      "fabfilter-pro-mb" # Multi-band compressor
      "fabfilter-pro-r" # Reverb
      "fabfilter-saturn" # Saturation
      "fabfilter-twin" # Synthesizer
      "youlean-loudness-meter" # Loudness Meter
      "tdr-prism" # Frequency analyzer

      # Productivity
      "anomaly-hex" # On-device voice dictation
      "anytype" # Local-first and end-to-end encrypted notes app
      "craft" # Personal knowledge management
      "missive" # Team inbox and chat tool
      "nota" # Markdown files editor
      "notion-calendar" # Calendar by Notion
      "notion" # App to write, plan, collaborate, and get organised
      "obsidian" # Knowledge base that works on top of a local folder of plain text Markdown files
      "raindropio" # Bookmark manager

      # Development
      "bruno" # API client
      "cyberduck" # Server and cloud storage browser
      "dbngin" # Database version management tool
      "fork" # Git client
      "ghostty" # Terminal emulator that uses platform-native UI and GPU acceleration
      "kitty" # GPU-based terminal emulator
      "orbstack" # Replacement for Docker Desktop
      "proxyman" # HTTP debugging proxy
      "rex-app" # Terminal multiplexer with persistent sessions
      "t3-code" # Agent control plane
      "tableplus" # Native GUI tool for relational databases
      "tailscale-app" # Private mesh network
      "tuple" # Remote pair programming app
      "visual-studio-code" # Open-source code editor
      "wireshark-app" # Network protocol analyzer
      "zed" # Code editor
    ];
  };

  system.stateVersion = 5;
}
