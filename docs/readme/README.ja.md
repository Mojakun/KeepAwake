<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | **日本語** | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Português (Brasil)](README.pt-BR.md) | [Italiano](README.it.md)

Mac がスリープしないようにする、macOS のメニューバーアプリです。

- クリック：スリープ防止のオン / オフ
- 右クリック（または Option / Control + クリック）：メニュー — 時間を決めてオン、ずっとオン、ログイン時に起動、アップデートを確認、終了

蓋を閉じたときや、自分でスリープさせたときのスリープは防げません（macOS の仕様です）。

## ダウンロード

**[⬇ KeepAwake.dmg をダウンロード](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)**（最新版）。開いたら `KeepAwake` を `Applications`（アプリケーション）フォルダへドラッグします。リリースノート：[最新リリース](https://github.com/Mojakun/KeepAwake/releases/latest)

Apple の公証を受けていないため、初回は macOS にブロックされます（macOS 15 以降は「Apple は…検証できませんでした」、macOS 13・14 は「…開けません」）。ダイアログを閉じてから **システム設定 → プライバシーとセキュリティ** を開き、**このまま開く** をクリックしてください。詳しい手順はリリースノートにあります。

### アップデート

KeepAwake は起動時と、その後およそ 1 日に 1 回、新しいバージョンがあるか確認します。新しいバージョンがあると、メニューに **新しいバージョン x.y.z があります…** と表示されます。選ぶとリリースページが開くので、新しい DMG をダウンロードしてアプリを置き換えてください。**アップデートを確認…** で手動で確認したり、**アップデートを自動的に確認** をオフにしたりもできます。

確認のため、アプリは GitHub API（`api.github.com`）にこのリポジトリの最新リリースを問い合わせます。あなたや Mac についての情報は送りませんが、ほかの Web サイトと同じく、GitHub にはリクエストの IP アドレスが見えます。

## 開発

ソースからのビルド、テスト、リリースの手順は[英語の README](../../README.md#building-from-source) を見てください。

## ライセンス

MIT
