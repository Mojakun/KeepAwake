<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | [日本語](README.ja.md) | [简体中文](README.zh-Hans.md) | **繁體中文** | [한국어](README.ko.md) | [Español](README.es.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Português (Brasil)](README.pt-BR.md) | [Italiano](README.it.md)

一款防止 Mac 進入睡眠的 macOS 選單列 App。

- 按一下：開啟 / 關閉防止睡眠
- 按右鍵（或按住 Option / Control 再按一下）：選單 — 在指定時間內開啟、持續開啟、登入時啟動、檢查更新、結束

闔上顯示器或手動讓 Mac 睡眠時無法防止睡眠（這是 macOS 的限制）。

## 下載

**[⬇ 下載 KeepAwake.dmg](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)**（最新版本），打開後將 `KeepAwake` 拖到 `Applications`（應用程式）檔案夾。版本說明：[最新版本](https://github.com/Mojakun/KeepAwake/releases/latest)

此 App 未經 Apple 公證，因此第一次打開時會被 macOS 阻擋（macOS 15 以上顯示「Apple 無法驗證…」，macOS 13 和 14 顯示「無法打開…」）。請關閉對話框，打開**系統設定 → 隱私權與安全性**，然後按一下**強制打開**。版本說明中有詳細步驟。

### 更新

KeepAwake 會在啟動時以及之後大約每天一次檢查是否有新版本。有新版本時，選單中會顯示「**有新版本 x.y.z 可用⋯**」，選擇它即可打開版本頁面，下載新的 DMG 並取代 App。你也可以選擇「**檢查更新項目⋯**」手動檢查，或關閉「**自動檢查更新項目**」。

檢查時，App 會向 GitHub API（`api.github.com`）查詢此儲存庫的最新版本。它不會傳送任何關於你或你的 Mac 的資訊，但和造訪任何網站一樣，GitHub 能看到請求的 IP 位址。

## 開發

從原始碼建置、測試和發布的步驟請參閱[英文 README](../../README.md#building-from-source)。

## 授權

MIT
