# 4. Tâches planifiées (cron)

Créneau : 14 h 45 - 15 h 00. Une ou deux tâches maximum le premier jour. Source : doc « Scheduled Tasks (Cron) », « Automate with Cron », aide `hermes cron create` (version locale 0.22.7).

## À savoir

- Les tâches planifiées tournent dans la passerelle Hermes. Machine éteinte, en veille ou passerelle arrêtée : pas d'exécution (voir `02-installation/dispositions.md`, cas du portable).
- Chaque exécution démarre une session neuve. Elle peut charger une ou plusieurs skills.
- Le résultat peut être livré sur Telegram (`--deliver telegram`, dans la conversation définie par `/sethome`), dans la conversation d'origine ou en local.
- Par défaut, une tâche planifiée qui tombe sur une commande jugée dangereuse la refuse (`approvals.cron_mode: deny`). Ne pas changer ce réglage.
- Une tâche planifiée ne peut pas créer d'autres tâches planifiées (sécurité intégrée).
- Une tâche planifiée n'a personne pour valider : elle ne doit jamais envoyer de mail ou de message à l'extérieur. Elle prépare et notifie le client sur Telegram. Les skills exemples le prévoient.

## Créer une tâche

Trois façons équivalentes :

1. En langage naturel, à Hermes : « Chaque jour ouvré à 8 h, trie mes mails avec la skill tri-mails-brouillons et envoie-moi le résumé sur Telegram, sans rien envoyer. »
2. Dans une conversation : `/cron add "every 1h" "..." --skill nom`.
3. En ligne de commande :

```bash
hermes cron create "0 8 * * 1-5" "Trie les mails non lus depuis hier 8 h. Prépare les brouillons. N'envoie rien. Envoie le résumé." \
  --skill tri-mails-brouillons \
  --deliver telegram \
  --name "Tri mails du matin" \
  --timezone Europe/Paris
```

Format de l'horaire : `30m` (une fois dans 30 minutes), `every 2h`, ou une expression cron classique (`minute heure jour mois jour-de-la-semaine`).

## Tâches utiles par cas d'usage

| Tâche | Horaire | Skill | Remarque |
|---|---|---|---|
| Résumé des mails et brouillons du matin | `0 8 * * 1-5` | `tri-mails-brouillons` | Le cas le plus apprécié |
| Factures impayées de la semaine | `0 9 * * 1` | `relances-factures-impayees` | Demande un export à jour. Ajouter un rappel au client de faire l'export le vendredi |
| Veille du secteur | `30 9 * * 1` | `veille-secteur` | |
| Agenda du lendemain | `0 18 * * 1-5` | `google-workspace` | Si l'agenda est connecté |
| Rappel d'échéance (TVA, URSSAF, renouvellement) | date précise | aucune | Dates fournies par le client |

Sur un portable : choisir des heures où il est ouvert, et activer le rattrapage pour les tâches importantes (`--catch-up on`).

## Gérer les tâches

```bash
hermes cron list            # liste, avec l'état
hermes cron run ID          # lancer tout de suite (pour tester)
hermes cron pause ID
hermes cron resume ID
hermes cron edit ID ...
hermes cron remove ID
hermes cron runs            # historique des exécutions
```

Le client peut aussi demander à Hermes : « Liste mes tâches planifiées », « Mets en pause le tri du matin ».

## Tester

1. Créer la tâche.
2. `hermes cron run ID` pour la lancer immédiatement.
3. Vérifier la réception sur Telegram et le contenu (aucun envoi sortant n'a eu lieu).
4. Terminé quand le client a reçu un résultat utile et sait mettre la tâche en pause.

## Coût

Chaque exécution consomme du modèle. Une tâche toutes les heures coûte 24 fois plus qu'une tâche par jour. Vérifier la consommation au suivi J+7 avec `hermes insights`.
