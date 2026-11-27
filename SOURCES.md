# Sources

Pages consultées le 19 novembre 2026. Les commandes ont aussi été contrôlées avec l'aide intégrée (`--help`) de l'installation locale de Clément : Hermes Agent v0.22.7 (2026.9.24), canal stable, macOS. Aucune donnée, clé ou configuration de cette installation n'a été copiée dans ce repo.

## Documentation officielle Hermes Agent

Index : https://hermes-agent.nousresearch.com/docs/llms.txt (version complète : `/docs/llms-full.txt`).

| Page | URL | Utilisée dans |
|---|---|---|
| Accueil de la doc | https://hermes-agent.nousresearch.com/docs | README |
| Installation | https://hermes-agent.nousresearch.com/docs/getting-started/installation | mac.md, windows.md, dispositions.md |
| Platform Support | https://hermes-agent.nousresearch.com/docs/getting-started/platform-support | arbre-decision.md, mac.md, windows.md |
| Quickstart | https://hermes-agent.nousresearch.com/docs/getting-started/quickstart | mac.md, windows.md |
| Updating & Uninstalling | https://hermes-agent.nousresearch.com/docs/getting-started/updating | faq-depannage.md |
| Windows (Native) Guide | https://hermes-agent.nousresearch.com/docs/user-guide/windows-native | windows.md |
| Windows (WSL2) Guide | https://hermes-agent.nousresearch.com/docs/user-guide/windows-wsl-quickstart | arbre-decision.md |
| Hermes Desktop (dont « Connecting to a remote backend ») | https://hermes-agent.nousresearch.com/docs/user-guide/desktop | arbre-decision.md, dispositions.md |
| Messaging Gateway | https://hermes-agent.nousresearch.com/docs/user-guide/messaging | telegram.md, garde-fous, faq |
| Telegram | https://hermes-agent.nousresearch.com/docs/user-guide/messaging/telegram | telegram.md, dispositions.md |
| Multi-profile gateways (section « Keeping the host awake ») | https://hermes-agent.nousresearch.com/docs/user-guide/multi-profile-gateways | mac.md, dispositions.md |
| Profiles | https://hermes-agent.nousresearch.com/docs/user-guide/profiles | 03-memoire-et-profil.md |
| Skills System (format SKILL.md, /learn, write_approval) | https://hermes-agent.nousresearch.com/docs/user-guide/features/skills | 03-preparation-skills, 01-installer-les-skills.md |
| Bundled Skills Catalog | https://hermes-agent.nousresearch.com/docs/reference/skills-catalog | cas-usage-par-metier.md, 01-installer-les-skills.md |
| Google Workspace (skill) | https://hermes-agent.nousresearch.com/docs/user-guide/skills/google-workspace | 02-connexion-des-comptes.md |
| Persistent Memory | https://hermes-agent.nousresearch.com/docs/user-guide/features/memory | 03-memoire-et-profil.md, faq |
| Personality & SOUL.md | https://hermes-agent.nousresearch.com/docs/user-guide/features/personality | 03-memoire-et-profil.md |
| Scheduled Tasks (Cron) | https://hermes-agent.nousresearch.com/docs/user-guide/features/cron | 04-taches-planifiees.md |
| Security (approbations, autorisations) | https://hermes-agent.nousresearch.com/docs/user-guide/security | 05-garde-fous.md, securite-rgpd.md |
| MCP Integration | https://hermes-agent.nousresearch.com/docs/user-guide/features/mcp | 02-connexion-des-comptes.md |
| Local Models | https://hermes-agent.nousresearch.com/docs/user-guide/local-models | securite-rgpd.md |
| Nous Portal | https://hermes-agent.nousresearch.com/docs/integrations/nous-portal | mac.md, windows.md |
| Fallback Providers | https://hermes-agent.nousresearch.com/docs/user-guide/features/fallback-providers | faq-depannage.md |
| CLI Commands Reference | https://hermes-agent.nousresearch.com/docs/reference/cli-commands | toutes les fiches |
| FAQ & Troubleshooting | https://hermes-agent.nousresearch.com/docs/reference/faq | faq-depannage.md, securite-rgpd.md |

Skills locales consultées (lecture seule) : `hermes-agent` (hub de référence), `hermes-agent-skill-authoring` (format et en-tête des SKILL.md), `email/himalaya`, `email/email-inbox-triage`, `productivity/google-workspace`.

## Assistant d'installation (setup.sh, setup.ps1)

Contrôlé le 27 novembre 2026 avec la doc ci-dessus (pages Installation, Windows (Native) Guide, Telegram, Messaging Gateway, Persistent Memory, Personality & SOUL.md, Skills System, Multi-profile gateways, section « Keeping the host awake ») et l'aide `--help` de l'installation locale (Hermes Agent v0.23.3, canal stable, macOS), en lecture seule. Options de l'installateur vérifiées dans la doc : `--non-interactive` (POSIX) et `-NonInteractive` (Windows). Comportement de `hermes gateway setup` pour Telegram (token masqué, liste autorisée, canal maison) vérifié dans la doc « Telegram », Step 5.

| Page | URL | Utilisée dans |
|---|---|---|
| Managing your personal access tokens (GitHub) | https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens | assistant-terminal.md (clone avec jeton temporaire) |
| Downloading source code archives (GitHub) | https://docs.github.com/en/repositories/working-with-files/using-files/downloading-source-code-archives | assistant-terminal.md (archive) |
| Caching your GitHub credentials in Git (GitHub) | https://docs.github.com/en/get-started/git-basics/caching-your-github-credentials-in-git | assistant-terminal.md |
| gitcredentials (git) | https://git-scm.com/docs/gitcredentials | assistant-terminal.md (`-c credential.helper=`) |

Les commandes `pmset` (macOS) et `powercfg` (Windows) proposées pour la veille sont des commandes du système, pas de Hermes : à confirmer selon les versions.

## Documentation Jump Desktop

| Page | URL | Utilisée dans |
|---|---|---|
| Téléchargement de Connect | https://jumpdesktop.com/connect/ | jump-desktop-procedure-client.md |
| Install and uninstall Jump Desktop Connect | https://docs.jumpdesktop.com/connect/install/ | jump-desktop-procedure-client.md |
| Add a computer with a Connect Code | https://docs.jumpdesktop.com/connect/connect-codes/ | jump-desktop-procedure-client.md, prise-en-main-a-distance.md |
| Grant macOS permissions to Connect | https://docs.jumpdesktop.com/connect/macos-permissions/ | jump-desktop-procedure-client.md |
| Ask to share a screen | https://docs.jumpdesktop.com/viewer/session/ask-to-share-screen/ | prise-en-main-a-distance.md |
| Remote support | https://docs.jumpdesktop.com/viewer/workflows/remote-support/ | prise-en-main-a-distance.md |
| Set up unattended access | https://docs.jumpdesktop.com/connect/unattended-access/ | prise-en-main-a-distance.md |

## Points marqués « à vérifier »

Récapitulatif de ce qui n'est pas confirmé par la doc. À trancher avant la première intervention réelle.

Hermes, installation et compatibilité :

1. Mac Intel : la page Installation (version du 27 novembre 2026) précise que seul le paquet Desktop exclut les Mac Intel et renvoie vers `install.sh`. À tester sur une vraie machine.
2. Paquet Hermes Desktop seul : la passerelle Telegram et les tâches planifiées tournent-elles quand l'application est fermée ? En attendant, installer la ligne de commande et `hermes gateway install`.
3. Durée de `hermes desktop` (construction de l'application) après une installation en ligne de commande.
4. Espace disque nécessaire (aucun chiffre dans la doc ; 10 Go indiqués par prudence).
5. Libellés exacts des réglages de veille macOS et Windows selon les versions.
6. Relance automatique de `caffeinate` après redémarrage du Mac.
7. Windows : ouverture de session automatique après les redémarrages de mise à jour, et contrôle à distance des fenêtres UAC via Jump Desktop.
8. Comportement exact du rattrapage des tâches planifiées (`--catch-up`, `--grace-minutes`) sur la version installée chez le client (vérifié seulement dans l'aide locale).
9. Transcription des vocaux Telegram : service STT à configurer selon le fournisseur.
10. Taille de serveur minimale et coût des VPS ; localisation et prix de Hermes Cloud.
11. Accès depuis un portable à un backend distant (Hermes Desktop, `hermes serve`) : à tester avant de le proposer.

Comptes et connecteurs :

12. Outlook / Microsoft 365 : IMAP souvent désactivé ; pas de skill Outlook, agenda ou OneDrive fournie trouvée.
13. Création de brouillons directement dans la messagerie selon le connecteur (himalaya, google-workspace).
14. Durée de la configuration Google Workspace (projet Google Cloud et OAuth).
15. Serveur MCP ou API des logiciels de facturation et de comptabilité (Pennylane, Abby, Tiime, Indy, Sellsy, Axonaut, Quickbooks, autres).
16. Emplacement des jetons OAuth selon les skills.

Jump Desktop :

17. Le client doit-il créer un compte Jump Desktop pour valider le Connect Code (« Sign in to Allow ») ?

Juridique et fournisseurs :

18. Conditions de chaque fournisseur de modèle : localisation, non-entraînement, conservation, DPA.
19. Mentions obligatoires sur devis et relances, taux de TVA : à confirmer avec le client ou son expert-comptable.

Assistant d'installation :

20. `setup.ps1` testé seulement en simulation (PowerShell 7 sur Mac). Premier passage réel à faire sur Windows 10 et 11 avec Windows PowerShell 5.1.
21. Enchaînement installateur non interactif puis `hermes setup` et `hermes gateway setup` lancés à part : à tester sur une machine neuve.
22. Lecture de la valeur de veille Windows par `powercfg /query` : dépend de la langue du système.
