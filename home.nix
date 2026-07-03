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

    # システム監視
    btop       # top代替（リッチUI）
    dust       # du代替
    duf        # df代替

    # Nix関連
    nil        # Nix言語LSP（nvim連携用）
    nixfmt     # Nixコードフォーマッタ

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
