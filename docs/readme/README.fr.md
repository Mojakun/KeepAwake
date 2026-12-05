<!-- Translation of README.md. Keep it in step with the English README when the user-facing parts change. -->
# KeepAwake

[English](../../README.md) | [日本語](README.ja.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Deutsch](README.de.md) | **Français** | [Português (Brasil)](README.pt-BR.md) | [Italiano](README.it.md)

Une app de la barre des menus de macOS qui empêche votre Mac de se mettre en veille.

- Clic : activer / désactiver l’empêchement de la veille
- Clic droit (ou Option / Contrôle-clic) : menu — activer pour une durée donnée, garder activé indéfiniment, ouvrir à l’ouverture de session, rechercher des mises à jour, quitter

L’app ne peut pas empêcher la veille quand vous fermez l’écran ou mettez vous-même le Mac en veille (une limite de macOS).

## Téléchargement

**[⬇ Télécharger KeepAwake.dmg](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)** (dernière version), ouvrez-le et faites glisser `KeepAwake` dans le dossier `Applications`. Notes de version : [dernière version](https://github.com/Mojakun/KeepAwake/releases/latest).

L’app n’est pas notarisée par Apple, donc macOS la bloque la première fois (« Apple n’a pas pu vérifier… » sur macOS 15 et ultérieur, « impossible d’ouvrir… » sur macOS 13 et 14). Fermez cette fenêtre, ouvrez **Réglages Système → Confidentialité et sécurité** et cliquez sur **Ouvrir quand même**. Les notes de version détaillent chaque étape.

### Mises à jour

KeepAwake recherche une nouvelle version au démarrage, puis environ une fois par jour. S’il y en a une, le menu affiche **Mise à jour disponible : version x.y.z…** ; en le choisissant, la page de la version s’ouvre pour télécharger le nouveau DMG et remplacer l’app. Vous pouvez aussi choisir **Rechercher les mises à jour…**, ou désactiver **Rechercher automatiquement les mises à jour**.

Pour cela, l’app demande à l’API GitHub (`api.github.com`) la dernière version de ce dépôt. Elle n’envoie rien sur vous ni sur votre Mac, mais GitHub voit l’adresse IP de la requête, comme n’importe quel site web.

## Développement

Pour compiler depuis les sources, lancer les tests et publier une version, consultez le [README en anglais](../../README.md#building-from-source).

## Licence

MIT
