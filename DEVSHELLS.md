# 開発環境 (devShells) まとめ 🛠️

`~/nix-config/flake.nix` の `devShells.aarch64-darwin.*` で定義された言語別の使い捨て開発環境。
プロジェクトディレクトリに `cd` して `nix develop ~/nix-config#<name>` で起動！

---

## 🎯 そもそも devShell って何

- **その場限りの開発環境**：シェル抜けたら綺麗に消える、ホスト環境を汚さない
- **プロジェクトごとに言語・ツールバージョンを固定できる**
- **チーム共有可能**：`flake.nix` 同梱 → 誰でも同じ環境を再現できる

例えば「C 演習で gcc 14 使いたい！」「Python は 3.13 必須！」みたいな縛りを宣言的に書ける。

---

## 📦 4 つの devShell 詳細

### 🔧 `c` — C 言語学習 / 課題用

```bash
nix develop ~/nix-config#c
```

| ツール | 用途 |
|---|---|
| `gcc` | コンパイラ本体（macOS の Apple clang と別物） |
| `gnumake` | `make` コマンド |
| `cmake` | プロジェクト生成 |
| `gdb` | デバッガ |
| `valgrind` | メモリリーク検出（**macOS arm64 では制限あり**、Linux 推奨） |
| `clang-tools` | `clangd` (LSP) + `clang-format` |
| `bear` | `bear -- make` で `compile_commands.json` 生成（nvim LSP 連携用） |

#### 典型ワークフロー

```bash
cd ~/projects/c-kadai-01
nix develop ~/nix-config#c

# 単一ファイル
gcc -Wall -g -o hello hello.c
./hello

# Makefile プロジェクト + LSP 連携
bear -- make           # compile_commands.json が生成される
nvim main.c            # clangd が補完・診断を出す

# デバッグ
gcc -g -O0 -o app main.c
gdb ./app
```

> **valgrind 注意**：Apple Silicon macOS は対応薄い。本格メモリ解析は Linux VM か Raspberry Pi で。

---

### 🐍 `python` — Python CLI / スクリプト用

```bash
nix develop ~/nix-config#python
```

| ツール | 用途 |
|---|---|
| `python313` | Python 3.13 |
| `uv` | **爆速**パッケージマネージャ + virtualenv 管理（pip/venv の置き換え） |
| `ruff` | 高速 linter + formatter（black + isort + flake8 全部入り） |
| `python-lsp-server` | nvim LSP 用 |

#### 典型ワークフロー（uv ベース推奨）

```bash
cd ~/projects/kadai-cli
nix develop ~/nix-config#python

# 新規プロジェクト
uv init                          # pyproject.toml 生成
uv add requests notion-client    # 依存追加（uv.lock に固定）
uv run python main.py            # 実行

# linter / formatter
ruff check .                     # 静的解析
ruff format .                    # フォーマット

# 既存 requirements.txt から
uv pip install -r requirements.txt
```

> **kadai コマンド系・武豊線スクリプト** はこれで動かす想定！

---

### 🎮 `godot` — 同人ゲーム制作補助

```bash
nix develop ~/nix-config#godot
```

| ツール | 用途 |
|---|---|
| `gdtoolkit_4` | `gdformat` (整形) + `gdlint` (静的解析) |
| `imagemagick` | アセット変換（`convert input.png -resize 50% out.png` 等） |

> Godot **本体は別途インストール**（Mac App Store / 公式 dmg / `brew install --cask godot`）。devShell は補助ツールのみ。

#### 典型ワークフロー

```bash
cd ~/projects/dojin-game
nix develop ~/nix-config#godot

# スクリプト整形（コミット前にかけると行儀よし）
gdformat scripts/*.gd

# 静的解析
gdlint scripts/

# アセットの一括リサイズ
for f in assets/raw/*.png; do
  convert "$f" -resize 1024x1024\> "assets/processed/$(basename $f)"
done
```

#### Godot 本体起動コマンド（参考）

```bash
# brew で入れた場合
open -a Godot

# プロジェクト直接開く
godot project.godot
```

---

### 📡 `iot` — Raspberry Pi / 銭湯デバイス開発

```bash
nix develop ~/nix-config#iot
```

| ツール | 用途 |
|---|---|
| `python313` + `uv` + `ruff` | Mac 側コード書く |
| `arduino-cli` | Arduino IDE 不要、CLI でビルド・書き込み |

#### 典型ワークフロー

```bash
cd ~/projects/sento-iot
nix develop ~/nix-config#iot

# Pi 側コード（Mac で書いて scp）
uv init
uv add gpiozero RPi.GPIO

# Tailscale SSH で Pi に流し込み
rsync -avz src/ pi@raspberrypi:/home/pi/sento/
ssh pi@raspberrypi 'cd /home/pi/sento && uv run python main.py'

# Arduino 系
arduino-cli core install arduino:avr
arduino-cli compile --fqbn arduino:avr:uno sketch/
arduino-cli upload -p /dev/cu.usbserial-XXXX --fqbn arduino:avr:uno sketch/
```

---

## ⚡ direnv 連携で `cd` するだけ自動起動

毎回 `nix develop` を打つの面倒だから、**direnv** + **nix-direnv** で自動化推奨！

### セットアップ

`~/nix-config/home.nix` に追加：

```nix
home.packages = with pkgs; [
  # 既存...
  direnv
  nix-direnv
];

programs.direnv = {
  enable = true;
  nix-direnv.enable = true;
};
```

→ `sudo darwin-rebuild switch --flake ~/nix-config`

`~/.zshrc` に追記：

```bash
eval "$(direnv hook zsh)"
```

### 各プロジェクトでの使い方

```bash
cd ~/projects/kadai-cli
echo 'use flake ~/nix-config#python' > .envrc
direnv allow

# 以降、cd ~/projects/kadai-cli するだけで python 環境に入る！
# cd .. で抜けたら自動で抜ける
```

---

## ➕ 新しい devShell を追加する

例：Web/React 用（月別支払い管理アプリ向け）

`~/nix-config/flake.nix` の `devShells.${system}` に追記：

```nix
web = pkgs.mkShell {
  name = "web-dev";
  packages = with pkgs; [
    nodejs_22
    pnpm
    nodePackages.typescript
    nodePackages.typescript-language-server
    biome             # linter/formatter（高速、ruff の JS 版）
  ];
  shellHook = ''
    echo "🌐 Web dev shell ready — node/pnpm/ts 揃ってるよ！"
    node --version
  '';
};
```

→ `git add .` → `sudo darwin-rebuild switch --flake ~/nix-config` → `nix develop ~/nix-config#web` で起動！

---

## 📁 プロジェクト独立 flake.nix を作るパターン

「このプロジェクトは別の人にも使わせたい」場合、`~/nix-config` を参照せず **プロジェクト自身に flake.nix を置く**：

```bash
cd ~/projects/some-project
nix flake init -t templates#trivial   # スケルトン生成
```

または手動で `flake.nix` を置く：

```nix
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  outputs = { self, nixpkgs }:
    let pkgs = nixpkgs.legacyPackages.aarch64-darwin;
    in {
      devShells.aarch64-darwin.default = pkgs.mkShell {
        packages = with pkgs; [ python313 uv ruff ];
      };
    };
}
```

→ `nix develop`（引数なしで `default` 起動）

`.envrc`:
```bash
use flake
```

これでプロジェクト自己完結！

---

## 🆘 トラブルシューティング

| 症状 | 対処 |
|---|---|
| `nix develop ~/nix-config#c` がエラー | `cd ~/nix-config && git add .` してから再実行（flake は git tracked しか見ない） |
| `bear` で `compile_commands.json` が出ない | `make clean` してから `bear -- make` |
| nvim で clangd が動かない | プロジェクトルートに `compile_commands.json` あるか確認 |
| Python の `uv` が grpc/numpy 等で大量ビルド | `uv` は wheel 優先なので普通は速い。長引くならネット環境チェック |
| 古い devShell が混じる | `nix store gc` で未参照のGC、`nix flake update` で input 最新化 |

---

## 🎯 ハル用 ワークフロー早見表

| プロジェクト | devShell | direnv 推奨 |
|---|---|---|
| C 言語演習・課題 | `c` | ✅ |
| `kadai` (Notion CLI) | `python` | ✅ |
| 武豊線通勤最適化スクリプト | `python` | ✅ |
| 同人ゲーム (Godot) | `godot` | ✅ |
| Raspberry Pi / 銭湯 IoT | `iot` | ✅ |
| 月別支払い管理 (React) | `web`（自分で追加） | ✅ |
| nix-config 自身いじる | （不要） | — |

---

**「現実、最高！」で開発、楽しキングダム！** 🚀💪
