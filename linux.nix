{
  config,
  lib,
  pkgs,
  zenBrowser,
  yt-x-pkg,
  ...
}:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  home.username = "haru";
  home.homeDirectory = "/home/haru";
  home.stateVersion = "25.05";

  # 既存の macOS 用 nixpkgs ピンは変えず、Linux 側だけ新しい nixpkgs-linux を使う。
  # home-manager の locked 版 (2026-05) と nixpkgs-linux (27.05) の組合せ警告を抑止。
  home.enableNixpkgsReleaseCheck = false;

  # non-NixOS (Ubuntu 24.04) 向け設定。GPU セットアップは sudo が必要になるため無効化
  # （必要なら手動で `sudo non-nixos-gpu-setup` を実行する）。
  targets.genericLinux = {
    enable = true;
    gpu.enable = false;
  };

  home.sessionPath = [
    "${config.home.profileDirectory}/bin"
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.kimi-code/bin"
    "${config.home.homeDirectory}/.grok/bin"
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    LANG = "ja_JP.UTF-8";
    LC_CTYPE = "ja_JP.UTF-8";
  };

  # フォント: ユーザープロファイルへ JetBrainsMono Nerd Font を入れ、fontconfig で優先。
  fonts.fontconfig = {
    enable = true;
    defaultFonts.monospace = [ "JetBrainsMono Nerd Font Mono" ];
  };

  home.packages = with pkgs; [
    # --- GUI / ターミナル・TUI ---
    kitty
    (yazi.override {
      extraPackages = with pkgs; [
        file
        ffmpegthumbnailer
        chafa
        poppler-utils
        ffmpeg
        pandoc
        xlsx2csv
        jq
        imagemagick
        mediainfo
      ];
    })
    neovim
    fancy-cat
    tmux
    cmus
    cava
    mpv
    zellij
    (btop.override { rocmSupport = true; })
    fastfetch
    htop
    lazygit
    timg
    zathura
    wl-clipboard
    xclip
    libnotify
    bc
    gum
    unzip
    p7zip

    # --- ターミナルマルチプレクサ / AI CLI ---
    herdr # 0.9.5 (terminal workspace manager)
    herdr-core # hc (herdr-core 0.1.23)。hc-tui は Nix外 (公式 installer)
    omp
    rtk
    claude-code
    codex
    opencode
    context7-mcp
    nodejs_24
    uv

    # --- CLI 基本ツール（macOS home.nix と共通） ---
    ripgrep
    fd
    bat
    eza
    tree
    gh
    git
    jq
    yq-go
    delta
    awscli2
    zoxide
    fzf
    starship
    dust
    duf
    scrcpy

    # --- Nix / フォーマッタ ---
    nil
    nixfmt
    stylua
    prettierd
    ruff
    shfmt

    # --- 言語サーバ（nvim / omp 共用） ---
    clang-tools
    pyright
    typescript-language-server
    vscode-langservers-extracted
    tailwindcss-language-server
    lua-language-server
    nixd
    bash-language-server
    yaml-language-server
    marksman
    texlab
    rust-analyzer
    astro-language-server
    jdt-language-server
    jdk21

    # --- Neovim treesitter 用 ---
    tree-sitter
    gcc
    gnumake

    # --- LaTeX（日本語を含む最小構成） ---
    (texliveSmall.withPackages (
      ps: with ps; [
        collection-langjapanese
        latexmk
        luatex
        luatexja
      ]
    ))

    # --- Python (nfu-submit の pikepdf、syncedlyrics / trafilatura / requests / sounddevice) ---
    (python3.withPackages (
      ps: with ps; [
        pikepdf
        requests
        syncedlyrics
        trafilatura
        sounddevice
      ]
    ))

    # --- 音楽・動画・セキュリティ・ユーティリティ（Linux 引き継ぎ追加分） ---
    tirith
    aubio
    rclone
    glow
    chafa
    poppler-utils
    ffmpeg
    yt-dlp
    sqlite
    pi-coding-agent

    # --- フォント ---
    nerd-fonts.jetbrains-mono

    # --- dotfiles 管理 ---
    stow

    # --- Nix フレーク経由 ---
    zenBrowser
    yt-x-pkg
  ];

  # --- zsh ---
  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    history = {
      size = 100000;
      save = 100000;
      extended = true;
      share = true;
      ignoreDups = true;
      ignoreSpace = true;
      append = true;
    };
    setOptions = [
      "HIST_VERIFY"
      "HIST_REDUCE_BLANKS"
    ];
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    zsh-abbr = {
      enable = true;
      abbreviations = {
        ll = "eza --icons -al --group-directories-first";
        etree = "eza --icons -al -T -L 3";
        gs = "git status --short";
        gd = "git diff";
      };
    };
    initContent = lib.mkOrder 1300 ''
      source ~/.config/zsh/linux.zsh
    '';
  };

  # --- シェル周辺 ---
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "haru";
      user.email = "256328485+HarutoHiroe@users.noreply.github.com";
      init.defaultBranch = "main";
      pull.rebase = false;
      core.editor = "nvim";
      credential."https://github.com".helper = "!gh auth git-credential";
      credential."https://gist.github.com".helper = "!gh auth git-credential";
    };
  };

  # --- デスクトップエントリ（Nix 管理の絶対パスで起動） ---
  xdg.desktopEntries = {
    kitty = {
      name = "kitty";
      genericName = "Terminal emulator";
      comment = "Fast, feature-rich, GPU based terminal";
      exec = "${pkgs.kitty}/bin/kitty";
      icon = "${pkgs.kitty}/share/icons/hicolor/256x256/apps/kitty.png";
      categories = [
        "System"
        "TerminalEmulator"
      ];
      startupNotify = true;
      terminal = false;
    };
    zen = {
      name = "Zen Browser";
      genericName = "Web Browser";
      exec = "${zenBrowser}/bin/zen %U";
      icon = "${zenBrowser}/lib/zen-${zenBrowser.version}/browser/chrome/icons/default/default128.png";
      categories = [
        "Network"
        "WebBrowser"
      ];
      mimeType = [
        "text/html"
        "text/xml"
        "application/xhtml+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
      startupNotify = true;
      terminal = false;
    };
  };

  # --- dotfiles 本体（書き換え可能なリポジトリを直接参照） ---
  home.file = {
    # シェル / ターミナル
    ".tmux.conf".source = link "linux/.tmux.conf";
    ".config/starship.toml".source = link "starship/.config/starship.toml";
    ".config/kitty".source = link "linux/.config/kitty";
    ".config/yazi".source = link "linux/.config/yazi";
    ".config/nvim".source = link "linux/.config/nvim";
    ".config/herdr/config.toml".source = link "linux/.config/herdr/config.toml";
    ".config/cava".source = link "linux/.config/cava";
    ".config/mpv/mpv.conf".source = link "linux/.config/mpv/mpv.conf";
    ".config/zellij/config.kdl".source = link "linux/.config/zellij/config.kdl";
    ".config/yt-x/config".source = link "linux/.config/yt-x/config";
    ".config/btop/btop.conf".source = link "btop/.config/btop/btop.conf";
    ".config/fancy-cat/config.json".source = link "fancy-cat/.config/fancy-cat/config.json";
    ".config/fastfetch/config.jsonc".source = link "fastfetch/.config/fastfetch/config.jsonc";
    ".config/fastfetch/logo.txt".source = link "fastfetch/.config/fastfetch/logo.txt";
    ".config/zsh/linux.zsh".source = link "linux/.config/zsh/linux.zsh";

    # cmus: 設定ファイルのみ個別リンク（~/.config/cmus は実ディレクトリのまま;
    # autosave/cache/lib.pl など cmus が書くファイルをリポジトリに置かないため）
    ".config/cmus/rc".source = link "linux/.config/cmus/rc";
    ".config/cmus/notify.sh".source = link "linux/.config/cmus/notify.sh";
    ".config/cmus/jacket_viewer.sh".source = link "linux/.config/cmus/jacket_viewer.sh";
    ".config/cmus/lyrics_viewer.sh".source = link "linux/.config/cmus/lyrics_viewer.sh";
    ".config/cmus/show_lyrics.sh".source = link "linux/.config/cmus/show_lyrics.sh";
    ".config/cmus/music_integrations.py".source = link "linux/.config/cmus/music_integrations.py";
    ".config/cmus/discord_rpc.js".source = link "linux/.config/cmus/discord_rpc.js";
    ".config/cmus/package.json".source = link "linux/.config/cmus/package.json";
    ".config/cmus/integrations.json".source = link "linux/.config/cmus/integrations.json";
    ".config/cmus/themes/mocha.theme".source = link "linux/.config/cmus/themes/mocha.theme";

    # nk 設定（個人プロファイル入り・秘密なし）
    ".config/nk/config.toml".source = link "linux/.config/nk/config.toml";
    ".config/nfu/config.example.json".source = link "linux/.config/nfu/config.example.json";

    # ローカル CLI（dotfiles 管理分）
    ".local/bin/nk".source = link "linux/bin/nk";
    ".local/bin/nk-mcp".source = link "linux/bin/nk-mcp";
    ".local/bin/atodo".source = link "linux/bin/atodo";
    ".local/bin/nfu-submit".source = link "linux/bin/nfu-submit";
    ".local/bin/cmus-title".source = link "linux/bin/cmus-title";

    # omp 共通設定
    ".omp/agent/config.yml".source = link "omp/.omp/agent/config.yml";
    ".omp/agent/models.yml".source = link "omp/.omp/agent/models.yml";
    ".omp/agent/WATCHDOG.yml".source = link "omp/.omp/agent/WATCHDOG.yml";
    ".omp/agent/no-advisor.yml".source = link "omp/.omp/agent/no-advisor.yml";
    ".omp/agent/lsp.json".source = link "omp/.omp/agent/lsp.json";
    ".omp/agent/i-have-adhd.json".source = link "omp/.omp/agent/i-have-adhd.json";
    ".omp/agent/rules".source = link "omp/.omp/agent/rules";
    ".omp/agent/agents".source = link "omp/.omp/agent/agents";
    ".omp/agent/references".source = link "omp/.omp/agent/references";
    ".omp/agent/extensions".source = link "omp/.omp/agent/extensions";
    ".omp/agent/skills".source = link "omp/.omp/agent/skills";

    # omp Linux 固有
    ".omp/agent/AGENTS.md".source = link "linux/.omp/agent/AGENTS.md";
    ".omp/agent/mcp.json".source = link "linux/.omp/agent/mcp.json";

    # 共通ルール・共有やることリスト・共有スキル
    "AGENTS.md".source = link "linux/AGENTS.md";
    ".agent-todo/session-brief.sh".source = link "linux/.agent-todo/session-brief.sh";
    ".agents/skills".source = link "agents/skills";
    ".agents/commands".source = link "agents/commands";
    ".agents/references".source = link "agents/references";
    ".agents/templates".source = link "agents/templates";

    # Claude Code（設定・フック・エージェント・スキル）
    ".claude/CLAUDE.md".source = link "linux/.claude/CLAUDE.md";
    ".claude/RTK.md".source = link "linux/.claude/RTK.md";
    ".claude/settings.json".source = link "linux/.claude/settings.json";
    ".claude/settings.local.json".source = link "linux/.claude/settings.local.json";
    ".claude/kaguya-persona.md".source = link "linux/.claude/kaguya-persona.md";
    ".claude/kaguya-portable-prompt.md".source = link "linux/.claude/kaguya-portable-prompt.md";
    ".claude/.i-have-adhd-always".source = link "linux/.claude/.i-have-adhd-always";
    ".claude/.ponytail-active".source = link "linux/.claude/.ponytail-active";
    ".claude/agents".source = link "linux/.claude/agents";
    ".claude/hooks".source = link "linux/.claude/hooks";
    ".claude/skills".source = link "linux/.claude/skills";
    ".clauderc".source = link "linux/.clauderc";

    # Codex CLI
    ".codex/AGENTS.md".source = link "linux/.codex/AGENTS.md";
    ".codex/config.toml".source = link "linux/.codex/config.toml";
    ".codex/hooks.json".source = link "linux/.codex/hooks.json";
    ".codex/RTK.md".source = link "linux/.codex/RTK.md";
    ".codex/agents".source = link "linux/.codex/agents";
    ".codex/herdr-agent-state.sh".source = link "linux/.codex/herdr-agent-state.sh";

    # OpenCode（ディレクトリ本体は実ディレクトリのまま。secrets/ と service.json を repo 外で置けるように個別リンク）
    ".config/opencode/opencode.jsonc".source = link "linux/.config/opencode/opencode.jsonc";
    ".config/opencode/cli.json".source = link "linux/.config/opencode/cli.json";
    ".config/opencode/tui.jsonc".source = link "linux/.config/opencode/tui.jsonc";
    ".config/opencode/package.json".source = link "linux/.config/opencode/package.json";
    ".config/opencode/package-lock.json".source = link "linux/.config/opencode/package-lock.json";
    ".config/opencode/AGENTS.md".source = link "linux/.config/opencode/AGENTS.md";
    ".config/opencode/agents".source = link "linux/.config/opencode/agents";
    ".config/opencode/instructions".source = link "linux/.config/opencode/instructions";
    ".config/opencode/skills".source = link "linux/.config/opencode/skills";
    ".config/opencode/plugins".source = link "linux/.config/opencode/plugins";
    ".config/opencode/herdr-opencode".source = link "linux/.config/opencode/herdr-opencode";
    ".config/opencode/herdr-tui-session.js".source = link "linux/.config/opencode/herdr-tui-session.js";

    # Pi
    ".pi/agent/settings.json".source = link "linux/.pi/agent/settings.json";
    ".pi/agent/models.json".source = link "linux/.pi/agent/models.json";
    ".pi/agent/extensions".source = link "linux/.pi/agent/extensions";
    ".pi/agent/npm/package.json".source = link "linux/.pi/agent/npm/package.json";
    ".pi/agent/npm/package-lock.json".source = link "linux/.pi/agent/npm/package-lock.json";

    # Antigravity CLI (agy)（config 本体は実ディレクトリのまま。設定ファイルを個別リンク）
    ".gemini/config/config.json".source = link "linux/.gemini/config/config.json";
    ".gemini/config/mcp_config.json".source = link "linux/.gemini/config/mcp_config.json";
    ".gemini/config/projects".source = link "linux/.gemini/config/projects";
    ".gemini/config/plugins".source = link "linux/.gemini/config/plugins";
    ".gemini/config/hooks.json".source = link "linux/.gemini/config/hooks.json";
    ".gemini/config/hooks".source = link "linux/.gemini/config/hooks";
    ".gemini/antigravity-cli/settings.json".source = link "linux/.gemini/antigravity-cli/settings.json";
    ".gemini/skills".source = link "linux/.gemini/skills";

    # Hermes
    ".hermes/config.yaml".source = link "linux/.hermes/config.yaml";
    ".hermes/plugins/herdr-agent-state/__init__.py".source = link "linux/.hermes/plugins/herdr-agent-state/__init__.py";
    ".hermes/plugins/herdr-agent-state/plugin.yaml".source = link "linux/.hermes/plugins/herdr-agent-state/plugin.yaml";
    ".hermes/plugins/rtk-rewrite/__init__.py".source = link "linux/.hermes/plugins/rtk-rewrite/__init__.py";
    ".hermes/plugins/rtk-rewrite/plugin.yaml".source = link "linux/.hermes/plugins/rtk-rewrite/plugin.yaml";
    ".hermes/plugins/jp-thinking-probe/__init__.py".source = link "linux/.hermes/plugins/jp-thinking-probe/__init__.py";
    ".hermes/plugins/jp-thinking-probe/plugin.yaml".source = link "linux/.hermes/plugins/jp-thinking-probe/plugin.yaml";
    ".hermes/skills/codex-imports".source = link "linux/.hermes/skills/codex-imports";
    ".hermes/skills/commands".source = link "linux/.hermes/skills/commands";
    ".hermes/skills/community".source = link "linux/.hermes/skills/community";
    ".hermes/skills/hermes-cron".source = link "linux/.hermes/skills/hermes-cron";
    ".hermes/skills/lookupmark-tailscale-manager".source = link "linux/.hermes/skills/lookupmark-tailscale-manager";
    ".hermes/skills/nix-workflow".source = link "linux/.hermes/skills/nix-workflow";
    ".hermes/skills/references".source = link "linux/.hermes/skills/references";
    ".hermes/skills/templates".source = link "linux/.hermes/skills/templates";

    # Grok CLI
    ".grok/config.toml".source = link "linux/.grok/config.toml";
    ".grok/pager.toml".source = link "linux/.grok/pager.toml";
    ".grok/skills".source = link "linux/.grok/skills";
    ".grok/hooks".source = link "linux/.grok/hooks";

    # Command Code
    ".commandcode/skills".source = link "linux/.commandcode/skills";

    # Devin
    ".config/devin/config.json".source = link "linux/.config/devin/config.json";
    ".config/devin/skills".source = link "linux/.config/devin/skills";

    # その他設定
    ".config/htop/htoprc".source = link "linux/.config/htop/htoprc";
    ".config/ponytail/config.json".source = link "linux/.config/ponytail/config.json";
    ".config/gemini-api/config.yaml".source = link "linux/.config/gemini-api/config.yaml";
    ".config/muse/settings.json".source = link "linux/.config/muse/settings.json";
    ".config/muse/trust.json".source = link "linux/.config/muse/trust.json";
    ".config/gpu-pc-wol/config.toml".source = link "linux/.config/gpu-pc-wol/config.toml";

    # ローカル CLI 追加分（~/bin・~/.local/bin 由来）
    ".local/bin/codex-quota".source = link "linux/bin/codex-quota";
    ".local/bin/omp-restart-all".source = link "linux/bin/omp-restart-all";
    ".local/bin/skill-rollout".source = link "linux/bin/skill-rollout";
    ".local/bin/nk-night".source = link "linux/bin/nk-night";
    ".local/bin/deli".source = link "linux/bin/deli";
    ".local/bin/kadai".source = link "linux/bin/kadai";
    ".local/bin/neta".source = link "linux/bin/neta";
    ".local/bin/pizza".source = link "linux/bin/pizza";
    ".local/bin/omp-remote".source = link "linux/bin/omp-remote";
    ".local/bin/notion-mcp".source = link "linux/bin/notion-mcp";
    ".local/bin/omp-notion-mcp".source = link "linux/bin/omp-notion-mcp";
    ".local/bin/menu".source = link "linux/bin/menu";
    ".local/bin/todo".source = link "linux/bin/todo";
    ".local/bin/texview".source = link "linux/bin/texview";
    ".local/bin/music".source = link "linux/bin/music";
    ".local/bin/music2".source = link "linux/bin/music2";
    ".local/bin/music-classify".source = link "linux/bin/music-classify";
    ".local/bin/music-clean".source = link "linux/bin/music-clean";
    ".local/bin/music-clean-titles".source = link "linux/bin/music-clean-titles";
    ".local/bin/music-doctor".source = link "linux/bin/music-doctor";
    ".local/bin/music-dupe".source = link "linux/bin/music-dupe";
    ".local/bin/music-embed-covers".source = link "linux/bin/music-embed-covers";
    ".local/bin/music-favorite".source = link "linux/bin/music-favorite";
    ".local/bin/music-fix-lyrics".source = link "linux/bin/music-fix-lyrics";
    ".local/bin/music-grep".source = link "linux/bin/music-grep";
    ".local/bin/music-help".source = link "linux/bin/music-help";
    ".local/bin/music-integrations-setup".source = link "linux/bin/music-integrations-setup";
    ".local/bin/music-karaoke".source = link "linux/bin/music-karaoke";
    ".local/bin/music-karaoke-score".source = link "linux/bin/music-karaoke-score";
    ".local/bin/music-missing-lyrics".source = link "linux/bin/music-missing-lyrics";
    ".local/bin/music-offsets".source = link "linux/bin/music-offsets";
    ".local/bin/music-playlist-gen".source = link "linux/bin/music-playlist-gen";
    ".local/bin/music-preview".source = link "linux/bin/music-preview";
    ".local/bin/music-queue".source = link "linux/bin/music-queue";
    ".local/bin/music-random".source = link "linux/bin/music-random";
    ".local/bin/music-search".source = link "linux/bin/music-search";
    ".local/bin/music-set-artist".source = link "linux/bin/music-set-artist";
    ".local/bin/music-sleep".source = link "linux/bin/music-sleep";
    ".local/bin/music-stats".source = link "linux/bin/music-stats";
    ".local/bin/music-tag".source = link "linux/bin/music-tag";
    ".local/bin/music-tag-disc".source = link "linux/bin/music-tag-disc";
    ".local/bin/music-tag-disc-yt".source = link "linux/bin/music-tag-disc-yt";
    ".local/bin/music-translate-lrc".source = link "linux/bin/music-translate-lrc";
    ".local/bin/fzf-cmus".source = link "linux/bin/fzf-cmus";
    ".local/bin/lyrics-offset".source = link "linux/bin/lyrics-offset";
    ".local/bin/disc-sync".source = link "linux/bin/disc-sync";
    ".local/bin/snowsky-cover-deploy".source = link "linux/bin/snowsky-cover-deploy";
    ".local/bin/snowsky-cover-prepare".source = link "linux/bin/snowsky-cover-prepare";
    ".local/bin/whisper2lrc".source = link "linux/bin/whisper2lrc";
    ".local/bin/yt-sub2lrc".source = link "linux/bin/yt-sub2lrc";
    ".local/bin/ytdl".source = link "linux/bin/ytdl";
    ".local/bin/ytdl-v".source = link "linux/bin/ytdl-v";
    ".local/bin/chatgpt-archive-import-export".source = link "linux/bin/chatgpt-archive-import-export";
    ".local/bin/chatgpt-archive-ingest".source = link "linux/bin/chatgpt-archive-ingest";
    ".local/share/menu-app".source = link "linux/.local/share/menu-app";
  };

  programs.home-manager.enable = true;
}
