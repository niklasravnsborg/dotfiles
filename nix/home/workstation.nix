{
  pkgs,
  config,
  lib,
  llmAgents,
  nikspkgs,
  secretsPath,
  dotfile,
  dotfilePath,
  ...
}:

let
  homePath = config.home.homeDirectory;
  llmAgentPackages = llmAgents.packages.${pkgs.stdenv.hostPlatform.system};
  nikspkgsPackages = nikspkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  claudeCode = pkgs.symlinkJoin {
    name = "claude-code-with-node";
    paths = [ llmAgentPackages.claude-code ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/claude \
        --argv0 claude \
        --prefix PATH : ${lib.makeBinPath [ pkgs.nodejs ]}
    '';
  };
  # Routes Codex through CLIProxyAPI. ~/.codex/config.toml is written by Codex itself,
  # so the provider comes in as -c flags, which ~/.codex/config.toml can't override.
  cliProxyKey = config.sops.secrets."cli-proxy-api/key".path;

  # macOS starts the Codex that ships with the ChatGPT app. Computer use fails to
  # connect from the Nix build, which isn't signed by OpenAI.
  codexBin =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex"
    else
      lib.getExe' llmAgentPackages.codex "codex";
  codex = pkgs.writeShellScriptBin "codex" ''
    exec ${codexBin} ${
      lib.escapeShellArgs [
        "-c"
        "model_provider=cli-proxy"
        "-c"
        ''model_providers.cli-proxy={name="CLIProxyAPI", base_url="https://cli-proxy.tail7b070d.ts.net/v1", wire_api="responses", auth={command="${pkgs.coreutils}/bin/cat", args=["${cliProxyKey}"]}}''
      ]
    } "$@"
  '';
in
{
  imports = [ ./base.nix ];

  dotfiles.liveLinks = true;

  home.stateVersion = "26.05";

  home.shellAliases = {
    nix-switch =
      if pkgs.stdenv.hostPlatform.isDarwin then
        "sudo darwin-rebuild switch --flake ~/dotfiles"
      else
        "sudo nixos-rebuild switch --flake ~/dotfiles";
    oc = "opencode";
    svgo = "svgo --config=$HOME/.svgo.config.js";
    ffmpeg = "ffmpeg -hide_banner";

    # Shortcuts
    o = "open .";
    dot = "hx ~/dotfiles";
  };

  home.packages = with pkgs; [
    act # Run GitHub Actions locally
    age # Secure file encryption
    ast-grep # Search and rewrite code by syntax tree
    atuin # Universal history
    bun # Incredibly fast JavaScript runtime
    cloc # Count lines of code
    cloudflared # Cloudflare tunnel
    ffmpeg_7 # Play, record, convert, and stream audio and video
    gitui # Terminal ui for git
    httpie # User-friendly HTTP client
    imagemagick # Manipulate images in many formats
    just # Command runner for project tasks
    micromamba # Environment manager
    ngrok # Reverse proxy, secure tunnels to localhost
    svgo # Optimize SVGs
    pandoc # Document conversion
    posting # API client for the terminal
    restic # Backup program
    sops # Editor of encrypted files

    # AI Tools
    claudeCode
    llmAgentPackages.clauth
    codex
    llmAgentPackages.opencode

    # Fun
    asciiquarium # Aquarium animation
    cbonsai # Bonsai
    cmatrix # Matrix animation
    cowsay # Talking cow
    lolcat # Rainbow colors
    sl # Steam locomotive
  ];

  home.file = {
    ".env.sh" = dotfile "shell/.env.sh";

    ".finicky.ts" = dotfile "finicky/.finicky.ts";
    ".gitconfig" = dotfile "git/.gitconfig";
    ".gitignore" = dotfile "git/.gitignore";
    ".ssh/config" = dotfile "ssh/config";
    ".svgo.config.js" = dotfile "svgo/.svgo.config.js";
    ".vimrc" = dotfile "vim/.vimrc";

    ".config/atuin/config.toml" = dotfile "atuin/config.toml";
    ".config/ghostty/config" = dotfile "ghostty/config";
    ".config/gitui/key_bindings.ron" = dotfile "gitui/key_bindings.ron";
    ".config/gitui/theme.ron" = dotfile "gitui/theme.ron";
    ".config/herdr/config.toml" = dotfile "herdr/config.toml";
    ".config/kitty/kitty.conf" = dotfile "kitty/kitty.conf";
    ".config/nix/nix.conf" = dotfile "nix/nix.conf";
    ".config/opencode/opencode.jsonc" = dotfile "opencode/opencode.jsonc";
    ".config/opencode/tui.jsonc" = dotfile "opencode/tui.jsonc";
    ".config/opencode/plugin/my-plugins.ts" = dotfile "opencode/plugin/my-plugins.ts";

    ".claude/CLAUDE.md" = dotfile "claude/CLAUDE.md";
    ".claude/settings.json" = dotfile "claude/settings.json";
    ".claude/skills/" = dotfile ".agents/skills/";

    # Posting
    ".config/posting/config.yaml" = dotfile "posting/config.yaml";
    ".local/share/posting/themes/my_theme.yaml" = dotfile "posting/themes/my_theme.yaml";

    ".agents/" = dotfile ".agents/";
    ".codex/AGENTS.md" = dotfile ".agents/AGENTS.md";

    # Yazi
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    # Ableset
    "Library/Application Support/ableset/custom-styles/styles.css" = dotfile "ableset/styles.css";
  };

  sops = {
    defaultSopsFile = "${secretsPath}/secrets.yaml";
    age.keyFile = "${homePath}/.config/sops/age/keys.txt";
    secrets = {
      "atuin/username" = { };
      "atuin/password" = { };
      "atuin/key" = {
        path = "${homePath}/.local/share/atuin/key";
      };
      # Read by Claude Code's apiKeyHelper in claude/settings.json and by the Codex wrapper above
      "cli-proxy-api/key" = {
        path = "${homePath}/.config/cli-proxy-api/key";
      };
    };
  };

  home.activation = {
    # Skip Claude Code's first-run setup. ~/.claude.json is written by Claude Code itself, so only set the flag.
    claudeOnboarding = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      f=${homePath}/.claude.json
      [ -e "$f" ] || echo '{}' > "$f"
      if ! ${pkgs.jq}/bin/jq -e '.hasCompletedOnboarding' "$f" > /dev/null; then
        ${pkgs.jq}/bin/jq '.hasCompletedOnboarding = true' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
      fi
    '';
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    copyKeyboardLayout = ''
      mkdir -p ~/Library/Keyboard\ Layouts/
      cp -R ${dotfilePath "macos/niklas.keylayout"} ~/Library/Keyboard\ Layouts/
    '';
    # I would prefer to symlink this file, but macOS seems to ignore symlinks in LaunchAgents
    copyTimematorRestart = "cp -R ${dotfilePath "macos"}/timemator.restart.plist ~/Library/LaunchAgents/";
  };

  programs.fish.shellInitLast = lib.mkAfter "source ${dotfilePath "fish"}/workstation.fish";

  programs.zsh = {
    enable = true;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    initContent = lib.mkMerge [
      (lib.mkBefore ''
        # Set PATH and environment
        source ~/.env.sh
      '')

      (lib.mkAfter ''
        # Ignore commands in history that begin with a space
        # https://dev.to/epranka/hide-the-exported-env-variables-from-the-history-49ni
        export HISTCONTROL=ignorespace

        # Bind Alt+Left and Alt+Right to move between words
        bindkey "^[[1;3C" forward-word
        bindkey "^[[1;3D" backward-word

        # Setup Atuin
        eval "$(ATUIN_NOBIND=true atuin init zsh)"
        bindkey '^a' atuin-search

        # This adds a blank line before each command output for better readability
        function precmd { echo }
      '')
    ];

    antidote = {
      enable = true;
      plugins = [
        "wintermi/zsh-gcloud"
      ];
    };
  };

  programs.gpg = {
    enable = true;
    publicKeys = [
      {
        source = ../../gpg/niklasravnsborg.asc;
        trust = 5;
      }
    ];
  };

  services.gpg-agent = {
    enable = true;
    pinentry.package =
      if pkgs.stdenv.hostPlatform.isDarwin then pkgs.pinentry_mac else pkgs.pinentry-curses;
  };

  # Git worktree manager for parallel agents (wt)
  programs.worktrunk.enable = true;

  # GitHub command-line tool
  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
      aliases = {
        co = "pr checkout";
      };
    };
    extensions = [
      # Inline PR review comments: list, reply to and resolve review threads
      pkgs.gh-pr-review
      # Stacked PRs: link dependent PRs, rebase and push the layers
      pkgs.gh-stack
      # Publish Markdown and HTML reports to a PR's Artifacts tab
      nikspkgsPackages.gh-pr-artifact
    ];
  };
}
