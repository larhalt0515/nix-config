{ pkgs, ... }:

{
  # Determinate Nix を使っているので nix-darwin による Nix 管理は無効化
  nix.enable = false;

  nixpkgs.hostPlatform = "aarch64-darwin";
  # GUI アプリは Homebrew Cask で宣言的に管理
  homebrew = {
    enable = true;
    taps = [
      "kackerx/tap"
    ];
    brews = [
      "sqlmux"
    ];
    casks = [
      "azookey"
      "raycast"
    ];
  };

  # システムユーザー定義（home-manager が name / home を参照する）
  users.users.hiroeharuto = {
    name = "hiroeharuto";
    home = "/Users/hiroeharuto";
  };

  # 最低限のシステムパッケージ（個別パッケージは home-manager 側で）
  environment.systemPackages = with pkgs; [
    vim
  ];

  # home-manager がユーザー設定を扱うので primaryUser 必須
  system.primaryUser = "hiroeharuto";

  # nix-darwin の state version
  system.stateVersion = 6;

  # Touch ID で sudo 認証を有効化
  security.pam.services.sudo_local.touchIdAuth = true;

  # zsh をシステムシェルとして認識
  programs.zsh.enable = true;
}
