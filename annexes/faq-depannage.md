# FAQ et dépannage

Sources : FAQ officielle, doc « Telegram », « Messaging Gateway », « Updating & Uninstalling », « Windows (Native) Guide », aide de la version locale 0.22.7.

## Hermes ne répond plus sur Telegram

Dans l'ordre :

1. La machine qui porte Hermes est-elle allumée, éveillée, connectée ? (Portable fermé = pas de réponse.) Sur Windows, la session est-elle ouverte ?
2. `hermes gateway status`. Arrêtée : `hermes gateway start`. Bloquée : `hermes gateway restart`.
3. Journaux : `hermes logs` (ou `hermes logs -f` pour suivre), fichier `logs/gateway.log` du dossier de données Hermes.
4. Message « heartbeat stale » ou « degraded » dans `hermes gateway status` : redémarrer la passerelle.
5. Erreur de token : le token a-t-il été révoqué dans BotFather ? Relancer `hermes gateway setup`.
6. Utilisateur refusé : vérifier l'identifiant numérique dans `TELEGRAM_ALLOWED_USERS`, ou approuver par appairage (`hermes pairing list`, `hermes pairing approve telegram CODE`).
7. Conflit : le même token est-il utilisé sur une autre machine ou un autre profil ? Un seul processus par bot.
8. Le modèle répond-il ? `hermes chat -q "test"` sur la machine. Sinon : crédit épuisé, clé expirée, fournisseur en panne (voir ci-dessous).
9. Windows : la passerelle ne redémarre pas après un redémarrage. `schtasks /Query /TN Hermes_Gateway /V /FO LIST` pour voir la raison.

Les messages envoyés pendant la coupure sont gardés par Telegram jusqu'à 24 heures.

## Hermes répond « clé invalide », « crédit insuffisant » ou erreur 429

- Clé invalide : `hermes model` et le client resaisit la clé.
- Crédit : recharger chez le fournisseur.
- 429 (trop de requêtes) : limite du fournisseur. Attendre, ou configurer un fournisseur de secours (doc « Fallback Providers »).

## Mises à jour

| Installation | Mise à jour |
|---|---|
| Ligne de commande (Mac, Windows, Linux) | `hermes update` (suit les versions stables par défaut). `hermes update --check` pour voir sans installer. `hermes update --backup` fait une sauvegarde avant |
| Hermes Desktop Mac | Bouton de mise à jour de l'application |
| Hermes Desktop Windows (MSIX) | Bouton de mise à jour, via App Installer |
| Microsoft Store | Mises à jour du Store |

Après une mise à jour : `hermes gateway status`, puis un message test sur Telegram. Si la configuration semble incomplète : `hermes config check` puis `hermes config migrate`.

Conseil : ne pas mettre à jour la veille d'une échéance importante du client. Faire les mises à jour au suivi, ou laisser le client les faire avec la procédure ci-dessus.

## Coûts du modèle

- Hermes est gratuit (open source, MIT). Le client paie le fournisseur du modèle.
- Suivre : `hermes insights` (tokens, coûts, activité ; option `--days 30`).
- Ce qui fait monter le coût : longues conversations sans `/new`, tâches planifiées trop fréquentes, gros documents lus en entier, modèle haut de gamme pour des tâches simples.
- Pour baisser : `/new` régulièrement, espacer les tâches planifiées, choisir un modèle moins cher pour les tâches planifiées (`hermes config set cron.model NOM`, doc « Scheduled Tasks »), plafond de dépense chez le fournisseur.
- Modèle local : coût du modèle nul, mais demande une machine puissante, et la qualité est moindre (voir `securite-rgpd.md`).
- Prix des fournisseurs : à vérifier sur leur site au moment du devis. Ne pas citer de chiffre de mémoire.

## « Hermes dit qu'il a retenu, mais il a oublié »

D'après la doc : vérifier que l'écriture a eu lieu dans `memories/MEMORY.md` ou `USER.md`. Certains modèles confirment sans enregistrer. Demander explicitement « utilise ton outil memory pour enregistrer... ». La mémoire est relue au début de la session suivante : faire `/new`.

## « La skill n'apparaît pas »

- `hermes skills list` : la skill est-elle listée ? Sinon, vérifier le chemin et le nom du fichier (`SKILL.md`, en majuscules).
- En-tête mal formé : le fichier doit commencer par `---` dès le premier caractère, sans ligne vide ni BOM (attention aux fichiers enregistrés avec le Bloc-notes sur un ancien Windows).
- Sur Telegram : `hermes gateway restart` pour mettre à jour le menu.

## « La tâche planifiée n'est pas arrivée »

- `hermes cron list` : est-elle active ou en pause ?
- `hermes cron runs` : a-t-elle tourné ? État « blocked_config » : clé du modèle absente, skill non prête ou cible de livraison inconnue (Hermes envoie une alerte et ne consomme rien).
- La machine était-elle éteinte à l'heure prévue ?
- La conversation maison est-elle définie (`/sethome`) ?

## Désinstaller

`hermes uninstall --dry-run` d'abord pour voir ce qui serait supprimé. Hermes Desktop Windows : Paramètres, Applications. Ne jamais supprimer le dossier de données à la main pour « réparer ».
