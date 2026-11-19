# Plan de formation (1 h 30, 15 h 50 - 17 h 20)

Le client fait les exercices lui-même. L'intervenant explique, montre une fois, puis laisse faire. En distanciel, le client a son téléphone en main et décrit ce qu'il voit, ou utilise Telegram Desktop sur l'ordinateur partagé.

## Plan

| Durée | Module | Support |
|---|---|---|
| 10 min | 1. Comment parler à Hermes | Démonstration |
| 25 min | 2. Exercices sur l'ordinateur | Hermes Desktop ou terminal |
| 25 min | 3. Exercices sur Telegram | Téléphone du client |
| 10 min | 4. Les tâches planifiées | Terminal ou Telegram |
| 10 min | 5. Que faire si ça ne répond pas | Fiche mémo |
| 10 min | 6. Questions, tampon | |

## Module 1 : comment parler à Hermes (10 min)

- Hermes comprend le langage courant. Une demande claire = une tâche, un résultat attendu, une contrainte. Exemple : « Lis la facture la plus récente du dossier Factures, donne-moi le montant TTC et la date d'échéance. »
- Il agit sur l'ordinateur : il lit des fichiers, cherche sur le web, prépare des documents. Il peut se tromper : relire.
- Les skills sont des procédures prêtes à l'emploi. On les lance avec `/nom` ou en le demandant simplement.
- La mémoire : « retiens que... », « oublie que... ».
- `/new` pour repartir de zéro au début d'un nouveau sujet.
- Règle d'or : il prépare, vous validez.

## Module 2 : exercices sur l'ordinateur (25 min)

1. Ouvrir Hermes (application ou terminal `hermes`). Demander : « Bonjour, rappelle-moi ce que tu sais de mon entreprise. »
2. Lire un document : « Résume le PDF [nom] en 5 lignes. »
3. Lancer une skill : `/tri-mails-brouillons` (ou la skill principale du client). Relire les brouillons. Demander une correction : « Le deuxième brouillon est trop long, raccourcis-le. »
4. Valider un envoi vers sa propre adresse : « Envoie le brouillon numéro 1 à mon adresse [adresse], je valide. » Vérifier la réception.
5. Faire retenir une préférence : « Retiens que je signe mes mails avec mon prénom seulement. » Puis `/new` et vérifier : « Comment je signe mes mails ? »
6. Créer un document : « Prépare un tableau Excel des factures impayées dans le dossier [dossier]. »

Critère de réussite : le client a fait les 6 exercices sans que l'intervenant touche le clavier.

## Module 3 : exercices sur Telegram (25 min)

1. Ouvrir la conversation avec le bot. Envoyer `/new`.
2. Question simple : « Quels sont mes mails urgents depuis ce matin ? »
3. Vocal : dicter une demande de devis ou une note de réunion. Vérifier la transcription.
4. Photo : photographier un document (bon de livraison, carte de visite) et demander « Extrais les informations et range-les dans [dossier] ».
5. Recevoir un fichier : « Envoie-moi le dernier devis brouillon. »
6. Lancer une skill depuis le menu `/` du bot.
7. Valider une action quand Hermes demande une confirmation. Refuser une fois pour voir ce qui se passe.

Critère de réussite : le client a obtenu une réponse utile depuis son téléphone sans aide.

## Module 4 : tâches planifiées (10 min)

1. « Liste mes tâches planifiées. »
2. « Mets en pause le tri du matin », puis « Reprends le tri du matin ».
3. Créer une tâche simple : « Rappelle-moi vendredi à 16 h de faire l'export des factures. »
4. Rappel : machine éteinte ou fermée, pas de tâche.

## Module 5 : que faire si ça ne répond pas (10 min)

Parcourir la section « Si ça ne répond pas » de la fiche mémo. Faire l'exercice réel : arrêter la passerelle (`hermes gateway stop`), constater que Telegram ne répond plus, la redémarrer (`hermes gateway start`), constater que les messages en attente reçoivent une réponse.

## Module 6 : questions et tampon (10 min)

Noter les questions sans réponse pour le suivi J+7.

## Si plusieurs utilisateurs

Faire les modules 2 et 3 avec chaque utilisateur, au moins les exercices 1 à 3. Si le temps manque, garder Telegram pour tous et l'ordinateur pour l'utilisateur principal.
