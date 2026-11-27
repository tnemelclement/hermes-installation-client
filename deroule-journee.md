# Déroulé minuté de la journée

Horaires type 9 h 00 - 17 h 30. Chaque créneau donne l'objectif, ce que fait l'intervenant, ce que fait le client, le livrable et le temps tampon prévu. Les variantes distanciel et présentiel sont en fin de document.

Principe : on vise 2 à 4 cas d'usage qui marchent vraiment, pas 10 à moitié. Si on prend du retard, appliquer `annexes/plan-b-retard.md`.

## 9 h 00 - 9 h 15 : accueil et cadre

- Objectif : poser le cadre et la règle de validation.
- Intervenant : présente le déroulé, explique ce qu'est Hermes (un assistant qui agit sur l'ordinateur, avec mémoire et tâches planifiées), rappelle les règles : le client saisit lui-même ses mots de passe, aucun envoi sortant sans sa validation, aucune donnée sensible hors de ce qui est décidé ensemble.
- Client : confirme qu'il a ses accès (checklist J-1), son téléphone avec Telegram, sa clé ou son abonnement modèle.
- Livrable : checklist J-1 cochée.
- Tampon : 0 min. Si un prérequis manque, le noter et continuer le cadrage. On le règle pendant la pause de 10 h 45.

## 9 h 15 - 10 h 30 : cadrage

- Objectif : comprendre le métier et repérer les tâches à automatiser.
- Intervenant : déroule `01-cadrage-questions/questionnaire-matin.md`. Note les réponses. Ouvre `cas-usage-par-metier.md` pour proposer des idées concrètes.
- Client : répond, montre ses outils réels (boîte mail, logiciel de facturation, dossiers), donne 2 ou 3 exemples récents de tâches pénibles (un mail type, une facture, un devis).
- Livrable : questionnaire rempli, liste brute de 5 à 10 cas d'usage.
- Tampon : 10 min inclus dans le créneau.

## 10 h 30 - 10 h 45 : priorisation et cahier des charges

- Objectif : choisir ce qu'on met en place aujourd'hui.
- Intervenant : remplit `grille-priorisation.md` avec le client, puis `cahier-des-charges-journee.md`.
- Client : arbitre, valide, signe le cahier des charges.
- Livrable : cahier des charges signé, avec OS, disposition, fournisseur de modèle, 2 à 4 cas d'usage retenus, comptes à connecter.
- Tampon : 0 min.

## 10 h 45 - 11 h 00 : pause et tampon

- Régler les prérequis manquants (création du compte fournisseur, abonnement, téléchargement de Telegram sur le téléphone).

## 11 h 00 - 12 h 30 : prise en main et installation

- Objectif : Hermes installé, modèle configuré, Telegram relié.
- Intervenant : en distanciel, se connecte avec Jump Desktop (`02-installation/prise-en-main-a-distance.md`). Récupère le repo sur la machine du client et lance l'assistant : `./setup.sh` sur Mac, `.\setup.ps1` sur Windows (`02-installation/assistant-terminal.md`). Le matin : étapes 1 à 6 (vérifications, disposition, installation, modèle, Telegram, démarrage automatique), puis passer les étapes 7 et 8 (touche p) et faire l'étape 9 (vérification). Les étapes 7 et 8 (mémoire, skills) se font à 13 h 45. En cas de doute, les fiches font foi : `arbre-decision.md`, `mac.md` ou `windows.md`, `dispositions.md`, `telegram.md`, `verification.md`.
- Client : reste devant l'écran, saisit lui-même les mots de passe, la clé d'API et le token Telegram quand on lui demande. Crée le bot Telegram sur son téléphone avec l'intervenant.
- Livrable : `verification.md` entièrement coché (Hermes répond sur l'ordinateur et sur Telegram, la passerelle redémarre seule). Le rapport `rapport-installation-<date>.md` produit par l'assistant est joint au PV.
- Tampon : 15 min inclus. Si l'installation dépasse 12 h 30, raccourcir la pause de l'intervenant, pas celle du client.

## 12 h 30 - 13 h 45 : déjeuner et préparation des skills

- Objectif : transformer le cahier des charges en skills prêtes à installer.
- Intervenant : suit `03-preparation-skills/methode-pause.md`. Part des exemples de `skills-exemples/`. Adapte vocabulaire, ton, règles métier du client. Garde 15 minutes pour manger.
- Client : déjeune. Si possible, rassemble des exemples réels pour les tests de l'après-midi (3 mails, 1 facture impayée, 1 demande de devis, des notes de réunion).
- Livrable : 2 à 4 dossiers de skills prêts, relus.
- Tampon : 15 min.

## 13 h 45 - 15 h 20 : configuration métier

- Objectif : Hermes fait les tâches du client sur ses vraies données, avec les garde-fous.
- Intervenant : relance l'assistant à l'étape 7 (`./setup.sh --etape 7`, Windows `.\setup.ps1 -Etape 7`) pour la mémoire, les garde-fous et les skills préparées dans `clients/<nom>/skills/`. Suit `04-configuration-metier/` dans l'ordre : installer les skills, connecter les comptes, renseigner la mémoire et le profil, créer 1 ou 2 tâches planifiées, régler les garde-fous, tester sur des cas réels.
- Client : se connecte lui-même à ses comptes (OAuth, mots de passe d'application), valide le ton des brouillons, corrige les règles métier.
- Livrable : chaque cas d'usage retenu testé au moins une fois sur une donnée réelle, résultat validé par le client.
- Tampon : 15 min inclus.

## 15 h 20 - 15 h 35 : tampon

- Finir un test, corriger une skill, ou faire une pause.

## 15 h 35 - 15 h 50 : restitution

- Objectif : le client sait exactement ce qui tourne et ce qui ne tourne pas.
- Intervenant : suit `05-restitution-formation/deroule-restitution.md`.
- Client : pose ses questions, note ce qu'il veut pour la suite.
- Livrable : liste « en place / pas en place / à faire au suivi ».

## 15 h 50 - 17 h 20 : formation (1 h 30)

- Objectif : le client est autonome sur les usages de base.
- Intervenant : suit `05-restitution-formation/plan-formation.md`.
- Client : fait les exercices lui-même, sur l'ordinateur puis sur Telegram.
- Livrable : exercices réalisés, fiche mémo remise.
- Tampon : 10 min inclus.

## 17 h 20 - 17 h 30 : clôture

- Intervenant : fait signer `proces-verbal-fin-intervention.md`, fixe la date du suivi J+7. En distanciel, rappelle au client qu'il peut désinstaller Jump Desktop Connect ou retirer l'accès de l'intervenant.
- Client : signe, garde la fiche mémo.
- Livrable : PV signé, rendez-vous J+7 posé.

## Variante présentiel

- L'intervenant travaille sur l'ordinateur du client, le client à côté. Pas de Jump Desktop.
- Pour la saisie des secrets, l'intervenant se lève ou tourne l'écran. Le client tape.
- Si la disposition est « fixe + portable », on configure les deux machines sur place. Prévoir 20 minutes de plus sur l'installation.
- Le test Telegram se fait sur le téléphone du client, devant l'intervenant.
- Le déjeuner peut se prendre ensemble. Dans ce cas, l'intervenant prépare les skills avant le repas (12 h 30 - 13 h 15) et mange ensuite.

## Variante distanciel

- Connexion Jump Desktop testée la veille (J-1). Le jour J, se connecter à 8 h 50.
- Visio ou téléphone ouvert en parallèle pour la voix (Jump Desktop sert à l'écran, pas à l'appel). Outil de visio à choisir.
- En mode « demande de partage d'écran », le copier-coller entre les deux ordinateurs ne fonctionne pas (limite indiquée par Jump Desktop). Envoyer les commandes longues au client par mail ou les taper à la main. Jamais de secret dans ces messages.
- Faire une coupure de 5 minutes toutes les heures : la journée à distance fatigue plus.
- Pour Telegram, l'intervenant ne voit pas le téléphone du client. Le client lit la réponse à voix haute ou utilise Telegram Desktop sur l'ordinateur partagé pour la démonstration.
- Pendant le déjeuner, l'intervenant se déconnecte. Le client peut arrêter le partage.
- Si la connexion tombe, voir `02-installation/prise-en-main-a-distance.md`, section « Si ça coupe ».
