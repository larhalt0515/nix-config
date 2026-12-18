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

    # --- Python (nfu-submit の pikepdf 用 / system python3 より先に PATH) ---
    (python3.withPackages (ps: [ ps.pikepdf ]))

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
  };

  programs.home-manager.enable = true;
}
