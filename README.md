# Installation de Hermes chez un client, en une journée

## Objectif

Ce repo décrit le process complet pour installer et configurer Hermes Agent chez un client en une seule journée, sur place ou à distance. À la fin de la journée, le client a un Hermes qui tourne sur sa machine (Windows ou Mac) ou sur un serveur, qu'il pilote depuis son ordinateur et depuis son téléphone via Telegram, avec des skills adaptées à son métier et une formation de base.

Hermes Agent est un agent open source de Nous Research. Le logiciel est gratuit (licence MIT). Le client paie l'usage du modèle d'IA auprès du fournisseur choisi (source : FAQ officielle, voir `SOURCES.md`).

Règle de base pour toute la journée : Hermes prépare, le client valide. Aucun mail, aucune relance, aucun devis ne part sans validation explicite du client.

## Démarrage rapide (installation chez le client)

Un assistant en terminal déroule l'installation pas à pas : vérifications, disposition, installation de Hermes, modèle, Telegram, démarrage automatique, mémoire du client, skills, vérification finale et rapport. Détail, reprise et dépannage : `02-installation/assistant-terminal.md`.

Mac (Terminal) :

```bash
git clone https://github.com/tnemelclement/hermes-installation-client.git && cd hermes-installation-client && ./setup.sh
```

Windows (PowerShell, pas en administrateur) :

```powershell
git clone https://github.com/tnemelclement/hermes-installation-client.git; cd hermes-installation-client
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup.ps1
```

Le repo est privé : ne jamais se connecter à son compte GitHub chez le client. Utiliser une archive préparée la veille ou un jeton temporaire en lecture seule, à supprimer juste après (procédure dans `assistant-terminal.md`, section « Récupérer le repo chez le client »).

Reprise après une coupure : `./setup.sh --reprendre` (Windows : `.\setup.ps1 -Reprendre`). Répétition sans rien installer : `./setup.sh --simulation` (Windows : `.\setup.ps1 -Simulation`).

## La journée en un coup d'oeil

| Horaire | Étape | Livrable |
|---|---|---|
| 9 h 00 - 9 h 15 | Accueil, cadre, sécurité | Règles du jour comprises |
| 9 h 15 - 10 h 30 | Cadrage : questionnaire | Questionnaire rempli |
| 10 h 30 - 10 h 45 | Priorisation | Cahier des charges de la journée signé |
| 10 h 45 - 11 h 00 | Pause, tampon | |
| 11 h 00 - 12 h 30 | Prise en main de l'ordinateur, installation Hermes, modèle, Telegram | Hermes répond sur PC et sur Telegram |
| 12 h 30 - 13 h 45 | Déjeuner client. L'intervenant prépare les skills | 2 à 4 skills prêtes |
| 13 h 45 - 15 h 20 | Configuration métier : skills, comptes, mémoire, tâches planifiées, garde-fous, tests réels | Cas réels testés |
| 15 h 20 - 15 h 35 | Tampon | |
| 15 h 35 - 15 h 50 | Restitution | Client sait ce qui est en place |
| 15 h 50 - 17 h 20 | Formation (1 h 30) | Exercices faits sur PC et Telegram |
| 17 h 20 - 17 h 30 | Clôture | PV signé, date du suivi J+7 |

Détail minuté, variantes distanciel et présentiel : `deroule-journee.md`.

## Comment utiliser ce repo

1. J-7 : envoyer le mail `00-avant-la-journee/mail-preparation.txt` et la checklist client. Faire installer Jump Desktop Connect si la journée est à distance.
2. J-1 : appel de 15 minutes avec la checklist J-1. Tester la connexion Jump Desktop.
3. Jour J matin : dérouler `01-cadrage-questions/` dans l'ordre (questionnaire, grille, cahier des charges).
4. Installation : lancer l'assistant (`./setup.sh` ou `.\setup.ps1`, voir « Démarrage rapide »). Il suit `02-installation/arbre-decision.md` et les fiches qui en dépendent, qui restent la référence en cas de doute.
5. Pause déjeuner : `03-preparation-skills/methode-pause.md` et partir des exemples de `skills-exemples/`.
6. Après-midi : `04-configuration-metier/`, puis `05-restitution-formation/`.
7. En cas de retard : `annexes/plan-b-retard.md`.

Copier ce repo ou imprimer les fiches pour chaque client. Les skills préparées pour un client vont dans `clients/<nom>/skills/` sur sa machine : ce dossier est ignoré par git, comme l'état, le journal et les rapports de l'assistant. Ne jamais écrire dans ce repo une clé d'API, un token Telegram, un mot de passe ou une donnée client. Les fiches remplies vont dans le dossier client, pas ici.

Ce qui n'est pas confirmé par la documentation officielle de Hermes ou de Jump Desktop est marqué « à vérifier ». Les sources sont listées dans `SOURCES.md`.

## Arborescence

```
.
├── README.md
├── setup.sh                  (assistant d'installation Mac et serveur Linux)
├── setup.ps1                 (assistant d'installation Windows)
├── deroule-journee.md
├── SOURCES.md
├── 00-avant-la-journee/
│   ├── checklist-client-j7-j1.md
│   ├── jump-desktop-procedure-client.md
│   ├── mail-preparation.txt
│   └── checklist-intervenant.md
├── 01-cadrage-questions/
│   ├── questionnaire-matin.md
│   ├── grille-priorisation.md
│   ├── cahier-des-charges-journee.md
│   └── cas-usage-par-metier.md
├── 02-installation/
│   ├── arbre-decision.md
│   ├── assistant-terminal.md
│   ├── mac.md
│   ├── windows.md
│   ├── dispositions.md
│   ├── telegram.md
│   ├── verification.md
│   └── prise-en-main-a-distance.md
├── 03-preparation-skills/
│   ├── methode-pause.md
│   ├── gabarit-SKILL.md
│   └── skills-exemples/
│       ├── tri-mails-brouillons/SKILL.md
│       ├── relances-factures-impayees/SKILL.md
│       ├── preparation-devis/SKILL.md
│       ├── resume-reunion/SKILL.md
│       └── veille-secteur/SKILL.md
├── 04-configuration-metier/
│   ├── 01-installer-les-skills.md
│   ├── 02-connexion-des-comptes.md
│   ├── 03-memoire-et-profil.md
│   ├── 04-taches-planifiees.md
│   ├── 05-garde-fous.md
│   └── 06-tests-cas-reels.md
├── 05-restitution-formation/
│   ├── deroule-restitution.md
│   ├── plan-formation.md
│   ├── fiche-memo-client.md
│   ├── proces-verbal-fin-intervention.md
│   └── suivi-j7-j30.md
└── annexes/
    ├── faq-depannage.md
    ├── securite-rgpd.md
    └── plan-b-retard.md
```

## Décisions qui restent à prendre (Clément)

- Prix de la prestation (journée, suivi J+7 / J+30, options serveur).
- Fournisseur de modèle proposé par défaut au client (Nous Portal, OpenRouter, Anthropic, OpenAI, Mistral, modèle local).
- Hébergeur pour l'option serveur (OVHcloud, Scaleway, Hetzner, autre) et qui paie l'abonnement.
- Qui détient le compte Jump Desktop (compte personnel de l'intervenant ou équipe Jump Desktop for Teams).
