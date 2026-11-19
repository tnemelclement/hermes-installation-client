# Vérification de fin d'installation

À faire à la fin du créneau installation (vers 12 h 15). Tout doit être coché avant la pause. Ce qui ne passe pas est noté dans le cahier des charges, section « hors périmètre », avec une solution pour le suivi.

## Hermes de base

- [ ] `hermes --version` affiche une version. Noter la version dans le dossier client.
- [ ] `hermes doctor` ne signale pas d'erreur bloquante.
- [ ] `hermes status` montre le fournisseur et le modèle choisis, authentifiés.
- [ ] `hermes chat -q "Réponds OK en français"` répond.
- [ ] Une session interactive (`hermes` ou l'application Desktop) répond à une question simple, en français.
- [ ] Hermes lit un fichier de test : créer un fichier texte sur le bureau, demander « Lis le fichier test.txt sur mon bureau et résume-le ».
- [ ] Hermes lit un PDF réel du client (facture ou devis) et en extrait le montant.

## Passerelle et Telegram

- [ ] `hermes gateway status` : passerelle en marche, service installé (launchd sur Mac, tâche planifiée sur Windows, systemd sur serveur).
- [ ] Message depuis le téléphone du client : réponse reçue.
- [ ] Message depuis un compte non autorisé : pas de réponse (ou code d'appairage).
- [ ] `/sethome` envoyé dans la conversation du client.
- [ ] `hermes gateway restart` puis nouveau message : réponse reçue.

## Redémarrage

- [ ] Redémarrer l'ordinateur (ou le serveur). Après reconnexion de la session, la passerelle repart seule, le bot répond. Sur Windows, une ouverture de session est nécessaire.
- [ ] Veille désactivée (fixe), ou limites de la veille expliquées au client (portable).

## Tâche planifiée de test

- [ ] Créer une tâche ponctuelle dans 5 minutes :

```bash
hermes cron create "5m" "Envoie le message : test de tâche planifiée réussi." --deliver telegram --name "Test installation"
```

- [ ] Le message arrive sur Telegram. Puis `hermes cron list` pour vérifier qu'elle n'est plus active (une tâche ponctuelle ne se répète pas ; sinon la supprimer avec `hermes cron remove`).

## Sécurité

- [ ] Aucune clé, aucun token n'a été affiché dans un chat, un mail ou noté sur papier par l'intervenant.
- [ ] `TELEGRAM_ALLOWED_USERS` contient uniquement les personnes prévues.
- [ ] Mode d'approbation des commandes sensibles connu (par défaut `smart`). Voir `04-configuration-metier/05-garde-fous.md`.
- [ ] Sauvegarde initiale : `hermes backup` (archive à garder chez le client, elle contient ses secrets).
