<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | [日本語](README.ja.md) | **简体中文** | [繁體中文](README.zh-Hant.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Português (Brasil)](README.pt-BR.md) | [Italiano](README.it.md)

一款防止 Mac 进入睡眠的 macOS 菜单栏应用。

- 点按：打开 / 关闭防睡眠
- 右键点按（或按住 Option / Control 点按）：菜单 — 在设定时间内打开、一直打开、登录时启动、检查更新、退出

合上显示屏或手动让 Mac 睡眠时无法阻止睡眠（这是 macOS 的限制）。

## 下载

**[⬇ 下载 KeepAwake.dmg](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)**（最新版本），打开后将 `KeepAwake` 拖到 `Applications`（应用程序）文件夹。发行说明：[最新发行版](https://github.com/Mojakun/KeepAwake/releases/latest)

此应用未经过 Apple 公证，因此首次打开时会被 macOS 阻止（macOS 15 及更高版本显示“Apple 无法验证…”，macOS 13 和 14 显示“无法打开…”）。请关闭该对话框，打开**系统设置 → 隐私与安全性**，然后点按**仍要打开**。发行说明中有详细步骤。

### 更新

KeepAwake 会在启动时以及之后大约每天一次检查是否有新版本。有新版本时，菜单中会显示**有新版本 x.y.z 可用…**，选择它即可打开发行页面，下载新的 DMG 并替换应用。你也可以选择**检查更新…**手动检查，或关闭**自动检查更新**。

检查时，应用会向 GitHub API（`api.github.com`）请求此仓库的最新发行版。它不会发送任何关于你或你的 Mac 的信息，但与访问任何网站一样，GitHub 能看到请求的 IP 地址。

## 开发

从源代码构建、测试和发布的步骤请参阅[英文 README](../../README.md#building-from-source)。

## 许可证

MIT
