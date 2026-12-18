{
  description = "Haru's nix-darwin + home-manager + devShells";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Ubuntu (non-NixOS) 用 home-manager 出力。既存の macOS 側 nixpkgs ピンは変えず、
    # Linux 側だけ最新 nixpkgs を参照する。
    nixpkgs-linux.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs-linux";
    };

    yt-x = {
      url = "github:Benexl/yt-x";
      inputs.nixpkgs.follows = "nixpkgs-linux";
    };
  };

  outputs = inputs@{ self, nixpkgs, nix-darwin, home-manager, nixpkgs-linux, zen-browser, yt-x }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
      linuxSystem = "x86_64-linux";
      linuxPkgs = import nixpkgs-linux {
        system = linuxSystem;
        config.allowUnfreePredicate = pkg:
          builtins.elem (nixpkgs-linux.lib.getName pkg) [ "claude-code" "zsh-abbr" ];
      };
    in
    {
      ##########################
      # Ubuntu 用 home-manager (standalone)
      # 適用例: nix run github:nix-community/home-manager -- -b backup switch --flake ~/nix-config#haru@x86_64-linux
      ##########################
      homeConfigurations."haru@${linuxSystem}" = home-manager.lib.homeManagerConfiguration {
        pkgs = linuxPkgs;
        extraSpecialArgs = {
          zenBrowser = zen-browser.packages.${linuxSystem}.zen-browser;
          yt-x-pkg = yt-x.packages.${linuxSystem}.yt-x;
        };
        modules = [ ./linux.nix ];
      };

      ##########################
      # nix-darwin システム設定
      ##########################
      darwinConfigurations."hiroeharutonoMacBook-Air" = nix-darwin.lib.darwinSystem {
        modules = [
          ./darwin.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.users.hiroeharuto = import ./home.nix;
          }
        ];
      };

      ##########################
      # 言語別 devShell（プロジェクトで `nix develop ~/nix-config#<name>` で起動）
      ##########################
      devShells.${system} = {

        # C 言語学習用（演習・課題向け）
        # valgrind は macOS arm64 で broken/未対応のため除外（Linux なら追加可）
        c = pkgs.mkShell {
          name = "c-dev";
          packages = with pkgs; [
            gcc
            gnumake
            cmake
            gdb
            clang-tools  # clangd LSP, clang-format
            bear         # compile_commands.json 生成
          ];
          shellHook = ''
            echo "🔧 C dev shell ready — gcc/gdb/clangd 揃ってるよ！"
            gcc --version | head -1
          '';
        };

        # Python 用（kadai/Notion 連携など CLI ツール作成）
        python = pkgs.mkShell {
          name = "python-dev";
          packages = with pkgs; [
            python313
            uv          # 高速パッケージマネージャ
            ruff        # linter/formatter
            python313Packages.python-lsp-server  # LSP
          ];
          shellHook = ''
            echo "🐍 Python dev shell ready — python3/uv/ruff 揃ってるよ！"
            python3 --version
          '';
        };

        # Godot 用（同人ゲーム制作。LSP+補助のみ。本体は別途）
        godot = pkgs.mkShell {
          name = "godot-dev";
          packages = with pkgs; [
            # gdscript LSP やフォーマッタは Godot 本体に含まれるため
            # ここでは補助ツールのみ
            gdtoolkit_4   # gdformat / gdlint
            imagemagick   # アセット処理
          ];
          shellHook = ''
            echo "🎮 Godot dev shell ready — gdformat/gdlint 使えるよ！Godot本体は別途起動！"
          '';
        };

        # Raspberry Pi IoT 開発用（クロスコンパイル系は重いので最小限）
        iot = pkgs.mkShell {
          name = "iot-dev";
          packages = with pkgs; [
            python313
            uv
            ruff
            arduino-cli
          ];
          shellHook = ''
            echo "📡 IoT dev shell ready — Python + arduino-cli 揃ってるよ！"
          '';
        };

        # Java 用（オブジェクト指向プログラミング演習Ⅱ など、Eclipse プロジェクト向け）
        java = pkgs.mkShell {
          name = "java-dev";
          packages = with pkgs; [
            temurin-bin-21  # Eclipse標準と同じTemurin系、compliance 21に合わせる
          ];
          shellHook = ''
            echo "☕ Java dev shell ready — javac/java (Temurin 21) 揃ってるよ！"
            java -version
          '';
        };

        # Web 用（HTML/CSS/JavaScript の演習向け）
        web = pkgs.mkShell {
          name = "web-dev";
          packages = with pkgs; [
            nodejs_22  # Node.js + npm
            prettier   # HTML/CSS/JavaScript formatter
            live-server # ローカル開発サーバー
            htmlhint   # HTML lint
          ];
          shellHook = ''
            echo "🌐 Web dev shell ready — node/npm/prettier/live-server 揃ってるよ！"
            node --version
          '';
        };
      };

      ##########################
      # フォーマッタ（`nix fmt` で flake をフォーマット）
      ##########################
      formatter.${system} = pkgs.nixfmt;
    };
}
