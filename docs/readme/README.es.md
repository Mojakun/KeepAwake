<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | [日本語](README.ja.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [한국어](README.ko.md) | **Español** | [Deutsch](README.de.md) | [Français](README.fr.md) | [Português (Brasil)](README.pt-BR.md) | [Italiano](README.it.md)

Una app de la barra de menús de macOS que evita que tu Mac entre en reposo.

- Clic: activar / desactivar la prevención del reposo
- Clic derecho (o Opción / Control-clic): menú — activar durante un tiempo, mantener activado indefinidamente, abrir al iniciar sesión, buscar actualizaciones, salir

No puede evitar el reposo al cerrar la tapa ni cuando pones el Mac en reposo tú mismo (una limitación de macOS).

## Descarga

**[⬇ Descargar KeepAwake.dmg](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)** (última versión), ábrelo y arrastra `KeepAwake` a la carpeta `Applications` (Aplicaciones). Notas de la versión: [última versión](https://github.com/Mojakun/KeepAwake/releases/latest).

La app no está notarizada por Apple, así que macOS la bloquea la primera vez («Apple no ha podido verificar…» en macOS 15 y posteriores, «no se puede abrir…» en macOS 13 y 14). Cierra ese cuadro de diálogo, abre **Ajustes del Sistema → Privacidad y seguridad** y haz clic en **Abrir igualmente**. Las notas de la versión tienen las instrucciones paso a paso.

### Actualizaciones

KeepAwake busca una versión nueva al iniciarse y aproximadamente una vez al día después. Cuando hay una, el menú muestra **Actualización disponible: versión x.y.z…**; al elegirlo se abre la página de la versión, donde descargas el nuevo DMG y reemplazas la app. También puedes elegir **Buscar actualizaciones…** o desactivar **Buscar actualizaciones automáticamente**.

Para comprobarlo, la app consulta a la API de GitHub (`api.github.com`) la última versión de este repositorio. No envía nada sobre ti ni sobre tu Mac, pero GitHub ve la dirección IP de la solicitud, como cualquier sitio web.

## Desarrollo

Los pasos para compilar desde el código fuente, ejecutar las pruebas y publicar versiones están en el [README en inglés](../../README.md#building-from-source).

## Licencia

MIT
