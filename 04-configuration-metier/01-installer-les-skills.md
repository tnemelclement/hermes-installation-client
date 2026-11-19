# 1. Installer les skills

Début de l'après-midi (13 h 45, 15 minutes). Source : doc « Skills System », aide `hermes skills` (version locale 0.22.7).

## Où vont les skills

Toutes les skills d'un profil vivent dans le dossier `skills/` des données Hermes :

- Mac, Linux, serveur : `~/.hermes/skills/`
- Windows : `%LOCALAPPDATA%\hermes\skills\`

On range les skills du client dans une catégorie dédiée, par exemple `client` :

```
~/.hermes/skills/client/tri-mails-brouillons/SKILL.md
~/.hermes/skills/client/relances-factures-impayees/SKILL.md
```

## Faire arriver les fichiers sur la machine du client

| Situation | Méthode |
|---|---|
| Présentiel | Clé USB, ou copier depuis l'ordinateur de l'intervenant sur le réseau local |
| Distanciel | Envoyer une archive zip par mail ou par un lien de partage de fichiers au client, qui l'enregistre. (Le presse-papiers ne passe pas en partage d'écran Jump Desktop) |
| Toutes | Installation depuis une URL : `hermes skills install https://.../SKILL.md` installe le fichier et ses annexes référencées. Si on utilise un lien privé (gist secret), le supprimer après : toute personne ayant le lien peut lire la skill |
| Serveur | `scp` du dossier vers `~/.hermes/skills/client/` |

Une skill contient les règles métier et parfois des tarifs du client : ne pas la publier, ne pas la laisser sur un lien public.

## Installer

1. Créer le dossier de catégorie si besoin, puis copier chaque dossier de skill dedans (Finder, Explorateur Windows, ou terminal).
2. Vérifier :

```bash
hermes skills list
```

3. Dans une conversation déjà ouverte, Hermes est informé des nouvelles skills au message suivant. `/reload-skills` met à jour les commandes `/nom-de-la-skill`.
4. Pour Telegram, redémarrer la passerelle pour que le menu de commandes inclue les nouvelles skills :

```bash
hermes gateway restart
```

## Tester chaque skill

Dans le terminal ou sur Telegram :

```
/tri-mails-brouillons traite les mails non lus d'hier
```

Terminé quand chaque skill a été lancée une fois et a suivi sa procédure (le client confirme). Les tests sur données réelles complètes sont dans `06-tests-cas-reels.md`.

## Skills fournies avec Hermes utiles aux clients

Elles sont déjà installées par défaut (catalogue « Bundled Skills ») :

| Skill | Usage |
|---|---|
| `himalaya` | Mails par IMAP/SMTP |
| `google-workspace` | Gmail, Agenda, Drive, Docs, Sheets |
| `email-inbox-triage` | Tri de boîte mail, brouillons prudents |
| `microsoft-office` | Créer et modifier Word, PowerPoint, Excel |
| `pdf` | Lire, créer, fusionner, remplir des PDF |
| `meeting-action-items` | Décisions et actions à partir de notes |
| `document-to-action-items` | Obligations et échéances d'un document |
| `weekly-review-planning` | Revue de la semaine |
| `competitor-news-monitor` | Veille sur des entreprises nommées |
| `product-price-monitor` | Surveillance de prix |

## Empêcher Hermes de modifier les skills sans accord (facultatif)

Hermes peut créer et améliorer ses skills tout seul. Pour que chaque modification passe par une validation :

```bash
hermes config set skills.write_approval true
```

Les modifications sont alors mises en attente et se valident avec `/skills pending`, `/skills approve ID`, `/skills reject ID`. À proposer à un client qui veut garder la main. Par défaut, laisser désactivé : l'auto-amélioration est un des intérêts de Hermes.
