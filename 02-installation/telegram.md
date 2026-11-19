# Telegram : créer le bot et le relier à Hermes

Durée visée : 20 minutes. Source : doc « Telegram » et « Messaging Gateway » (voir `SOURCES.md`).

Le bot appartient au client : il le crée avec son propre compte Telegram, sur son téléphone. L'intervenant guide, il ne voit jamais le token.

## Méthode rapide (Hermes Desktop ou tableau de bord)

Si Hermes Desktop ou le tableau de bord web (`hermes dashboard`) est utilisé : page Messaging, Telegram, bouton « Create with QR ». Le client scanne le code avec Telegram. Hermes crée le bot, détecte l'identifiant Telegram du client, enregistre `TELEGRAM_BOT_TOKEN` et `TELEGRAM_ALLOWED_USERS` dans le `.env` et redémarre la passerelle.

Passer ensuite directement à « Tester ». En cas d'échec, utiliser la méthode manuelle.

## Méthode manuelle

### 1. Créer le bot avec BotFather (sur le téléphone du client)

1. Dans Telegram, chercher `@BotFather` (compte officiel, coche bleue) ou ouvrir https://t.me/BotFather
2. Envoyer `/newbot`.
3. Choisir un nom affiché, par exemple « Assistant Dupont ».
4. Choisir un nom d'utilisateur unique qui finit par `bot`, par exemple `dupont_assistant_bot`.
5. BotFather répond avec le token (une suite du type `123456789:ABC...`). Le client le garde à l'écran, ne le copie nulle part ailleurs.

Le token donne le contrôle du bot. S'il fuit : `/revoke` dans BotFather, puis remplacer le token dans Hermes.

Facultatif, dans BotFather : `/setuserpic` (photo), `/setdescription` (texte d'accueil).

### 2. Trouver l'identifiant numérique du client

1. Dans Telegram, écrire à `@userinfobot`.
2. Il répond avec un numéro (par exemple `123456789`). Ce n'est pas le nom d'utilisateur.

Si plusieurs personnes doivent utiliser le bot, chacune fait la même chose. On listera tous les numéros, séparés par des virgules.

### 3. Enregistrer dans Hermes

Sur l'ordinateur où tourne Hermes, lancer l'assistant :

```bash
hermes gateway setup
```

Choisir Telegram. L'assistant demande le token et les identifiants autorisés. Le client tape ou colle le token lui-même (en distanciel, mettre le partage en pause ou détourner le regard). L'assistant écrit dans le `.env` et propose de démarrer la passerelle.

Alternative documentée : ajouter dans le `.env` les lignes `TELEGRAM_BOT_TOKEN=...` et `TELEGRAM_ALLOWED_USERS=...`. Préférer l'assistant : moins de risque d'erreur et pas d'ouverture du fichier de secrets à l'écran.

### 4. Restreindre l'accès

- Par défaut, la passerelle refuse tous les utilisateurs qui ne sont pas dans la liste autorisée ou appairés. Vérifier que `TELEGRAM_ALLOWED_USERS` contient bien le ou les identifiants du client.
- Ne jamais activer `GATEWAY_ALLOW_ALL_USERS=true` : n'importe qui trouvant le bot pourrait piloter l'ordinateur.
- Alternative à la liste : l'appairage. Une personne inconnue qui écrit au bot reçoit un code. On l'approuve sur l'ordinateur avec `hermes pairing approve telegram CODE`. Liste et retrait : `hermes pairing list`, `hermes pairing revoke telegram IDENTIFIANT`. Les codes expirent après 1 heure.
- Ne pas ajouter le bot dans un groupe Telegram le premier jour. Les groupes demandent des réglages en plus (mode confidentialité, liste des groupes autorisés).

### 5. Démarrer la passerelle en service

```bash
hermes gateway install
hermes gateway status
```

### 6. Définir la conversation « maison »

Dans la conversation Telegram avec le bot, envoyer `/sethome`. C'est là que seront livrés les résultats des tâches planifiées envoyées vers Telegram.

## Tester

1. Sur le téléphone, ouvrir le bot, envoyer `/start` puis « Bonjour, qui es-tu ? ». Réponse attendue en quelques secondes.
2. Envoyer « Quelle heure est-il sur l'ordinateur ? ». Hermes doit répondre avec l'heure de la machine (preuve qu'il agit sur l'ordinateur).
3. Envoyer un vocal court. Si la transcription ne marche pas, c'est qu'aucun service de transcription n'est configuré : noter pour le suivi (réglage `stt` dans la configuration, à vérifier selon le fournisseur).
4. Envoyer une photo d'un document et demander « Que vois-tu ? ».
5. Depuis un autre compte Telegram (celui de l'intervenant, si le client accepte) : le bot ne doit pas répondre, ou proposer un code d'appairage.
6. Redémarrer la passerelle (`hermes gateway restart`), renvoyer un message : le bot répond.

## Commandes Telegram utiles

| Commande | Effet |
|---|---|
| `/new` | Nouvelle conversation (à faire en début de journée ou de sujet) |
| `/retry` | Relancer la dernière demande |
| `/model` | Voir ou changer le modèle |
| `/help` | Aide |
| `/nom-de-la-skill` | Lancer une skill, par exemple `/tri-mails-brouillons` |

## Si le bot ne répond pas

1. `hermes gateway status` : la passerelle tourne-t-elle ?
2. `hermes gateway start` si elle est arrêtée.
3. `hermes logs` ou la fin de `~/.hermes/logs/gateway.log` : erreur de token, utilisateur non autorisé ?
4. L'identifiant dans `TELEGRAM_ALLOWED_USERS` est-il le bon numéro (pas le nom d'utilisateur) ?
5. Le même token tourne-t-il sur une autre machine ? Un seul processus par bot.
