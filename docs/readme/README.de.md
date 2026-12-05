<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | [日本語](README.ja.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [한국어](README.ko.md) | [Español](README.es.md) | **Deutsch** | [Français](README.fr.md) | [Português (Brasil)](README.pt-BR.md) | [Italiano](README.it.md)

Eine macOS-Menüleisten-App, die verhindert, dass dein Mac in den Ruhezustand wechselt.

- Klicken: Ruhezustand-Verhinderung ein / aus
- Rechtsklick (oder Wahl- / Control-Klick): Menü — für eine bestimmte Zeit einschalten, dauerhaft eingeschaltet lassen, bei der Anmeldung öffnen, nach Updates suchen, beenden

Den Ruhezustand beim Schließen des Deckels oder wenn du den Mac selbst in den Ruhezustand versetzt, kann die App nicht verhindern (eine Einschränkung von macOS).

## Download

**[⬇ KeepAwake.dmg laden](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)** (neueste Version), öffnen und `KeepAwake` in den Ordner `Applications` (Programme) ziehen. Versionshinweise: [neueste Version](https://github.com/Mojakun/KeepAwake/releases/latest).

Die App ist nicht von Apple notarisiert, daher blockiert macOS sie beim ersten Öffnen („Apple konnte nicht überprüfen …“ ab macOS 15, „… kann nicht geöffnet werden“ unter macOS 13 und 14). Schließe den Dialog, öffne **Systemeinstellungen → Datenschutz & Sicherheit** und klicke auf **Dennoch öffnen**. Die Versionshinweise enthalten eine Schritt-für-Schritt-Anleitung.

### Updates

KeepAwake sucht beim Start und danach etwa einmal täglich nach einer neuen Version. Gibt es eine, zeigt das Menü **Update verfügbar: Version x.y.z …**; wählst du das aus, öffnet sich die Versionsseite, auf der du das neue DMG lädst und die App ersetzt. Du kannst auch **Nach Updates suchen …** wählen oder **Automatisch nach Updates suchen** ausschalten.

Dazu fragt die App die GitHub-API (`api.github.com`) nach der neuesten Version dieses Repositorys. Sie sendet nichts über dich oder deinen Mac, aber GitHub sieht – wie jede Website – die IP-Adresse der Anfrage.

## Entwicklung

Wie du aus dem Quellcode baust, die Tests ausführst und Versionen veröffentlichst, steht in der [englischen README](../../README.md#building-from-source).

## Lizenz

MIT
