<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | [日本語](README.ja.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | **Português (Brasil)** | [Italiano](README.it.md)

Um app da barra de menus do macOS que impede o Mac de entrar em repouso.

- Clique: ativar / desativar o bloqueio do repouso
- Clique com o botão direito (ou Option / Control-clique): menu — ativar por um tempo, manter ativado indefinidamente, abrir ao iniciar sessão, buscar atualizações, encerrar

Ele não impede o repouso quando você fecha a tampa ou coloca o Mac em repouso por conta própria (uma limitação do macOS).

## Download

**[⬇ Baixar KeepAwake.dmg](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)** (versão mais recente), abra o arquivo e arraste `KeepAwake` para a pasta `Applications` (Aplicativos). Notas da versão: [versão mais recente](https://github.com/Mojakun/KeepAwake/releases/latest).

O app não é notarizado pela Apple, então o macOS o bloqueia na primeira vez (“A Apple não pôde verificar…” no macOS 15 ou posterior, “não pode ser aberto…” no macOS 13 e 14). Feche esse diálogo, abra **Ajustes do Sistema → Privacidade e Segurança** e clique em **Abrir Mesmo Assim**. As notas da versão têm o passo a passo.

### Atualizações

O KeepAwake verifica se há uma nova versão ao iniciar e cerca de uma vez por dia depois disso. Quando há, o menu mostra **Atualização Disponível: Versão x.y.z…**; ao escolher, a página da versão é aberta para você baixar o novo DMG e substituir o app. Você também pode escolher **Buscar Atualizações…** ou desativar **Buscar Atualizações Automaticamente**.

Para verificar, o app consulta a API do GitHub (`api.github.com`) sobre a versão mais recente deste repositório. Ele não envia nada sobre você ou seu Mac, mas o GitHub vê o endereço IP da solicitação, como qualquer site.

## Desenvolvimento

Os passos para compilar a partir do código-fonte, rodar os testes e publicar versões estão no [README em inglês](../../README.md#building-from-source).

## Licença

MIT
