# cmux-config

[cmux](https://github.com/manaflow-ai/cmux) の個人設定。`~/.config/cmux` をそのまま管理している。

## 構成

| パス | 内容 |
| --- | --- |
| `cmux.json` | メイン設定 (JSONC)。カスタムアクション、タブバーのボタン、サイドバー表示、ワークスペース色 |
| `bin/cmux-ws-rename` | 現在のワークスペース名を対話的に変更するスクリプト |
| `bin/cmux-ws-color` | 現在のワークスペース色を番号選択で変更するスクリプト |
| `icons/` | タブバーのカスタムアクション用アイコン (Claude / Codex) |
| `sidebars/browser-mark.swift` | カスタムサイドバー。ワークスペース一覧 + 右クリックで名前変更 / 色変更 / ピン留め |
| `sidebars/gaming.swift` | browser-mark と同じ働きに、ネオンの光る見た目を付けたサイドバー（今使っているもの）。`cmux sidebar select gaming` で切り替え、`cmux sidebar select browser-mark` で戻す |
| `ghostty/config` | cmux 用の Ghostty の設定。文字の大きさ・テーマ・カーソル・シェーダー・キー割り当て・クイックターミナル |
| `ghostty/shaders/cursor_glow.glsl` | 選んでいるペインの縁を虹色の帯で光らせ、カーソルを光らせて動いたときにあとを引かせるシェーダー |

## セットアップ

```sh
git clone git@github.com:broccoli1002/cmux-config.git ~/.config/cmux
echo 'config-file = ~/.config/cmux/ghostty/config' >> ~/.config/ghostty/config
```

cmux 起動後、`cmd+shift+,` で設定を再読み込み。

## Ghostty の設定

cmux の端末は Ghostty（libghostty）で描かれるので、カーソルやシェーダーは Ghostty の設定で決まる。
`~/.config/ghostty/config` から `config-file` で `ghostty/config` を読み込む。

- Ghostty の設定は `ghostty/config` に置く。`~/.config/ghostty/config` には `config-file` の行と、手元だけの設定（公開しない画像を使う背景など）だけを書く。`~/Library/Application Support/com.mitchellh.ghostty/config` は置かない。
- `config-file` で読む設定は、ほかの Ghostty の設定ファイルより後に読まれるので、ほかのファイルに値が残っていても、こちらが優先される。
- シェーダーは、選んでいるペインの縁に虹色が流れる帯を描き、カーソルのまわりを光らせ、大きく動いたときはカーソルを伸ばしてあとを引かせる。帯や光の強さ・色・あとを引く長さは、シェーダーの頭にある値で変える。
- 枠の色（選んでいるワークスペース・通知のリング・ペインの区切り線）は `cmux.json` で蛍光緑にそろえている。選んでいるペインの縁はシェーダーの帯が光らせるので、`activePaneBorderColor` は設定していない。
- あとを引く動きは [sahaj-b/ghostty-cursor-shaders](https://github.com/sahaj-b/ghostty-cursor-shaders) の `cursor_warp.glsl`（MIT License）を元にしている。
- cmux は端末の背景を透明（alpha 0）で描くので、シェーダーで足す光は alpha も上げないと見えない。

## メモ

- `*.bak` は cmux が設定変更時に自動生成するバックアップなので git 管理外。
- 秘密情報 (`automation.socketPassword` など) は入れないこと。
