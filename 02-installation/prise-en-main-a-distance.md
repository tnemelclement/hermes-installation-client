# Prise en main à distance avec Jump Desktop

Pour les journées en distanciel. Côté client : procédure dans `00-avant-la-journee/jump-desktop-procedure-client.md`. Sources : documentation Jump Desktop (« Install and uninstall Jump Desktop Connect », « Add a computer with a Connect Code », « Grant macOS permissions to Connect », « Ask to share a screen », « Remote support », « Set up unattended access »).

## Principe

- Le client installe Jump Desktop Connect et ajoute l'intervenant avec le Connect Code de l'intervenant (aucun mot de passe échangé).
- L'intervenant utilise l'application Jump Desktop (Mac, Windows, iPad) avec son compte.
- Pendant la journée, le client est devant son écran : on utilise « Ask to Share Screen » (accès avec accord du client), pas l'accès sans surveillance.
- Le dépannage d'une personne ne demande pas d'abonnement payant (doc Jump Desktop). Les fonctions équipe (journaux de connexion, groupes d'accès) demandent Jump Desktop for Teams.

## Avant la journée (J-7 et J-1)

1. Récupérer son Connect Code : tableau de bord Jump Desktop, Home, « Your Connect Codes » (ou « Create My Personal Connect Code »). Il s'affiche en 3 groupes de 3 chiffres.
2. L'envoyer au client avec la fiche procédure.
3. J-1 : test complet. Demande de partage, contrôle accepté, clic et saisie testés. Sur Mac, vérifier que l'écran n'est pas noir (sinon permission Enregistrement de l'écran manquante) et que les clics passent (sinon Accessibilité).

## Le jour J

1. Ouvrir la visio ou l'appel téléphonique en parallèle.
2. Dans Jump Desktop, clic droit sur l'ordinateur du client, « Ask to Share Screen ».
3. Le client voit « Screen Sharing Request » avec le nom et l'adresse mail de l'intervenant, et clique sur « Allow Control ». Sans réponse en 30 secondes, la demande expire.
4. Commencer en mode « Observe » (menu Remote, Observe) pendant que le client montre ses outils au cadrage : pas de clic accidentel.
5. Passer en contrôle pour l'installation.

## Limites à connaître

- En partage d'écran (« Ask to Share Screen »), pas de synchronisation du presse-papiers (doc Jump Desktop). On ne peut pas coller une commande depuis son ordinateur. Solutions : taper la commande, ou l'envoyer au client par mail pour qu'il la colle. Jamais de secret dans ce mail.
- Pas d'écran virtuel ni de redirection USB en partage d'écran.
- Les fenêtres d'élévation (UAC sur Windows) et certaines fenêtres système macOS peuvent ne pas être contrôlables à distance : le client clique lui-même (à vérifier selon la configuration).

## Bonnes pratiques

- Le client voit tout. On annonce chaque action à voix haute avant de la faire : « J'ouvre le Terminal », « Je lance l'installation ».
- Le client saisit lui-même tous les mots de passe, clés d'API, tokens et codes de validation. Au moment de la saisie : soit le client met le partage en pause depuis sa barre d'outils, soit l'intervenant annonce « je ne regarde pas » et retire les mains du clavier.
- Jamais de secret dans le chat de la visio, dans Telegram, par mail ou par SMS. Si le client en envoie un par erreur : le lui dire, lui faire supprimer le message et faire régénérer le secret (nouvelle clé d'API, `/revoke` du token Telegram).
- Ne pas ouvrir les mails, documents ou dossiers du client sans le lui demander. Fermer ce qui n'est pas utile.
- Ne rien télécharger sur l'ordinateur du client en dehors de ce qui est prévu (Hermes et ses dépendances).
- Pas d'enregistrement de la session sans accord écrit du client.
- En fin de journée : se déconnecter, proposer au client de retirer l'accès de l'intervenant dans Jump Desktop Connect ou de désinstaller Connect. Le noter dans le PV.

## Accès sans surveillance (après la journée)

Seulement si le client le demande pour le suivi. Il faut un compte utilisateur et son mot de passe sur l'ordinateur du client, que le client saisit lui-même à la connexion. Sur Mac (macOS 14 et plus récent), la permission Bureau à distance est nécessaire. Un ordinateur en veille ne peut pas accepter de connexion. À tracer dans le PV.

## Si ça coupe

1. Le client vérifie que Jump Desktop Connect est ouvert (icône dans la barre des menus ou la zone de notification).
2. Renvoyer une demande « Ask to Share Screen ».
3. Message « A user is currently not available » : le client n'a pas de session ouverte ou Connect est fermé.
4. Message « does not support screen sharing requests » : mettre à jour Jump Desktop Connect.
5. Si l'internet du client est coupé : continuer par téléphone sur le cadrage ou la formation théorique, et reprendre l'installation au retour. Voir `annexes/plan-b-retard.md`.
6. Une installation de Hermes lancée continue même si la connexion Jump Desktop tombe : à la reconnexion, relire la sortie du terminal ou `logs/install.log` dans le dossier de données Hermes.
