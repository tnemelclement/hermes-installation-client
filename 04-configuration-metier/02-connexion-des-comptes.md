# 2. Connecter les comptes

Créneau : 13 h 55 - 14 h 30. Le client se connecte lui-même. L'intervenant guide et ne voit pas les secrets.

Règle : connecter seulement ce qui sert aux cas d'usage du cahier des charges. Chaque compte connecté élargit ce que Hermes peut lire et faire.

## Messagerie

| Messagerie du client | Méthode | Durée indicative | Source |
|---|---|---|---|
| Gmail, mail seulement | Skill `himalaya` avec un mot de passe d'application Gmail (validation en deux étapes requise) | 10 min | Doc « Google Workspace » (encadré « Email-only users ») |
| Gmail ou Google Workspace, avec agenda et Drive | Skill `google-workspace` : projet Google Cloud, API activées, identifiants OAuth « Desktop app », autorisation dans le navigateur. Hermes guide la procédure | 30 à 45 min (à vérifier) | Doc « Google Workspace » |
| OVH, Ionos, Gandi, autre hébergeur IMAP | Skill `himalaya` (IMAP/SMTP), mot de passe de la boîte saisi par le client | 10 min | Skill `himalaya` |
| Outlook, Microsoft 365 | IMAP via `himalaya` si l'organisation l'autorise. Microsoft désactive souvent l'authentification simple : à vérifier avant la journée. Pas de skill Outlook fournie trouvée dans la doc | à vérifier | |

Pour démarrer, demander simplement à Hermes : « Configure l'accès à ma boîte mail avec la skill himalaya » (ou « google-workspace »). Hermes suit la skill et demande les informations. Le client tape le mot de passe quand on le lui demande, en local (jamais sur Telegram : la doc précise que les surfaces de messagerie ne demandent jamais de secret dans le chat).

Test : « Liste mes 5 derniers mails reçus, sans les ouvrir ni les modifier ».

Envoi : à ce stade, ne rien envoyer. Le premier envoi réel se fait pendant les tests, validé par le client, vers une adresse du client lui-même.

## Agenda

- Google Agenda : skill `google-workspace` (même connexion que Gmail).
- Outlook / Microsoft 365, iCloud, CalDAV : à vérifier. Si rien n'est disponible le jour J, reporter au suivi.

Test : « Quels sont mes rendez-vous de demain ? ».

## Documents

| Stockage | Méthode |
|---|---|
| Dossier local, serveur de fichiers monté | Hermes lit les fichiers directement. Indiquer les dossiers autorisés dans la mémoire et dans les skills |
| Google Drive | Skill `google-workspace`, ou application Google Drive pour ordinateur qui synchronise un dossier local |
| OneDrive, Dropbox, iCloud Drive | Le plus simple : le dossier synchronisé sur l'ordinateur, lu comme un dossier local. Accès direct par API : à vérifier |

Sur un serveur, pas d'accès aux dossiers de l'ordinateur du client : utiliser Google Drive ou un autre stockage en ligne connecté.

Test : « Liste les fichiers PDF du dossier Factures 2026 » puis « Lis la facture la plus récente et donne-moi le montant TTC ».

## Logiciel de facturation ou de comptabilité

Pas de connecteur officiel Hermes pour les logiciels de compta français trouvé dans la doc. Trois options, par ordre de préférence le jour J :

1. Export : le client exporte ses factures en CSV ou Excel dans un dossier dédié. Hermes lit l'export. Fiable, à refaire régulièrement (le client, ou une tâche planifiée qui lui rappelle de le faire).
2. Serveur MCP fourni par l'éditeur du logiciel, s'il existe : `hermes mcp add NOM --url URL --auth oauth` (ou `hermes mcp` pour le catalogue). Existence d'un MCP pour Pennylane, Abby, Tiime, Indy, Sellsy, Axonaut, Quickbooks, etc. : à vérifier logiciel par logiciel avant la journée.
3. API de l'éditeur avec une clé : demande d'écrire ou d'adapter une skill. Hors journée sauf préparation en amont. La clé va dans le `.env`, saisie par le client.

Dans tous les cas : lecture seule le premier jour. Aucune écriture dans la comptabilité.

## Où sont stockés les accès

- Mots de passe et clés : `.env` des données Hermes (droits restreints).
- Jetons OAuth : `auth.json` ou dossiers propres aux skills (à vérifier selon la skill).
- Jamais dans `config.yaml`, jamais dans une skill, jamais dans la mémoire.

Vérifier en fin de créneau : « Quels comptes es-tu capable d'utiliser ? » et comparer à la liste du cahier des charges.
