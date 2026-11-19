# Installation sur Windows

Durée visée : 30 minutes (hors Telegram). Sources : doc « Windows (Native) Guide », « Installation », « Platform Support » (voir `SOURCES.md`).

## Compatibilité (vérifiée dans la doc)

| Cas | Ce qui est possible |
|---|---|
| Windows 10 ou 11, x86_64 ou ARM64 | Installation native en ligne de commande (`install.ps1`), plateforme de niveau 1 (Tier 1) |
| Windows 11 22H2 ou plus récent | En plus : paquet Hermes Desktop (MSIX, via App Installer) |
| Windows 10 | Pas de paquet MSIX. Ligne de commande seulement |
| WSL2 | Possible, pas nécessaire. Données séparées de l'installation native |

En natif, sont pris en charge : ligne de commande, interface TUI, passerelle de messagerie (Telegram et autres), tâches planifiées, navigateur piloté, serveurs MCP, tableau de bord web, démarrage automatique à l'ouverture de session.

Les commandes du terminal de Hermes passent par Git Bash. Si Git est absent, l'installateur installe une version de Git for Windows vérifiée.

## Prérequis

- Session Windows du client. Pas besoin de droits administrateur pour installer Hermes en ligne de commande. Le démarrage automatique (`hermes gateway install`) demande une validation UAC une fois.
- PowerShell ou Windows Terminal (installé par défaut sur Windows 11).
- Compte du fournisseur de modèle prêt.

## Étape 1 : installer Hermes

### Option A (recommandée) : ligne de commande, puis service

Ouvrir PowerShell (touche Windows, taper « PowerShell », Entrée). Ne pas l'ouvrir en administrateur, ce n'est pas nécessaire. Lancer :

```powershell
iex (irm https://hermes-agent.nousresearch.com/install.ps1)
```

L'installateur place Hermes dans `%LOCALAPPDATA%\hermes\` et ajoute `hermes` au PATH de l'utilisateur. Fermer PowerShell et en ouvrir un nouveau, puis vérifier :

```powershell
Get-Command hermes
hermes --version
hermes doctor
```

Pour avoir aussi l'application après l'installation en ligne de commande : `hermes desktop` (construction de l'application, durée à vérifier).

### Option B : paquet Hermes Desktop (Windows 11 22H2 ou plus récent)

1. Télécharger le paquet Windows sur https://hermes-agent.nousresearch.com/
2. Ouvrir le fichier `.appinstaller` avec App Installer de Windows. Il installe le paquet MSIX signé.
3. Lancer Hermes depuis le menu Démarrer.

Les mises à jour passent par le bouton de mise à jour de l'application et App Installer. Le paquet expose les commandes `hermes`, `hermes-agent` et `hermes-acp`. Limite : voir l'avertissement dans `arbre-decision.md` sur la passerelle quand l'application est fermée.

## Étape 2 : choisir le modèle

Le client saisit lui-même la clé ou se connecte.

```powershell
hermes setup
hermes model
hermes setup --portal   # si abonnement Nous Portal (modèle + outils web, images, voix, navigateur)
```

La doc recommande Nous Portal sur Windows pour éviter de configurer une clé par outil. Ce n'est pas obligatoire.

Test :

```powershell
hermes chat -q "Bonjour, réponds en une phrase en français."
```

Les secrets sont dans `%LOCALAPPDATA%\hermes\.env`. Ne pas mettre de clé dans les variables d'environnement Windows. Ne pas modifier `config.yaml` à la main : `hermes config set CLE VALEUR`.

## Étape 3 : passerelle (Telegram et tâches planifiées)

Configurer Telegram avec `telegram.md`, puis installer le démarrage automatique :

```powershell
hermes gateway install
hermes gateway status
```

Sous Windows, cela crée une tâche planifiée `Hermes_Gateway` qui démarre à l'ouverture de session, sans droits élevés (une validation UAC à l'enregistrement). Si une stratégie de groupe bloque les tâches planifiées, Hermes passe par le dossier Démarrage.

Conséquence importante : la passerelle tourne quand le client a ouvert sa session Windows. Session fermée ou ordinateur éteint : plus de Telegram, plus de tâches planifiées. Un service Windows est possible (nssm, sc create) mais la doc le déconseille dans le cas courant.

Commandes utiles :

```powershell
hermes gateway start
hermes gateway stop
hermes gateway restart
hermes gateway uninstall
hermes logs
```

## Étape 4 : mise en veille

Paramètres, Système, Alimentation (et batterie) : régler la mise en veille sur « Jamais » quand l'ordinateur est branché (libellés selon la version de Windows, à vérifier). Fermer le capot d'un portable met en veille selon le réglage « Lorsque je ferme le capot » du Panneau de configuration, Options d'alimentation (à vérifier).

Configurer aussi l'ouverture de session automatique après un redémarrage (mise à jour Windows de nuit) : sinon la passerelle ne redémarre pas tant que personne ne se connecte. À évaluer avec le client selon la sécurité des locaux.

## Windows ARM

Pris en charge en natif, avec des limites documentées : pas de transcription vocale locale Faster-Whisper (utiliser un service de transcription en ligne), pas de l'extension Google Chat, Chromium x64 émulé.

## Emplacements utiles

| Élément | Chemin |
|---|---|
| Données, réglages, secrets, skills, journaux | `%LOCALAPPDATA%\hermes\` |
| Commandes | `%LOCALAPPDATA%\hermes\bin\` |
| Code (installation en ligne de commande) | `%LOCALAPPDATA%\hermes\hermes-agent\` |

## Si ça bloque

| Problème | Solution |
|---|---|
| `hermes` introuvable juste après l'installation | Ouvrir un nouveau PowerShell. En attendant : `& "$env:LOCALAPPDATA\hermes\bin\hermes.exe"` |
| Erreur `The assignment expression is not valid` | Utiliser la forme simple `iex (irm ...)` ci-dessus. |
| Caractères accentués affichés en `?` | Utiliser Windows Terminal plutôt que l'ancien `cmd.exe`. |
| La passerelle ne redémarre pas après un redémarrage | `hermes gateway status`, puis `schtasks /Query /TN Hermes_Gateway /V /FO LIST` |
| Antivirus d'entreprise qui bloque | À voir avec le prestataire informatique du client. Ne jamais désactiver la sécurité Windows. |
| Tout autre souci | `hermes doctor` |

Ne jamais supprimer `%LOCALAPPDATA%\hermes` pour « réparer » : cela efface aussi la mémoire, les skills et les réglages du client. Utiliser `hermes uninstall --dry-run` pour voir ce qui serait supprimé.
