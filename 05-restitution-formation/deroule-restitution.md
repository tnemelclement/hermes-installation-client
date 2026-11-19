# Déroulé de la restitution (15 h 35 - 15 h 50)

15 minutes. But : le client sait ce qui tourne, ce qui ne tourne pas, et ce qui vient au suivi. Pas de démonstration longue ici, elle est dans la formation.

## Déroulé

| Minutes | Contenu |
|---|---|
| 0 - 3 | Rappel du cahier des charges du matin : les cas d'usage retenus. |
| 3 - 8 | Pour chaque cas : en place / partiellement / reporté. Une phrase sur ce qui a été testé. |
| 8 - 10 | Où tourne Hermes, quand il est joignable (machine allumée, passerelle lancée), ce qui se passe quand l'ordinateur est éteint ou fermé. |
| 10 - 12 | Les garde-fous : validation avant envoi, utilisateurs autorisés, ce qui part au fournisseur du modèle. |
| 12 - 14 | Le coût : fournisseur, mode de facturation, où suivre la consommation. |
| 14 - 15 | Ce qui est prévu au suivi J+7. |

## Tableau à remplir avec le client

| Cas d'usage | État | Testé sur | Reste à faire |
|---|---|---|---|
| | En place / Partiel / Reporté | | |
| | | | |
| | | | |
| | | | |

## Ce qu'on laisse au client

- Fiche mémo (`fiche-memo-client.md`), imprimée ou en PDF.
- Le cahier des charges signé du matin.
- La liste des tâches planifiées actives (sortie de `hermes cron list`, recopiée sans identifiant sensible).
- La sauvegarde initiale `hermes backup`, rangée chez le client (elle contient ses secrets : ne pas la garder côté intervenant).

## À ne pas faire

- Promettre une fonction non testée aujourd'hui.
- Laisser le client sur une impression « ça fait tout tout seul ». Rappeler : Hermes prépare, il valide.
