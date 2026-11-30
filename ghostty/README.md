# Ghostty設定

このディレクトリには、Ghosttyの設定ファイルが機能ごとに分割されています。

## ディレクトリ構成

```
ghostty/
├── config.ghostty        # メイン設定ファイル（各ファイルを読み込む）
├── transparency.ghostty  # 透過設定とショートカット
├── text.ghostty          # 文字の見やすさと配色（太さ・斜体・薄い文字・灰色・緑）
├── ssh.ghostty           # SSH 接続先で TERM のエラーを出さない
├── keymaps.ghostty       # キーマップ設定
├── env.ghostty           # 環境変数設定
└── setup.sh              # セットアップスクリプト
```

## 機能

### 1. シェル
- シェルは設定せず、既定のログインシェル（zsh）をそのまま使います
- 既存の zsh 設定には触れません

### 2. 透過機能
- 初期状態: 透過（`background-opacity = 0.75`）
- `Ctrl+Shift+T`: 透過と不透明を切り替え
- `background-opacity-cells = true` により、Neovim の背景など背景色を持つセルにも透過がかかります
- 設定ファイル: `transparency.ghostty`

WezTerm 版との違い:
- 起動直後が透過状態です（WezTerm 版は不透明で起動）
- 切り替えは全ウィンドウに同時にかかります（WezTerm 版はウィンドウごと）
- フルスクリーン中は切り替えが効きません

### 3. 文字の見やすさと配色
- 透過時に文字が薄く見えないよう、少し濃くしています
- `font-synthetic-style = no-italic,no-bold-italic`: 合成斜体（synthetic italic）を切っています
  - Ghostty 1.4.0 では、斜体の指定がある日本語（斜体の字形を持たないフォールバックフォント）を合成斜体で描くと、まったく別の漢字に化けます（字の数は同じで、見た目だけが違う字になる）
  - 影響していたのは、Neovim のコメント（LazyVim の tokyonight はコメントを斜体にする）や、Pi などのコーディングエージェントの表示です。日本語を入力した直後から、その行だけ別の漢字に見えていました
  - 合成しなければ化けないため、斜体は合成しない設定にしています。斜体の字形を持つ欧文フォントは、これまでどおり本来の斜体で表示されます（日本語は斜体にならず、まっすぐな字で表示されます）
  - 切るときは `no-` を付けます。既定は `bold,italic,bold-italic` で、有効にする項目を並べる書き方ではありません（`bold,bold-italic` のように書いても、並べなかった `italic` は有効のまま）
  - 斜体を切っても太字の斜体（bold-italic）は別扱いなので、両方切っています。太字（bold）は合成したままです
  - 効いているかは `ghostty +show-config --default=false` で確かめられます（`font-synthetic-style = bold,no-italic,no-bold-italic` と出れば斜体の合成は切れています）
- `font-thicken = true`（強さ 128）: 文字の線を太めに描きます（macOS のみ）
  - macOS 本体のフォントスムージング設定は Ghostty には効きません。太さはこの設定で調整します
- `faint-opacity = 0.9`: 薄い文字（faint）の不透明度を既定の 0.5 から上げています。コーディングエージェント（Claude Code など）は思考や補足を faint で出すため、透過中でも読めるようにしています
- `palette = 8=#8a8a8a`: 灰色（bright black）を既定の `#666666` から明るくしています
- `palette = 2=#1aa031`: 緑をターミナル.app（dotfiles の配色）と同じ色にしています。既定の `#b5bd68` は黄土色で、プロンプト（Powerlevel10k）の Git 欄が、変更が無い状態（緑）でも黄色に見えていたためです
- 設定ファイル: `text.ghostty`

### 4. SSH 接続
- `shell-integration-features = ssh-env`: `ssh` コマンドで接続するときだけ、`TERM` を `xterm-ghostty` から `xterm-256color` に変えて渡します
  - Ghostty の既定のままだと、接続先が `xterm-ghostty` を知らないため「missing or unsuitable terminal」などのエラーが出たり、表示や Backspace が崩れたりします（ターミナル.app や WebStorm は `xterm-256color` を渡すので起きません）
  - 接続先に Ghostty の terminfo を自動で入れる `ssh-terminfo` は、接続先のファイルを書き換えるので有効にしていません
  - シェル統合が zsh に `ssh` を包む関数を用意する仕組みのため、設定の変更後は新しいタブかウィンドウで確認します
- 設定ファイル: `ssh.ghostty`

### 5. キーマップ
- 追加のキーバインドを設定できます
- `Cmd+J`: Neovim の右側ターミナル列をまとめて開閉します。Ctrl+/ と同じ制御文字（0x1f）を送り、Neovim 側（`nvim/keymaps.lua`）がそれを受け取ります
  - Ghostty 標準の `Cmd+J`（選択範囲までスクロール）は上書きされます
  - Neovim の外（zsh）で押すと、Ctrl+_ と同じく直前の入力の取り消しになります
- `Cmd+B`: Neovim の左側ファイル一覧（エクスプローラー）を開閉します。Ctrl+^ と同じ制御文字（0x1e）を送り、Neovim 側（`nvim/keymaps.lua`）がそれを受け取ります
  - Ghostty 標準では `Cmd+B` に割り当てはありません。zsh で押しても何も起きません
- `Cmd+Z` / `Cmd+Shift+Z` / `Cmd+A` / `Cmd+F`: Neovim 内の元に戻す / やり直す / 全選択 / ファイル内検索として使えるよう、Ghostty 標準の割り当てを `unbind` して Neovim に渡します
  - Neovim 0.10 以降の TUI は kitty キーボードプロトコルを有効にするため、Ghostty で割り当ての無い Cmd キーは `<D-z>` などとして Neovim に届きます
  - 代わりに Neovim の外（zsh）では、Ghostty 標準の `Cmd+Z`（閉じたタブ・分割を戻す）・`Cmd+Shift+Z`（そのやり直し）・`Cmd+A`（画面の全選択）・`Cmd+F`（画面内検索）が使えなくなります
  - 閉じたタブの復元は `Cmd+Shift+T`（Ghostty 既定の undo）で代用できます
- `Cmd+Shift+J`: Neovim の右側ターミナルの一番下に新しいターミナルを追加します。`super+shift+j` を `unbind` して `<D-J>` として Neovim に渡します
  - Ghostty 標準の `Cmd+Shift+J`（画面の内容をファイルに書き出し、そのパスを貼り付け）は使えなくなります
- `Cmd+C`: `performable:super+c=copy_to_clipboard:mixed` にしています。Ghostty 側に選択があるとき（シェルなど）は従来どおり Ghostty がコピーし、選択が無いときはキーを消費せず Neovim に `<D-c>` として渡します（Neovim 側で選択範囲をコピー）
- `Cmd+S` / `Cmd+X` / `Cmd+P`: Ghostty 標準の割り当てが無いため、そのまま `<D-s>` / `<D-x>` / `<D-p>` として Neovim に届きます
- `Cmd+V`: Ghostty 標準の `paste_from_clipboard` のままです。Neovim 側では定義せず、Ghostty の貼り付けを使います（シェルでも従来どおり）
- Neovim の中で Ghostty 自体の選択（Neovim ではなく画面の文字を選ぶ）をしたいときは、Shift を押しながらドラッグします。`mouse-shift-capture` の既定（`false`）では Shift がアプリに送られず、Ghostty の選択になります
- 設定ファイル: `keymaps.ghostty`

### 6. 環境変数
- Ghostty 内で使用する環境変数を設定できます
- 設定ファイル: `env.ghostty`

## セットアップ方法

### 初回セットアップ

1. このリポジトリをクローンまたはPullします
2. セットアップスクリプトを実行します：

```bash
cd ghostty-neovim-settings/ghostty
chmod +x setup.sh
./setup.sh
```

または、手動でシンボリックリンクを作成：

```bash
mkdir -p ~/.config/ghostty
cd ~/.config/ghostty
ln -sf /path/to/ghostty-neovim-settings/ghostty/*.ghostty .  # リポジトリを置いた場所に読み替える
```

設定ファイルの配置先は `${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/` で、Ghostty は `config.ghostty` を読み込みます。

## 設定のカスタマイズ

### 透過度を変更する

`transparency.ghostty`を編集：

```
background-opacity = 0.75
```

変更後は Ghostty の完全な再起動が必要です。

### キーマップを追加する

`keymaps.ghostty`を編集：

```
keybind = ctrl+shift+n=new_window
```

### 環境変数を追加する

`env.ghostty`を編集：

```
env = CUSTOM_VAR=value
```

`env.ghostty` は公開リポジトリに含まれます。トークンなどの秘密情報やマシン固有の値は、同じディレクトリに `env.local.ghostty` を作ってそちらに書いてください。このファイルは `.gitignore` 済みでコミットされません。`config.ghostty` が `?env.local.ghostty` として読み込むので、ファイルが無くてもエラーになりません。作成後は `./setup.sh` を再実行してリンクを張ります。

## テスト

設定が壊れていないかは、リポジトリのルートで次を実行して確かめます（`ghostty` コマンドが PATH にある必要があります）。

```bash
ghostty +validate-config --config-file=ghostty/config.ghostty  # 設定ファイルの検証
bash tests/check_ghostty_font_synthetic.sh                     # 合成斜体を切っているか
```

`.harness/verify.json` に、上記を含む検証コマンドをまとめてあります。

## 設定の反映

`background-opacity` を変更した場合は、Ghostty を完全に再起動してください。
それ以外の設定は `Cmd+Shift+,` でリロードできます。

## トラブルシューティング

### 設定が反映されない

1. 設定ファイルが`~/.config/ghostty/`に正しく配置されているか確認：
   ```bash
   ls -la ~/.config/ghostty/
   ```

2. シンボリックリンクが正しく作成されているか確認：
   ```bash
   ls -la ~/.config/ghostty/config.ghostty
   ```

3. 設定を検証：
   ```bash
   ghostty +validate-config
   ```
   `ghostty` コマンドに PATH が通っていない場合は `/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config` を使います

4. macOS では `~/Library/Application Support/com.mitchellh.ghostty/config` も読み込まれます。
   そちらに同じ項目を書くと後勝ちで上書きされることがあるため、内容を確認してください

### 日本語が別の漢字（文字化け）に見える

斜体で描かれる日本語が化ける場合は、合成斜体を切ってください（`text.ghostty` の `font-synthetic-style`。上記「3. 文字の見やすさと配色」）。

切り分けは次の順で行います。

1. 端末に直接出す（化けないなら、端末の文字コードやフォントではなく、アプリ側の斜体が原因）
   ```bash
   printf '%s\n' '最終応答の先頭行を完了の合図にする。'
   ```
2. Neovim を配色なしで開く（化けないなら、配色の斜体が原因）
   ```bash
   nvim --clean 対象のファイル
   ```
3. 設定を変えずに、合成斜体だけを切ったウィンドウで確かめる
   ```bash
   open -na Ghostty.app --args --font-synthetic-style=no-italic,no-bold-italic
   ```

### 透過が動作しない

1. `transparency.ghostty`の設定を確認
2. Ghostty を完全に再起動（`background-opacity` の変更はリロードでは反映されません）
3. フルスクリーン中は `Ctrl+Shift+T` が効きません。フルスクリーンを解除して確認
4. `Ctrl+Shift+T`を押して動作を確認

## ファイルの役割

- **config.ghostty**: メイン設定ファイル。各ファイルを `config-file` で読み込みます
- **transparency.ghostty**: 透過機能とショートカット設定
- **text.ghostty**: 文字の見やすさと配色（太さ・斜体・薄い文字・灰色・緑）
- **ssh.ghostty**: SSH 接続時の TERM の扱い
- **keymaps.ghostty**: 追加のキーマップ設定
- **env.ghostty**: 環境変数の設定

各ファイルは独立しており、必要な機能だけを有効にできます。
