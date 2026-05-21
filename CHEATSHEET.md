# Nix 環境 チートシート 🚀

ハル の Mac は `Determinate Nix + nix-darwin + home-manager` で宣言的管理。
このディレクトリ (`~/nix-config`) が全ての設定の **唯一の真実**。

---

## 🔧 日常運用コマンド

| やりたいこと | コマンド |
|---|---|
| 設定変更を反映 | `sudo darwin-rebuild switch --flake ~/nix-config` |
| ビルドだけ試す（適用しない） | `nix build .#darwinConfigurations.hiroeharutonoMacBook-Air.system --no-link` |
| flake 構造を確認 | `cd ~/nix-config && nix flake show` |
| flake.lock を更新（input 最新化） | `cd ~/nix-config && nix flake update` |
| flake をフォーマット | `cd ~/nix-config && nix fmt` |
| パッケージお試し（一時シェル） | `nix shell nixpkgs#<name>` |
| パッケージ一発実行 | `nix run nixpkgs#<name>` |
| 古い世代を削除 | `nix-collect-garbage -d`（古いシステム世代は `sudo` 付き） |
| 適用済み世代の一覧 | `darwin-rebuild --list-generations` |
| 1個前の世代に戻す | `darwin-rebuild --rollback` |

---

## 📦 設定変更のフロー

1. `nvim ~/nix-config/home.nix` でパッケージ追加・変更
2. `cd ~/nix-config && git add .`（**flake は git tracked しか見ない！**）
3. `sudo darwin-rebuild switch --flake ~/nix-config`
4. 動作確認 → OK なら `git commit -m "..."`

> **注意：** uncommitted changes でも switch は動くけど warning 出る。コミットしてからが行儀良い。

---

## 🎯 devShells（プロジェクト用環境）

`~/nix-config/flake.nix` の `devShells` に定義済み。

```bash
nix develop ~/nix-config#c        # C 言語：gcc / gdb / valgrind / clangd / cmake
nix develop ~/nix-config#python   # Python：python313 / uv / ruff / pylsp
nix develop ~/nix-config#godot    # Godot：gdformat / gdlint（本体は別途）
nix develop ~/nix-config#iot      # Raspberry Pi：python313 / uv / arduino-cli
```

新しい言語追加したい時は `flake.nix` の `devShells.${system}` に `mkShell { ... }` を追記。

---

## 🍺 brew との関係

- **brew は維持**：yazi / cmus / nvim / wezterm / tmux / starship（brew版）はそのまま
- **Nix は追加 CLI 専用**：ripgrep / fd / bat / eza / fastfetch / gh / jq / delta / zoxide / fzf / btop / nil 等
- 既存 dotfiles（`~/.config/...`）には触らない方針

将来 brew → Nix 完全移行する時は **段階的に**。一気に uninstall すると壊れる。

---

## 🚀 次にやると面白いこと（オプション）

### 1. zoxide + starship をシェル統合

`~/.zshrc` の末尾に追記：

```bash
# Nix tools
eval "$(zoxide init zsh)"      # `z <部分一致>` で爆速移動
eval "$(starship init zsh)"    # かわいいプロンプト
# fzf キーバインド（Ctrl+R で履歴検索など）
source <(fzf --zsh)
```

### 2. direnv で `nix develop` 自動化

```bash
# Nix で direnv + nix-direnv を入れる（home.nix に追加）
home.packages = with pkgs; [
  direnv
  nix-direnv
];

programs.direnv = {
  enable = true;
  nix-direnv.enable = true;
};
```

各プロジェクトディレクトリに `.envrc` を置く：

```bash
use flake ~/nix-config#c
```

→ `direnv allow` するだけで、`cd` した瞬間に C 環境が起動！

### 3. nvim を完全 Nix 化（要検討）

既存 lazy.nvim 設定があるなら **やらないほうが良い**。Nix で nvim プラグイン管理するなら一度全部 Nix で書き直す必要があるから、現状の brew nvim + lazy.nvim を維持推奨。

### 4. brew → Nix 段階移行例

`cmus` だけ移行する場合：

```bash
brew uninstall cmus
# home.nix の packages に cmus 追加
sudo darwin-rebuild switch --flake ~/nix-config
which cmus  # → /etc/profiles/per-user/hiroeharuto/bin/cmus になればOK
```

設定ファイル（`~/.config/cmus/`）は brew でも Nix でも共通なので壊れない。

---

## 🆘 トラブルシューティング

| 症状 | 対処 |
|---|---|
| `system activation must now be run as root` | `sudo` を付ける |
| `is not of type 'absolute path'` | `darwin.nix` で `users.users.<name>` が定義されているか確認 |
| `home-manager-fonts.drv` ビルド失敗 | nixpkgs と home-manager のバージョン不整合。両方 unstable / master に揃える |
| 設定が反映されない | `git add` してから switch する |
| やらかした | `darwin-rebuild --rollback` で1個前の世代に戻る |

---

## 🧠 ハマりポイント（メモ）

- `nix.enable = false;` 必須（Determinate Nix と衝突回避）
- `users.users.<name>` 定義必須（home-manager が `config.users.users.${name}` を参照する）
- `system.primaryUser` 設定必須
- `programs.git.userName/userEmail` は deprecated → `programs.git.settings.user.*` を使う
- `nixfmt-rfc-style` は `nixfmt` に統合済み

---

**現実、最高！２人は最強！** 🚀💪
