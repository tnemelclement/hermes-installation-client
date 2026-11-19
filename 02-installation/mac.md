# Installation sur Mac

Durée visée : 30 minutes (hors Telegram). Sources : doc « Installation », « Platform Support », « Messaging Gateway », « Multi-profile gateways » (voir `SOURCES.md`).

## Prérequis

- Mac à puce Apple. L'installateur macOS de Hermes Desktop est réservé aux puces Apple. Mac Intel : pas d'application Desktop. La ligne de commande y est mentionnée comme possible dans une page de la doc et « non prise en charge » dans une autre : à vérifier, sinon option serveur.
- Session macOS du client avec droits administrateur (pour les autorisations système).
- Compte du fournisseur de modèle prêt (le client saisit la clé ou se connecte en OAuth).
- Pour la ligne de commande : Git, curl, tar. Si Git manque, macOS propose d'installer les outils de développement en ligne de commande au premier appel de `git` (à vérifier sur la machine).

## Étape 1 : installer Hermes

### Option A (recommandée) : ligne de commande, puis service

Ouvrir l'application Terminal (Applications, Utilitaires, Terminal) et lancer :

```bash
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
```

Le script installe Hermes dans `~/.hermes/hermes-agent/`, crée la commande `hermes` dans `~/.local/bin/` et les données dans `~/.hermes/`. En mode interactif, il enchaîne sur l'assistant de configuration. Le journal d'installation est dans `~/.hermes/logs/install.log`.

Une fois fini, recharger le shell, puis vérifier :

```bash
source ~/.zshrc
hermes --version
hermes doctor
```

Pour avoir aussi l'application après une installation en ligne de commande :

```bash
hermes desktop
```

Cette commande construit et lance l'application. Prévoir du temps la première fois (durée à vérifier).

### Option B : paquet Hermes Desktop seul

1. Télécharger le paquet macOS sur https://hermes-agent.nousresearch.com/
2. Ouvrir le DMG, copier `Hermes.app` dans Applications.
3. Lancer Hermes depuis Applications.

Le paquet contient tout (agent, Python, dépendances). Les mises à jour se font par le bouton de mise à jour de l'application. Limite : voir l'avertissement dans `arbre-decision.md` sur la passerelle quand l'application est fermée.

## Étape 2 : choisir le modèle

Le client est devant l'écran. Il saisit lui-même la clé ou se connecte.

```bash
hermes setup          # assistant complet
hermes model          # seulement le fournisseur et le modèle
hermes setup --portal # si abonnement Nous Portal : connexion OAuth, modèle et outils (recherche web, images, voix, navigateur) en une fois
```

La clé est enregistrée dans `~/.hermes/.env`. Les réglages vont dans `~/.hermes/config.yaml`. Ne jamais modifier `config.yaml` à la main : utiliser `hermes config set CLE VALEUR`.

Test immédiat :

```bash
hermes chat -q "Bonjour, réponds en une phrase en français."
```

## Étape 3 : passerelle (Telegram et tâches planifiées)

La passerelle est le processus qui reçoit les messages Telegram et lance les tâches planifiées (le planificateur tourne dans la passerelle et vérifie les tâches toutes les 60 secondes). Configuration de Telegram : `telegram.md`.

Ensuite, installer la passerelle comme service macOS (launchd), pour qu'elle démarre seule :

```bash
hermes gateway install
hermes gateway status
```

Commandes utiles :

```bash
hermes gateway start
hermes gateway stop
hermes gateway restart
hermes logs           # journaux (option -f pour suivre en direct)
```

Le journal de la passerelle est aussi dans `~/.hermes/logs/gateway.log`.

## Étape 4 : empêcher la mise en veille (Mac fixe, ou portable qui reste branché)

Une machine en veille ne répond plus sur Telegram et ne lance pas les tâches planifiées.

- Mac fixe (iMac, Mac mini, Mac Studio) : Réglages Système, Énergie (ou Économiseur d'énergie selon la version), activer l'option qui empêche la mise en veille automatique quand l'écran est éteint. Libellé exact selon la version de macOS : à vérifier.
- Solution documentée par Hermes : `caffeinate`, intégré à macOS.

```bash
caffeinate -i -w $(cat ~/.hermes/gateway.pid) &   # garde le Mac éveillé tant que la passerelle tourne
pmset -g assertions | grep -iE 'caffeinate|prevent'   # vérifier
```

`caffeinate` ne s'applique qu'à la session en cours : après un redémarrage, il faut le relancer (à automatiser, à vérifier). Il ne peut pas empêcher la veille quand on ferme l'écran d'un MacBook (doc officielle).

## Étape 5 : autorisations macOS

Selon les outils utilisés (navigateur piloté, contrôle de l'ordinateur), macOS peut demander des autorisations (Accessibilité, Enregistrement de l'écran, accès aux fichiers). Le client les accorde lui-même dans Réglages Système, Confidentialité et sécurité. N'accorder que ce qui sert aux cas d'usage retenus.

## Emplacements utiles

| Élément | Chemin |
|---|---|
| Réglages | `~/.hermes/config.yaml` |
| Secrets (clés, token Telegram) | `~/.hermes/.env` |
| Skills | `~/.hermes/skills/` |
| Mémoire | `~/.hermes/memories/` (MEMORY.md, USER.md) |
| Personnalité | `~/.hermes/SOUL.md` |
| Journaux | `~/.hermes/logs/` |

## Si ça bloque

| Problème | Solution |
|---|---|
| `hermes: command not found` | Recharger le shell (`source ~/.zshrc`) ou ouvrir un nouveau Terminal. Vérifier que `~/.local/bin` est dans le PATH. |
| Clé d'API refusée | `hermes model` et resaisir (le client). |
| Configuration manquante après mise à jour | `hermes config check` puis `hermes config migrate` |
| La passerelle ne trouve pas Node.js ou ffmpeg | Voir la FAQ officielle, section « macOS: Node.js / ffmpeg / other tools not found by gateway ». |
| Tout autre souci | `hermes doctor`, puis `hermes doctor --fix` si proposé. |
