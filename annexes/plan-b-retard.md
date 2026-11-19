# Plan B : si on prend du retard

Principe : finir la journée avec moins de choses, mais qui marchent. On coupe dans cet ordre, du premier sacrifié au dernier.

## Ordre de coupe

1. Deuxième tâche planifiée. On en garde une, ou zéro.
2. Cas d'usage numéro 4, puis numéro 3 du cahier des charges. Ils passent au suivi J+7.
3. Personnalité (`SOUL.md`). La mémoire suffit le premier jour.
4. Accès depuis le portable dans la disposition fixe + portable (garder Telegram sur le portable, reporter Hermes Desktop distant).
5. Connexion de l'agenda et du Drive. Garder la messagerie.
6. Module 4 de la formation (tâches planifiées), réduit à 2 minutes d'explication.
7. Vocal et photo sur Telegram en formation.

## Ce qu'on ne coupe jamais

- La vérification de fin d'installation (`02-installation/verification.md`).
- Telegram fonctionnel et limité aux utilisateurs autorisés.
- Au moins un cas d'usage testé sur une vraie donnée et validé par le client.
- Les garde-fous (validation avant envoi, mode d'approbation).
- La fiche mémo et le module « que faire si ça ne répond pas ».
- Le PV signé et la date du suivi J+7.

## Points de contrôle

| Heure | Si on n'a pas... | Alors |
|---|---|---|
| 10 h 45 | le cahier des charges signé | Le finir pendant la pause, garder 2 cas d'usage maximum |
| 12 h 30 | Hermes qui répond sur Telegram | Continuer l'installation jusqu'à 13 h 00. Préparer 1 seule skill pendant la pause restante. Couper les points 1 à 3 |
| 13 h 45 | les skills prêtes | Installer celles qui sont prêtes. Utiliser une skill fournie (`email-inbox-triage`, `meeting-action-items`) à la place des autres |
| 15 h 20 | un cas d'usage testé | Arrêter toute configuration nouvelle, tester le cas le plus avancé jusqu'au bout |
| 15 h 50 | la restitution faite | Restitution en 5 minutes, formation réduite à 1 h 10 (modules 1, 2, 3 et 5) |

## Incidents fréquents et parade

| Incident | Parade |
|---|---|
| Moyen de paiement du fournisseur refusé, pas de clé | Nous Portal ou autre fournisseur si le client a une autre carte. Sinon : installer, configurer Telegram et les skills, faire le test modèle au suivi (à éviter, d'où la checklist J-1) |
| Pas de droits administrateur | Mac : la personne qui a les droits doit venir. Windows : l'installation en ligne de commande ne demande pas de droits administrateur, avancer jusqu'à `hermes gateway install` (validation UAC nécessaire) |
| Mac Intel découvert le jour J | Option serveur si le client accepte (VPS commandé dans la journée, installation à distance), sinon reporter |
| Windows 10 et le client voulait l'application | Ligne de commande + Telegram. Application au suivi si migration Windows 11 |
| Microsoft 365 bloque l'IMAP | Travailler sur les autres cas d'usage. Étudier la connexion Microsoft au suivi |
| Coupure internet | Partage 4G. En distanciel : continuer par téléphone sur le cadrage ou la formation théorique |
| Le client doit partir plus tôt | Garder installation + Telegram + 1 cas d'usage + module 5 de la formation. Proposer une session de 1 heure pour la formation complète |
