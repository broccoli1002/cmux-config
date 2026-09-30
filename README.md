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

## セットアップ

```sh
git clone git@github.com:broccoli1002/cmux-config.git ~/.config/cmux
```

cmux 起動後、`cmd+shift+,` で設定を再読み込み。

## メモ

- `*.bak` は cmux が設定変更時に自動生成するバックアップなので git 管理外。
- 秘密情報 (`automation.socketPassword` など) は入れないこと。
