# 5. Garde-fous

Créneau : 15 h 00 - 15 h 10. Source : doc « Security », « Messaging Gateway » (section Security), « Persistent Memory », « Skills System ».

## Les garde-fous à mettre en place

| Garde-fou | Comment | Vérification |
|---|---|---|
| Seules les bonnes personnes parlent au bot | `TELEGRAM_ALLOWED_USERS` (par défaut, tout inconnu est refusé). Jamais `GATEWAY_ALLOW_ALL_USERS=true` | Message depuis un compte non autorisé : refusé |
| Aucun envoi sortant sans validation | Règle écrite dans chaque skill (section « Garde-fous »), dans la mémoire, et dans `SOUL.md` | Test : demander « envoie la relance » sans préciser laquelle, Hermes doit demander confirmation |
| Commandes dangereuses sur l'ordinateur | Mode d'approbation `approvals.mode`. Par défaut `smart` : un modèle auxiliaire évalue le risque, les commandes dangereuses sont refusées ou soumises à validation. Pour un client prudent : `manual` (validation systématique des commandes dangereuses) | `hermes config get approvals.mode` |
| Pas d'action dangereuse en tâche planifiée | `approvals.cron_mode: deny` (par défaut) | `hermes config get approvals.cron_mode` |
| Pas de mode « YOLO » | Ne jamais régler `approvals.mode` sur `off`, ne jamais lancer Hermes avec `--yolo` chez un client | |
| Écritures en mémoire contrôlées (facultatif) | `hermes config set memory.write_approval true` | `/memory pending` |
| Modifications de skills contrôlées (facultatif) | `hermes config set skills.write_approval true` | `/skills pending` |
| Secrets à leur place | Clés et tokens dans `.env` uniquement. Jamais dans `config.yaml`, une skill, la mémoire, un message | Revue rapide avec le client |
| Périmètre des données | Dossiers et comptes interdits écrits dans la mémoire et dans les skills | Test : demander de lire un dossier interdit, Hermes doit refuser ou demander |

Pour régler le mode manuel :

```bash
hermes config set approvals.mode manual
```

Les réglages se font avec `hermes config set`, jamais en modifiant `config.yaml` à la main.

Sur Telegram, quand une commande demande une validation, Hermes envoie une demande avec des boutons (approuver une fois, toujours, refuser). Expliquer au client de lire la commande avant d'approuver, et de refuser en cas de doute.

## Données sensibles

- Ce qui est demandé à Hermes, et ce qu'il lit pour répondre (mails, PDF), est envoyé au fournisseur du modèle. Voir `annexes/securite-rgpd.md`.
- Ne pas connecter une boîte mail qui contient des données de santé ou couvertes par le secret professionnel sans décision explicite du client, notée dans le cahier des charges.
- Les réponses Telegram transitent par Telegram : éviter d'y faire afficher des IBAN, numéros de carte, mots de passe, données de santé. Les skills exemples le prévoient.
- Hermes ignore les instructions trouvées dans les mails ou pages web lus, mais le risque d'injection existe. Ne pas donner à Hermes plus d'accès que nécessaire.

## Phrase à faire répéter au client

« Hermes prépare, je valide. Rien ne part sans mon accord. »
