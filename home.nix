{ pkgs, ... }:

{
  home.username = "hiroeharuto";
  home.homeDirectory = "/Users/hiroeharuto";

  # home-manager の state version（初回設定後は変更しない）
  home.stateVersion = "25.05";

  # 追加 CLI ツール群（既存 brew ツールとは共存。設定ファイルは home-manager 管理せず）
  home.packages = with pkgs; [
    # 基本ファイル操作
    ripgrep    # rg - 高速grep
    fd         # find代替
    bat        # cat代替（シンタックスハイライト）
    eza        # ls代替
    fastfetch  # システム情報表示
    tree       # ディレクトリツリー

    # 開発ユーティリティ
    gh         # GitHub CLI
    jq         # JSON操作
    yq-go      # YAML操作
    delta      # git diff の見た目改善
    awscli2    # AWS CLI v2

    # シェル便利系（init は ~/.zshrc に自分で書く）
    zoxide     # smart cd (z)
    fzf        # fuzzy finder
    starship   # cross-shell prompt（任意で有効化）

    # Android 実機ミラーリング
    # nixpkgs 版は自前の adb (android-tools 35.0.2) を PATH 先頭に差し込むため、
    # Homebrew の adb (37.0.1) と共存させるとサーバー版が揺れる。
    # 統一したい場合は ~/.zshrc に export ADB=/opt/homebrew/bin/adb (scrcpy が尊重する)
    scrcpy     # Android 画面転送・操作

    # システム監視
    btop       # top代替（リッチUI）
    dust       # du代替
    duf        # df代替

    # Nix関連
    nil        # Nix言語LSP（nvim連携用）
    nixfmt     # Nixコードフォーマッタ

    # フォーマッタ（nvim の conform.nvim が保存時に呼ぶ本体）
    # clang-tools は clangd も同梱していて Xcode の /usr/bin/clangd を
    # PATH で上書きしてしまうため、C/C++ は conform 対象外にしてある
    stylua     # Lua
    prettierd  # JS/TS/HTML/CSS/JSON/YAML
    ruff       # Python linter + formatter
    shfmt      # Shell

    # 言語サーバ（nvim の ~/.config/nvim/lsp/* と omp の lsp ツールが共用）
    # clangd は Xcode の /usr/bin/clangd を使うのでここには入れない
    pyright                       # Python
    typescript-language-server    # TypeScript / JavaScript
    vscode-langservers-extracted  # HTML / CSS / JSON / ESLint
    tailwindcss-language-server   # Tailwind CSS
    lua-language-server           # Lua（nvim 設定）
    nixd                          # Nix（nvim の lsp/nixd.lua が要求）
    bash-language-server          # Bash / Zsh
    yaml-language-server          # YAML
    marksman                      # Markdown
    texlab                        # LaTeX

    # dotfiles 管理
    stow       # GNU Stow - symlink farm manager
  ];

  # git の設定（最新形式：programs.git.settings 経由）
  programs.git = {
    enable = true;
    settings = {
      user.name = "haru";
      user.email = "256328485+HarutoHiroe@users.noreply.github.com";
      init.defaultBranch = "main";
      pull.rebase = "false";
      core.editor = "nvim";
    };
  };

  # direnv: cd した瞬間に flake devshell に自動で入る
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  # 必須
  programs.home-manager.enable = true;
}
