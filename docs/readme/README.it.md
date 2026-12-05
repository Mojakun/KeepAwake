<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | [日本語](README.ja.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | [Português (Brasil)](README.pt-BR.md) | **Italiano**

Un’app della barra dei menu di macOS che impedisce al Mac di andare in stop.

- Clic: attiva / disattiva il blocco dello stop
- Clic destro (o Opzione / Ctrl-clic): menu — attiva per un tempo stabilito, mantieni attivo a tempo indeterminato, apri al login, cerca aggiornamenti, esci

Non può impedire lo stop quando chiudi il coperchio o metti tu stesso il Mac in stop (un limite di macOS).

## Download

**[⬇ Scarica KeepAwake.dmg](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)** (ultima versione), aprilo e trascina `KeepAwake` nella cartella `Applications` (Applicazioni). Note di rilascio: [ultima versione](https://github.com/Mojakun/KeepAwake/releases/latest).

L’app non è autenticata da Apple, quindi macOS la blocca la prima volta («Apple non è riuscita a verificare…» su macOS 15 e successivi, «impossibile aprire…» su macOS 13 e 14). Chiudi la finestra, apri **Impostazioni di Sistema → Privacy e sicurezza** e fai clic su **Apri comunque**. Le note di rilascio contengono le istruzioni passo passo.

### Aggiornamenti

KeepAwake controlla se c’è una nuova versione all’avvio e poi circa una volta al giorno. Se c’è, il menu la segnala; selezionandola si apre la pagina della versione, da cui scarichi il nuovo DMG e sostituisci l’app. Puoi anche cercare aggiornamenti manualmente dal menu o disattivare il controllo automatico.

Per controllare, l’app chiede all’API di GitHub (`api.github.com`) l’ultima versione di questo repository. Non invia nulla su di te o sul tuo Mac, ma GitHub vede l’indirizzo IP della richiesta, come qualsiasi sito web.

## Sviluppo

Per compilare dal codice sorgente, eseguire i test e pubblicare le versioni, consulta il [README in inglese](../../README.md#building-from-source).

## Licenza

MIT
