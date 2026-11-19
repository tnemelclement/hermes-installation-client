# Questionnaire du matin (9 h 15 - 10 h 30)

Durée : 75 minutes. L'intervenant pose les questions, le client répond. Noter les réponses sur une copie dans le dossier client, pas dans ce repo. Ne pas chercher à tout remplir : viser les sections A à F en entier, les autres selon le temps.

À chaque tâche citée, demander : « Combien de fois par semaine ? Combien de temps à chaque fois ? Montrez-moi un exemple. »

## A. Contexte de l'entreprise (10 min)

1. Que fait votre entreprise, en une phrase ?
2. Combien de personnes y travaillent ? Qui fait quoi ?
3. Qui sont vos clients (particuliers, entreprises, collectivités) ? Combien en avez-vous en moyenne par mois ?
4. Quelle est votre journée type ? Où passez-vous le plus de temps derrière l'ordinateur ?
5. Qu'est-ce qui vous a donné envie d'installer un assistant IA ? Qu'attendez-vous concrètement à la fin de la journée ?

## B. Le métier (10 min)

1. Quelles sont les étapes d'un dossier ou d'une commande type, du premier contact à l'encaissement ?
2. Y a-t-il des règles propres à votre métier (mentions obligatoires, délais légaux, normes, tarifs réglementés) ?
3. Quels documents produisez-vous souvent (devis, factures, comptes rendus, rapports, attestations, contrats) ?
4. Avez-vous des modèles (Word, Excel, PDF) que vous réutilisez ?
5. Quel ton employez-vous avec vos clients (vouvoiement, tutoiement, formel, chaleureux) ? Une signature type ?

## C. Tâches répétitives (15 min)

1. Citez les 5 tâches qui vous agacent le plus chaque semaine.
2. Pour chacune : fréquence, durée, outil utilisé, qui la fait.
3. Lesquelles suivent toujours les mêmes étapes ?
4. Lesquelles demandent votre jugement (et doivent donc rester validées par vous) ?
5. Qu'oubliez-vous parfois de faire (relances, rappels, renouvellements, déclarations) ?

## D. Outils actuels (15 min)

Pour chaque ligne : nom de l'outil, version (en ligne ou installée), qui y a accès, accès administrateur disponible oui ou non.

| Domaine | Outil utilisé | Accès admin | Remarques |
|---|---|---|---|
| Messagerie (Gmail, Outlook, Microsoft 365, OVH, autre) | | | |
| Agenda | | | |
| Facturation et devis | | | |
| Comptabilité (logiciel, expert-comptable) | | | |
| Banque (consultation en ligne) | | | |
| CRM ou fichier clients (Excel, logiciel métier) | | | |
| Documents (Drive, OneDrive, Dropbox, serveur, disque local) | | | |
| Téléphone et messagerie (SMS, WhatsApp, Telegram) | | | |
| Logiciel métier spécifique | | | |
| Site internet, prise de rendez-vous en ligne | | | |

Questions complémentaires :

1. L'outil de facturation ou de comptabilité propose-t-il une API ou un export (CSV, Excel) ? Si on ne sait pas, le noter « à vérifier ».
2. Vos mails sont-ils sur Google (Gmail, Google Workspace), sur Microsoft (Outlook, Microsoft 365) ou chez un autre hébergeur ?
3. Utilisez-vous un gestionnaire de mots de passe ?

## E. Données sensibles et RGPD (10 min)

1. Quelles données personnelles traitez-vous (clients, patients, salariés, adhérents) ?
2. Y a-t-il des données de santé, des données bancaires, des dossiers judiciaires, des données de mineurs ?
3. Êtes-vous soumis à un secret professionnel (médical, avocat, expert-comptable, notaire) ?
4. Avez-vous un registre des traitements ou un DPO ?
5. Avez-vous des contraintes contractuelles (clients qui interdisent l'envoi de leurs données à un service tiers) ?
6. Qu'est-ce que Hermes ne doit jamais toucher (dossiers, boîtes mail, comptes) ?

Expliquer à ce moment ce qui part chez le fournisseur du modèle (voir `annexes/securite-rgpd.md`). Si les réponses 2 ou 3 sont « oui », envisager un modèle local ou un fournisseur avec hébergement UE et engagement de non-réutilisation, et limiter le périmètre.

## F. Utilisateurs et usages (10 min)

1. Qui utilisera Hermes ? Une seule personne ou plusieurs ?
2. Si plusieurs : doivent-ils partager le même assistant (mêmes mails, même mémoire) ou avoir chacun le leur ? (Plusieurs assistants séparés : profils Hermes, un bot Telegram par profil.)
3. Sur quel ordinateur travaillez-vous le plus ? L'éteignez-vous le soir ? Le fermez-vous pour partir ?
4. Avez-vous un ordinateur portable en plus ? Où est-il la plupart du temps ?
5. Que voudriez-vous demander à Hermes depuis votre téléphone (en déplacement, sur un chantier, entre deux rendez-vous) ?
6. Envoyez-vous des messages vocaux ? (Hermes sait transcrire les vocaux Telegram, sous réserve qu'un service de transcription soit configuré : à vérifier le jour J.)
7. Voulez-vous recevoir des choses automatiquement le matin (résumé des mails, factures en retard, agenda du jour) ?

## G. Budget modèle (5 min)

1. Quel budget mensuel maximum acceptez-vous pour le modèle d'IA ?
2. Préférez-vous un abonnement fixe ou un paiement à l'usage ?
3. Acceptez-vous qu'un fournisseur hors UE traite les demandes ? (Voir `annexes/securite-rgpd.md`.)

Rappel à donner : Hermes est gratuit. Seul le modèle est payant. Les prix des fournisseurs changent souvent : les consulter le jour J sur leur site, ne pas citer de chiffre de mémoire. La commande `hermes insights` affiche ensuite la consommation de tokens et les coûts.

## H. Suite (si le temps le permet)

1. Que voudriez-vous ajouter dans un mois ?
2. Qui contacter en cas de problème chez vous (prestataire informatique, expert-comptable) ?
