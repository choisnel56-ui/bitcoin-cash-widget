# Widget Bitcoin Cash (BCH)

Petit widget de bureau Windows qui affiche le **cours du Bitcoin Cash** : prix, variation sur 24 h et courbe des dernières 24 heures. Il est fait sur le modèle du [widget Bitcoin](https://github.com/choisnel56-ui/bitcoin-widget), mais il est indépendant de lui. Les données viennent de CoinGecko (monnaie `bitcoin-cash`).

![Widget Bitcoin Cash](docs/screenshots/bitcoin-cash.png)

## Utilisation

Double-cliquer sur le raccourci **Widget Bitcoin Cash**, ou lancer :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File BitcoinCashWidget.ps1
```

- Clic droit : euro ou dollar, premier plan, actualiser, réduire, quitter.
- Glisser le widget pour le déplacer ; tirer son bord droit pour l'élargir (270 à 480 px).
- Survol : plus haut et plus bas des 24 h.
- Prix actualisé chaque minute, courbe toutes les 5 minutes.
- Sans connexion : le dernier prix reste affiché avec « Hors ligne », puis un nouvel essai a lieu chaque minute.

Réglages : `%APPDATA%\BitcoinCashWidget\settings.json`. Démarrage automatique : raccourci dans `shell:startup`.

Prérequis : Windows 10 ou 11 et une connexion Internet.

## Licence

[MIT](LICENSE)
