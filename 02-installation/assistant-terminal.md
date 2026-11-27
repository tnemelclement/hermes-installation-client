# Assistant d'installation en terminal

`setup.sh` (Mac, et serveur Linux) et `setup.ps1` (Windows natif, sans WSL) déroulent l'installation pas à pas, dans le terminal du client. Ils appliquent les fiches de ce dossier (`mac.md`, `windows.md`, `dispositions.md`, `telegram.md`, `verification.md`) et `04-configuration-metier/` (skills, mémoire, garde-fous). Les fiches restent la référence en cas de doute.

Principes :

- Chaque étape affiche un en-tête (« Étape 3/9 »), une explication courte, puis demande : lancer, passer ou quitter.
- Chaque commande est affichée avant d'être lancée et demande une confirmation.
- Les secrets (clé d'API, token Telegram) sont saisis par le client, dans l'assistant officiel de Hermes ou en saisie masquée. Ils ne sont jamais affichés, ni écrits dans `setup.log`, `.setup-state` ou le rapport.
- La configuration de Hermes passe par ses propres commandes (`hermes setup`, `hermes model`, `hermes gateway setup`, `hermes config set`). Le script n'édite jamais `config.yaml`.

## Récupérer le repo chez le client

Le repo est privé. Ne jamais se connecter à son compte GitHub sur la machine du client. Deux méthodes.

### Méthode 1 (recommandée) : archive préparée la veille

Sur l'ordinateur de l'intervenant :

```bash
cd ~/dev/hermes-installation-client
git archive --format=zip --prefix=hermes-installation-client/ -o ~/Desktop/hermes-installation-client.zip main
```

L'archive ne contient que les fichiers suivis par git (pas `clients/`, pas de journal ni d'état). GitHub produit ses archives de la même façon (doc GitHub « Downloading source code archives »). Transmettre le zip au client : clé USB en présentiel, lien de partage de fichiers en distanciel (le presse-papiers ne passe pas en partage d'écran Jump Desktop).

Chez le client :

- Mac : double-cliquer sur le zip, puis dans Terminal :

```bash
cd ~/Downloads/hermes-installation-client
bash setup.sh
```

- Windows : clic droit sur le zip, « Extraire tout », puis dans PowerShell (pas en administrateur) :

```powershell
cd $HOME\Downloads\hermes-installation-client
Get-ChildItem -Recurse | Unblock-File
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup.ps1
```

`Unblock-File` retire la marque « fichier venu d'internet » posée par Windows sur le zip. `-Scope Process` ne change la stratégie d'exécution que pour cette fenêtre PowerShell.

### Méthode 2 : git clone avec un jeton temporaire en lecture seule

Si Git est déjà installé chez le client (souvent absent sur Windows, et sur Mac il demande les outils de développement Apple).

1. Sur github.com, compte de l'intervenant : Settings, Developer settings, Personal access tokens, Fine-grained tokens, Generate new token.
   - Expiration : la plus courte possible (date du jour ou du lendemain).
   - Repository access : Only select repositories, `hermes-installation-client`.
   - Permissions : Contents, Read-only. Rien d'autre.
2. Sur la machine du client :

```bash
git -c credential.helper= clone https://github.com/tnemelclement/hermes-installation-client.git
cd hermes-installation-client && ./setup.sh
```

Git demande un nom d'utilisateur (`tnemelclement`) et un mot de passe : coller le jeton à la place du mot de passe (doc GitHub « Managing your personal access tokens »). `-c credential.helper=` vide la liste des gestionnaires d'identifiants pour cette commande (doc git « gitcredentials ») : le jeton n'est enregistré ni dans le trousseau macOS ni dans Git Credential Manager.

3. Juste après le clone : supprimer le jeton sur GitHub (même page, Delete). Ne jamais mettre le jeton dans l'URL : il resterait écrit dans `.git/config`.

### Skills préparées pendant la pause

Le dossier `clients/` est ignoré par git : il n'est ni dans l'archive ni dans le clone. Créer sur la machine du client `clients/<nom-du-client>/skills/<nom-de-la-skill>/SKILL.md` dans le dossier du repo (clé USB, ou zip envoyé au client, voir `04-configuration-metier/01-installer-les-skills.md`). L'étape 8 les détecte et les coche par défaut.

## Lancer

| | Mac | Windows |
|---|---|---|
| Installation | `./setup.sh` | `.\setup.ps1` |
| Reprendre là où on s'est arrêté | `./setup.sh --reprendre` | `.\setup.ps1 -Reprendre` |
| Refaire ou commencer à une étape | `./setup.sh --etape 5` | `.\setup.ps1 -Etape 5` |
| Voir l'état des étapes | `./setup.sh --liste` | `.\setup.ps1 -Liste` |
| Repartir de zéro (efface l'état, pas Hermes) | `./setup.sh --recommencer` | `.\setup.ps1 -Recommencer` |
| Répétition sans rien exécuter | `./setup.sh --simulation` | `.\setup.ps1 -Simulation` |
| Répétition sans questions | `./setup.sh --simulation --oui` | `.\setup.ps1 -Simulation -Oui` |
| Aide | `./setup.sh --aide` | `.\setup.ps1 -Aide` |

Sur Windows, si PowerShell refuse de lancer le script : `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` dans la même fenêtre, ou `powershell -ExecutionPolicy Bypass -File .\setup.ps1`.

`--oui` n'est accepté qu'avec `--simulation`. Les réponses par défaut peuvent être réglées par variables d'environnement : `SETUP_DISPOSITION` (1 à 4), `SETUP_FOURNISSEUR` (1 à 3), `SETUP_TELEGRAM_IDS`, `SETUP_NOM`, `SETUP_ENTREPRISE`, `SETUP_METIER`, `SETUP_TON`, `SETUP_LANGUE`, `SETUP_CLIENT`, `SETUP_SKILLS` (`tout`, `aucun` ou `1,3`).

## Les 9 étapes

| # | Étape | Ce que fait l'assistant | Fiche |
|---|---|---|---|
| 1 | Vérifications préalables | Système et version, architecture, utilisateur (pas root, pas PowerShell administrateur), espace disque (10 Go par prudence), outils de l'installateur (Mac : git, curl, tar, SHA-256), accès à hermes-agent.nousresearch.com et à api.telegram.org, Hermes déjà présent ou non. Lecture seule | `mac.md`, `windows.md` |
| 2 | Disposition | Fixe, fixe + portable, portable seul, serveur. Affiche les conséquences. Portable seul : avertissement veille et accord du client. Fixe + portable : vérifie qu'on est sur le fixe. Serveur : renvoie vers `./setup.sh` sur le serveur Linux | `dispositions.md` |
| 3 | Installation | Mac/Linux : `curl -fsSL https://hermes-agent.nousresearch.com/install.sh \| bash -s -- --non-interactive`. Windows : `& ([scriptblock]::Create((irm https://hermes-agent.nousresearch.com/install.ps1))) -NonInteractive`, dans un PowerShell séparé. Puis `hermes --version` et `hermes doctor`. Si Hermes est déjà là : garder ou `hermes update` | `mac.md`, `windows.md` |
| 4 | Fournisseur et modèle | Lance l'assistant officiel choisi : `hermes setup --portal`, `hermes model` ou `hermes setup`. Le client saisit sa clé dans Hermes. Puis `hermes chat -Q -q "..."` et `hermes status` | `mac.md`, `windows.md` |
| 5 | Telegram | Guide BotFather et @userinfobot affiché, saisie des identifiants numériques autorisés, puis `hermes gateway setup` (token saisi masqué par Hermes) ou saisie masquée dans le script (écrit `TELEGRAM_BOT_TOKEN`, `TELEGRAM_ALLOWED_USERS`, `TELEGRAM_HOME_CHANNEL` dans le `.env`, méthode manuelle de la doc). Contrôle : token présent, liste autorisée identique, `GATEWAY_ALLOW_ALL_USERS` non activé. Test : `hermes send --to telegram:<identifiant> "..."` après `/start` du client | `telegram.md` |
| 6 | Démarrage automatique et veille | `hermes gateway install`, `hermes gateway status` (Windows : aussi `schtasks /Query /TN Hermes_Gateway`). Linux : `sudo loginctl enable-linger`. Mac : propose `sudo pmset -c sleep 0` (pas de veille sur secteur), avec deux confirmations, et note la valeur d'avant pour revenir en arrière. Windows : propose `powercfg /change standby-timeout-ac 0` | `mac.md`, `windows.md`, `dispositions.md` |
| 7 | Profil et mémoire | Questions : nom, entreprise, métier, ton, langue, interdits. La règle « aucun envoi sortant sans validation » est ajoutée d'office. Le texte est envoyé à Hermes (`hermes chat -Q --query-file`) qui l'enregistre avec son outil `memory`, puis le script vérifie `memories/USER.md` et `MEMORY.md`. Propose un `SOUL.md` (l'ancien est sauvegardé), le mode `approvals.mode manual` et `memory.write_approval` | `04-configuration-metier/03-memoire-et-profil.md`, `05-garde-fous.md` |
| 8 | Skills | Menu à cocher : skills de `clients/<nom>/skills/` (cochées) et exemples de `03-preparation-skills/skills-exemples/` (décochés, à adapter). Signale les champs `[...]` non remplis. Copie dans `skills/client/` du dossier de données Hermes, sauvegarde l'existant dans `.setup-sauvegardes/`. Puis `hermes skills list` et `hermes gateway restart` | `04-configuration-metier/01-installer-les-skills.md` |
| 9 | Vérification et rapport | `hermes --version`, `hermes doctor`, `hermes status`, test local, `hermes gateway status`. Tests guidés avec le client (réponse du bot, compte non autorisé, `/sethome`, redémarrage de la passerelle, lecture de fichier, redémarrage de l'ordinateur). Tâche planifiée de test, `hermes backup`. Écrit `rapport-installation-<date>.md` | `verification.md` |

## Fichiers produits (dans le dossier du repo, ignorés par git)

| Fichier | Contenu |
|---|---|
| `.setup-state` | État des étapes et réponses non secrètes (disposition, nom du client, identifiants Telegram autorisés). Sert à la reprise. `.setup-state-simulation` en simulation |
| `setup.log` | Journal horodaté : étapes, commandes lancées, codes retour. Jamais de secret, jamais la sortie des commandes |
| `rapport-installation-<date>.md` | Récapitulatif à joindre au PV (`05-restitution-formation/proces-verbal-fin-intervention.md`). Contient le nombre d'identifiants autorisés, pas les identifiants |
| `.setup-sauvegardes/` | Anciennes versions des skills remplacées |

Ces fichiers contiennent des informations sur le client (nom, entreprise). Ils restent chez lui. En fin de journée, garder le rapport dans le dossier client, puis supprimer le dossier du repo de la machine du client si on n'en a plus besoin.

## Mode simulation

`--simulation` affiche chaque commande au lieu de l'exécuter. Seules les vérifications en lecture seule de l'étape 1 (système, disque, accès réseau) sont réellement faites. Aucune commande `hermes`, aucune écriture hors du dossier du repo. Le rapport produit porte la mention SIMULATION. Utile pour répéter la journée ou montrer le déroulé au client.

## Dépannage

| Problème | Solution |
|---|---|
| `Permission denied` en lançant `./setup.sh` | `bash setup.sh` (droit d'exécution perdu, par exemple après un zip) |
| `hermes: command not found` après l'étape 3 | Ouvrir un nouveau Terminal (Mac : `source ~/.zshrc`), puis `./setup.sh --etape 3` pour revérifier |
| Windows : « l'exécution de scripts est désactivée » | `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`, puis relancer |
| Windows : `hermes` introuvable après l'installation | Nouveau PowerShell. En attendant : `& "$env:LOCALAPPDATA\hermes\bin\hermes.exe" --version` |
| Accents affichés en `?` sous Windows | Windows Terminal plutôt que l'ancien `cmd.exe` |
| L'installation échoue | Mac : fin de `~/.hermes/logs/install.log`. Windows : `%LOCALAPPDATA%\hermes\logs\install.log`. Puis `--etape 3` |
| La connexion Jump Desktop coupe | L'état est enregistré après chaque étape. Reconnecter, puis `./setup.sh --reprendre`. Une installation en cours continue sans la connexion |
| Ctrl+C par erreur | Même chose : `--reprendre` |
| Étape 5 : liste autorisée différente | Relancer `hermes gateway setup`, ou `--etape 5` |
| Étape 7 : le nom n'apparaît pas dans la mémoire | Certains modèles disent « c'est noté » sans enregistrer (doc). Relancer l'étape, ou le demander dans une session `hermes` |
| Fenêtre UAC non contrôlable à distance (Windows) | Le client clique lui-même sur Oui |
| Annuler le réglage de veille | Commande indiquée dans le rapport (`sudo pmset -c sleep N` ou `powercfg /change standby-timeout-ac N`) |

## À vérifier sur une vraie machine

1. `setup.ps1` testé seulement en simulation, avec PowerShell 7 sur Mac. Le premier passage réel sur Windows 10 et Windows 11, avec Windows PowerShell 5.1, est à faire avant la première journée client.
2. Installateur avec `--non-interactive` / `-NonInteractive` suivi des assistants `hermes setup` et `hermes gateway setup` lancés séparément : enchaînement documenté, pas encore testé sur une machine neuve.
3. Lecture de la valeur de veille Windows (`powercfg /query`) : dépend de la langue de Windows.
4. `pmset -c sleep 0` et `powercfg /change standby-timeout-ac 0` sont des commandes du système, pas de Hermes : comportement à confirmer selon les versions.
5. Mac Intel : la doc « Installation » renvoie vers `install.sh`, à tester.
6. Message de `hermes send` vers un client qui n'a pas encore envoyé `/start` : échec attendu côté Telegram, d'où la consigne affichée.
