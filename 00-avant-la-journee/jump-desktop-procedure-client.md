# Jump Desktop : procédure pour le client

Fiche à envoyer au client si la journée a lieu à distance. Elle permet à l'intervenant de voir et de prendre la main sur votre ordinateur, uniquement quand vous l'acceptez.

Sources : documentation officielle Jump Desktop (voir `SOURCES.md`). Les libellés des boutons peuvent changer selon la version : en cas de doute, suivez l'écran et appelez-nous.

## Ce qu'il faut savoir avant

- Jump Desktop Connect est le petit logiciel à installer sur votre ordinateur. L'intervenant utilise de son côté l'application Jump Desktop.
- Configuration requise : Windows 10 ou plus récent (64 bits), ou macOS 10.15 ou plus récent.
- Il faut un compte administrateur sur l'ordinateur pour l'installer.
- Vous gardez le contrôle : à chaque connexion, une demande apparaît sur votre écran. Vous choisissez « Allow Control » (l'intervenant peut utiliser la souris et le clavier), « View Only » (il voit seulement) ou « Ignore » (refuser). Une barre reste affichée en haut de l'écran : vous pouvez mettre en pause ou arrêter le partage à tout moment.
- Le dépannage d'une personne ne demande pas d'abonnement Jump Desktop de votre côté. Si le site vous demande de vous connecter à un compte Jump Desktop pour valider le code, créez un compte gratuit (à vérifier au moment du test J-1).

## Sur Windows

1. Allez sur https://jumpdesktop.com/connect/ et téléchargez l'installateur Windows.
2. Lancez le fichier téléchargé. Acceptez la demande d'autorisation administrateur. Jump Desktop Connect s'ouvre à la fin de l'installation.
3. Si la fenêtre n'apparaît pas : cliquez sur l'icône Jump Desktop Connect dans la zone de notification (en bas à droite, près de l'horloge), puis « Show Jump Desktop Connect ».
4. Cliquez sur « Add a remote access user ».
5. Cliquez sur « Click here to sign in via your web browser... ». Une page s'ouvre dans votre navigateur.
6. Cliquez sur « Give remote access to someone else ».
7. Saisissez le code que nous vous avons envoyé (Connect Code, 9 chiffres), puis « Next ».
8. Vérifiez que le nom affiché est bien celui de l'intervenant, puis cliquez sur « Allow ».
9. C'est fini. Laissez Jump Desktop Connect ouvert.

## Sur Mac

1. Allez sur https://jumpdesktop.com/connect/ et téléchargez l'installateur macOS.
2. Ouvrez le fichier téléchargé (image disque), puis « Install Jump Desktop Connect ». Suivez l'installateur. Jump Desktop Connect s'ouvre à la fin.
3. Un assistant « Jump Desktop Connect Permissions » s'ouvre. Cliquez sur « Continue » et suivez chaque étape. Il faut activer Jump Desktop Connect dans Réglages Système, Confidentialité et sécurité, pour :
   - Enregistrement de l'écran (obligatoire, sinon l'intervenant voit un écran noir) ;
   - Accessibilité (obligatoire, sinon l'intervenant ne peut pas cliquer) ;
   - Bureau à distance (macOS 14 et plus récent) ;
   - Micro (facultatif, vous pouvez cliquer sur « Skip »).
4. Sur la page « All Done! », cliquez sur « Close ».
5. Si l'assistant ne s'ouvre pas : dans Jump Desktop Connect, icône réglages, « Diagnostics », puis « Check macOS Permissions... ».
6. Dans la barre des menus (en haut à droite), cliquez sur l'icône Jump Desktop Connect, puis « Show Jump Desktop Connect ».
7. Cliquez sur « Add a remote access user », puis « Click here to sign in via your web browser... ».
8. Dans le navigateur, cliquez sur « Give remote access to someone else », saisissez le code reçu, « Next », vérifiez le nom, puis « Allow ».

## Le jour J

1. Restez devant votre ordinateur, Jump Desktop Connect ouvert.
2. Une fenêtre « Screen Sharing Request » s'affiche avec le nom et l'adresse mail de l'intervenant. Cliquez sur « Allow Control ».
3. Si vous ne répondez pas dans les 30 secondes, la demande expire. L'intervenant en renvoie une.
4. Pour saisir un mot de passe, vous pouvez mettre le partage en pause avec la barre en haut de l'écran, taper, puis reprendre.

## Après la journée

Vous pouvez retirer l'accès de l'intervenant ou désinstaller Jump Desktop Connect. Désinstaller Jump Desktop Connect n'a aucun effet sur Hermes.
