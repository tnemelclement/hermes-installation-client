# Grille de priorisation (10 h 30)

But : choisir 2 à 4 cas d'usage à mettre en place aujourd'hui, parmi la liste brute issue du questionnaire.

## Notation

Pour chaque cas d'usage, noter de 1 à 3 :

- Gain : 1 = moins d'une heure par mois, 2 = 1 à 4 heures par mois, 3 = plus de 4 heures par mois, ou un risque évité (oubli de relance, retard de paiement).
- Faisabilité dans la journée : 1 = demande un accès ou une API qu'on n'a pas, ou un connecteur non vérifié ; 2 = faisable avec un compte à connecter (mail, agenda, Drive) ; 3 = faisable avec ce qui est déjà là (fichiers locaux, recherche web, rédaction).
- Risque : 1 = touche des données sensibles ou envoie des choses à l'extérieur ; 2 = lit des données personnelles mais ne fait que préparer ; 3 = aucune donnée sensible.

Score = Gain x Faisabilité x Risque. On garde les plus hauts scores, avec au moins un cas utilisable depuis Telegram.

## Grille

| # | Cas d'usage | Gain (1-3) | Faisabilité (1-3) | Risque (1-3) | Score | Retenu aujourd'hui | Reporté au suivi |
|---|---|---|---|---|---|---|---|
| 1 | | | | | | | |
| 2 | | | | | | | |
| 3 | | | | | | | |
| 4 | | | | | | | |
| 5 | | | | | | | |
| 6 | | | | | | | |
| 7 | | | | | | | |
| 8 | | | | | | | |

## Règles de choix

- Au moins un cas qui donne un résultat visible avant 15 h 20 (ex. tri des mails avec brouillons).
- Au moins un cas utilisable depuis le téléphone via Telegram.
- Au plus une tâche planifiée (cron) le premier jour. On en ajoute au suivi J+7.
- Un cas qui dépend d'une API de logiciel de compta non vérifiée passe en « reporté au suivi », sauf si on peut le faire à partir d'un export (CSV, Excel, PDF).
- Tout cas qui envoie quelque chose à l'extérieur se fait en mode brouillon : Hermes prépare, le client valide.

## Exemple rempli (artisan plombier)

| # | Cas d'usage | Gain | Faisabilité | Risque | Score | Retenu |
|---|---|---|---|---|---|---|
| 1 | Brouillons de réponse aux demandes de devis reçues par mail | 3 | 2 | 2 | 12 | Oui |
| 2 | Liste des factures impayées à plus de 30 jours, brouillons de relance | 3 | 2 | 2 | 12 | Oui |
| 3 | Préparation d'un devis à partir d'une note vocale Telegram | 3 | 3 | 3 | 27 | Oui |
| 4 | Synchronisation automatique avec le logiciel de compta | 2 | 1 | 2 | 4 | Reporté |
| 5 | Résumé des mails chaque matin à 8 h sur Telegram | 2 | 2 | 2 | 8 | Oui (cron) |
