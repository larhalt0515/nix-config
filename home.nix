{ pkgs, ... }:

{
  home.username = "hiroeharuto";
  home.homeDirectory = "/Users/hiroeharuto";

  # home-manager の state version（初回設定後は変更しない）
  home.stateVersion = "25.05";

  # まずは CLI ツール最小セット（動作確認用）
  home.packages = with pkgs; [
    ripgrep
    fd
    bat
    eza
    fastfetch
  ];

  # git の最小設定（メアド・名前は後でカスタマイズ可）
  programs.git = {
    enable = true;
    userName = "haru";
    userEmail = "256328485+HarutoHiroe@users.noreply.github.com";
  };

  programs.home-manager.enable = true;
}
