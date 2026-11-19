# Suivi J+7 et J+30

## J+7 (30 minutes, visio ou Jump Desktop)

But : corriger ce qui gêne, avant que le client abandonne.

Questions au client :

1. Combien de fois avez-vous utilisé Hermes cette semaine ? Pour quoi ?
2. Qu'est-ce qui a marché ? Qu'est-ce qui vous a agacé ?
3. Une réponse fausse ou un brouillon raté ? Lequel ?
4. Telegram a-t-il toujours répondu ? Sinon, quand ?
5. Les tâches planifiées sont-elles arrivées à l'heure ?

Contrôles techniques (avec l'accord du client, en partage d'écran) :

- [ ] `hermes gateway status` : passerelle en marche.
- [ ] `hermes cron list` et `hermes cron runs` : exécutions réussies, pas de tâche bloquée.
- [ ] `hermes insights --days 7` : consommation et coût cohérents avec le budget.
- [ ] `hermes doctor` : pas d'alerte.
- [ ] Mémoire : contenu de `USER.md` et `MEMORY.md` toujours juste.
- [ ] Mise à jour disponible ? Si oui, `hermes update` (ou bouton de l'application), puis `hermes gateway status`.

Actions possibles :

- Corriger une skill (règle, ton, dossier).
- Ajouter une tâche planifiée.
- Ajouter un cas d'usage reporté, s'il est prêt.
- Montrer `/learn` au client pour qu'il crée ses propres skills.

Livrable : compte rendu de 5 lignes envoyé au client (texte, sans identifiant ni secret).

## J+30 (45 minutes)

But : mesurer le gain et décider de la suite.

1. Temps gagné estimé par cas d'usage (comparer au questionnaire du matin).
2. Coût réel du modèle sur le mois (`hermes insights --days 30` et facture du fournisseur).
3. Les limites de la disposition actuelle gênent-elles ? (Portable souvent fermé : proposer le serveur.)
4. Nouveaux cas d'usage à mettre en place.
5. Sauvegarde à jour : `hermes backup`, rangée chez le client.
6. Accès à distance du prestataire : à retirer s'il n'est plus utile.

Livrable : proposition écrite pour la suite (nouvelles skills, serveur, contrat de maintenance), prix à définir.
