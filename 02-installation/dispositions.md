# Dispositions matérielles

Où tourne Hermes, et comment on y accède. À choisir au cadrage. Sources : doc « Persistent Memory », « Telegram », « Messaging Gateway », « Hermes Desktop » (connexion à un backend distant), « Multi-profile gateways » (veille), aide de `hermes cron create` (version locale 0.22.7).

## Règles communes à toutes les dispositions

- Un seul Hermes « maître » par assistant. La doc déconseille de faire pointer deux processus Hermes sur le même dossier de données (`~/.hermes` ou `%LOCALAPPDATA%\hermes`) : la mémoire se mélange.
- Ne jamais synchroniser le dossier de données Hermes par Dropbox, OneDrive ou iCloud (même raison, plus les secrets du `.env`).
- Un bot Telegram = un seul processus passerelle. Deux machines avec le même token Telegram se gênent (conflit de réception). Un deuxième assistant demande un deuxième bot.
- Telegram et les tâches planifiées fonctionnent seulement quand la machine qui porte la passerelle est allumée, éveillée, connectée à internet, avec la passerelle lancée.
- Les messages Telegram envoyés pendant que la passerelle est arrêtée attendent chez Telegram jusqu'à 24 heures. Au redémarrage, Hermes y répond dans l'ordre (comportement par défaut).

## Cas 1 : ordinateur fixe seul

Le cas le plus simple. Hermes, sa passerelle et ses tâches planifiées tournent sur le fixe.

- Installer Hermes (`mac.md` ou `windows.md`) et la passerelle en service (`hermes gateway install`).
- Désactiver la mise en veille (voir la fiche de l'OS).
- Windows : la passerelle démarre à l'ouverture de session. Prévoir la reconnexion après les redémarrages de mise à jour.
- Depuis le téléphone : Telegram.
- Hors du bureau : Telegram suffit dans la plupart des cas. Pour voir l'écran du fixe, Jump Desktop en accès sans surveillance (à configurer seulement si le client le demande).

## Cas 2 : ordinateur fixe + ordinateur portable

Recommandation : Hermes tourne sur le fixe. Le portable est un poste d'accès, il n'a pas son propre Hermes.

Pourquoi : la mémoire, les skills, les comptes connectés et les tâches planifiées restent à un seul endroit. Le fixe reste allumé, le portable peut être fermé sans rien casser.

Accès depuis le portable, du plus simple au plus complet :

| Méthode | Mise en place | Remarques |
|---|---|---|
| Telegram (application Telegram Desktop ou Telegram Web sur le portable) | Aucune, une fois le bot créé | Même conversation que sur le téléphone. Recommandé par défaut |
| Jump Desktop vers le fixe | Accès sans surveillance sur le fixe, compte Jump Desktop du client | Le client retrouve son écran complet |
| Hermes Desktop sur le portable, connecté au backend du fixe | Sur le fixe : `hermes serve` avec authentification. Sur le portable : Réglages, Gateways, « Remote gateway » | La doc recommande un réseau de confiance ou un VPN (Tailscale par exemple). Plus long à mettre en place : à réserver au suivi, à vérifier en conditions réelles avant de le proposer |

Synchronisation des fichiers : si Hermes doit travailler sur des documents que le client crée sur son portable, les mettre dans un dossier synchronisé déjà utilisé par le client (Drive, OneDrive, Dropbox) et accessible depuis le fixe. On synchronise les documents, jamais le dossier de données Hermes.

À éviter : deux Hermes indépendants (un sur chaque machine) avec le même bot Telegram. Si le client veut vraiment deux installations, chacune a son propre bot et sa propre mémoire. Une skill peut être copiée de l'une à l'autre (dossier de la skill).

## Cas 3 : ordinateur portable seul

Possible, avec des limites à expliquer clairement au client.

Ce qui se passe quand le portable est fermé, en veille ou éteint :

- Telegram : le bot ne répond pas. Les messages attendent jusqu'à 24 heures chez Telegram, puis Hermes y répond à la réouverture du portable. Au-delà de 24 heures, ils sont perdus pour Hermes.
- Tâches planifiées : elles ne se lancent pas. Au retour, selon le réglage `--catch-up` de chaque tâche : `on` lance une seule fois la tâche manquée au retour, `off` l'ignore. Une fenêtre de rattrapage (`--grace-minutes`, par défaut la moitié de la période, entre 2 et 120 minutes) limite ce rattrapage. Exemple : un résumé quotidien à 8 h avec le portable ouvert à 10 h peut être sauté. Ces options viennent de l'aide de la commande locale : à revalider sur la version du client.
- Sur MacBook, fermer l'écran met en veille, même avec `caffeinate` (doc officielle).

Réglages recommandés :

- Planifier les tâches à des heures où le portable est ouvert (ex. 9 h 30 plutôt que 7 h).
- Activer le rattrapage sur les tâches importantes (`--catch-up on`).
- Sur secteur, désactiver la veille pendant les heures de travail.
- Expliquer au client : « Si votre portable est fermé, Hermes ne vous répond pas sur Telegram. Il vous répondra à la réouverture. »

Si ces limites gênent le client : proposer le cas 4 (serveur), éventuellement au suivi J+30.

## Cas 4 : serveur (VPS)

Recommandé quand : le client n'a qu'un portable mais veut Telegram et les tâches planifiées en continu, ou plusieurs utilisateurs, ou une disponibilité forte. La doc officielle présente ce cas comme un usage normal (« un VPS à 5 dollars »).

### Avantages

- Disponible 24 h/24, indépendant de l'ordinateur du client.
- Mises à jour et sauvegardes centralisées.
- L'ordinateur du client reste propre (rien à installer, sauf éventuellement Hermes Desktop pour se connecter).

### Inconvénients

- Hermes n'a pas accès aux fichiers de l'ordinateur du client. Les documents doivent être dans un espace en ligne (Drive, OneDrive, Dropbox) connecté à Hermes.
- Abonnement mensuel en plus.
- Administration Linux (mises à jour, sécurité) : qui s'en charge après la journée ? À contractualiser.

### Installation (Linux, plateforme de niveau 1)

Sur le serveur, avec un utilisateur dédié (pas root) :

```bash
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
export PATH="$HOME/.local/bin:$PATH"
hermes doctor
hermes setup
hermes gateway setup        # Telegram
hermes gateway install      # service utilisateur systemd
sudo loginctl enable-linger NOM_UTILISATEUR   # le service continue après déconnexion SSH
```

Alternative : service système au démarrage, `sudo hermes gateway install --system`.

Telegram fonctionne en mode « polling » par défaut : le serveur va chercher les messages chez Telegram, aucun port entrant n'est à ouvrir.

### Hébergement en France ou dans l'UE

Fournisseurs possibles (tarifs et offres à vérifier le jour du devis) :

| Fournisseur | Localisation | Remarque |
|---|---|---|
| OVHcloud | France | Entreprise française |
| Scaleway | France | Entreprise française |
| Hetzner | Allemagne, Finlande | Peu cher, UE |
| Hermes Cloud (Nous Research) | à vérifier | Offre hébergée par l'éditeur, mentionnée dans la doc (Telegram via un bot partagé « Team Gateway »). Localisation des données et prix à vérifier |

Taille de machine : la doc ne donne pas de minimum. Partir sur 2 vCPU et 4 Go de RAM si le navigateur piloté est utilisé (à vérifier en charge réelle). Coût à vérifier.

### Sécurité minimale du serveur

- Connexion SSH par clé uniquement, mot de passe SSH désactivé.
- Pare-feu : n'ouvrir que SSH (aucun port nécessaire pour Telegram en polling).
- Mises à jour de sécurité automatiques du système.
- `.env` en droits 600 (fait par Hermes, à vérifier : `ls -l ~/.hermes/.env`).
- `TELEGRAM_ALLOWED_USERS` rempli (voir `telegram.md`).
- Si on veut utiliser Hermes Desktop ou l'interface web depuis le poste du client : passer par un VPN (Tailscale) ou un tunnel SSH. Ne pas exposer `hermes serve` sur internet avec un simple mot de passe (la doc le déconseille).
- Sauvegarde régulière : `hermes backup` (archive zip de la configuration, des skills, des sessions et des données). L'archive contient des secrets : la stocker chiffrée.

### Accès depuis l'ordinateur et le téléphone

- Téléphone et ordinateur : Telegram.
- Ordinateur, interface complète : Hermes Desktop, Réglages, Gateways, « Remote gateway » ou « SSH » (doc « Hermes Desktop », section « Connecting to a remote backend »). À tester avant de le proposer.
