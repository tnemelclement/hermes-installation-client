# Fiche mémo Hermes

- Votre assistant : [nom du bot Telegram, par exemple @dupont_assistant_bot]
- Installé sur : [ordinateur fixe / portable / serveur] [Mac / Windows]
- Modèle : [fournisseur et modèle]
- Votre contact : [nom, téléphone, mail de l'intervenant]

## La règle

Hermes prépare, vous validez. Rien ne part sans votre accord.

## Exemples de demandes

- « Quels sont mes mails urgents ce matin ? »
- « Prépare les réponses aux demandes de devis d'hier. »
- « Quelles factures sont en retard de plus de 30 jours ? Prépare les relances. »
- « Fais un devis pour [client] : [prestations]. »
- « Résume ces notes de réunion et liste les actions. »
- « Rappelle-moi vendredi à 16 h de faire l'export des factures. »
- « Retiens que [information]. »
- « Liste mes tâches planifiées. »

## Sur Telegram

| Commande | Effet |
|---|---|
| `/new` | Nouvelle conversation (à faire chaque matin) |
| `/retry` | Relancer la dernière demande |
| `/help` | Aide |
| `/[skill]` | Lancer une de vos procédures : [liste des skills du client] |

Vous pouvez envoyer du texte, des vocaux, des photos et des fichiers.

## Sur l'ordinateur

| Commande (Terminal sur Mac, PowerShell sur Windows) | Effet |
|---|---|
| `hermes` | Ouvrir une conversation |
| `hermes gateway status` | Vérifier que Telegram est actif |
| `hermes gateway restart` | Redémarrer la liaison Telegram |
| `hermes cron list` | Voir les tâches planifiées |
| `hermes doctor` | Diagnostic |
| `hermes insights` | Consommation et coûts |
| `hermes update` | Mise à jour (installation en ligne de commande). Application : bouton de mise à jour |

## Si ça ne répond pas sur Telegram

1. L'ordinateur est-il allumé, sorti de veille, connecté à internet ? Portable : est-il ouvert ?
2. Sur Windows : votre session est-elle ouverte ?
3. Sur l'ordinateur, tapez `hermes gateway status`. Si elle est arrêtée : `hermes gateway start`.
4. Toujours rien : `hermes gateway restart`, attendez 1 minute, renvoyez un message.
5. Toujours rien : `hermes doctor`, faites une photo de l'écran et envoyez-la à votre contact. Ne jamais envoyer de mot de passe ou de clé.

Vos messages envoyés pendant une coupure sont gardés par Telegram jusqu'à 24 heures et traités au redémarrage.

## Si la réponse est fausse ou bizarre

- `/new` puis reformuler la demande.
- Dire précisément ce qui ne va pas : « Le montant est faux, la facture indique 1 250 euros. »
- Si le modèle refuse de répondre ou affiche une erreur de crédit : vérifier le compte chez le fournisseur du modèle.

## Ne jamais

- Envoyer un mot de passe, une clé ou un code dans Telegram ou par mail.
- Ajouter quelqu'un au bot sans en parler à votre contact.
- Valider un envoi sans avoir lu le brouillon.
