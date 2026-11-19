# 3. Mémoire et profil utilisateur

Créneau : 14 h 30 - 14 h 45. Source : doc « Persistent Memory », « Personality & SOUL.md », « Profiles », « Which File Does What? ».

## Ce que Hermes retient

| Fichier | Contenu | Limite |
|---|---|---|
| `memories/USER.md` | Profil de l'utilisateur : préférences, façon de communiquer | 1 375 caractères |
| `memories/MEMORY.md` | Notes de l'agent : environnement, conventions, choses apprises | 2 200 caractères |
| `SOUL.md` | Identité et ton de l'assistant | |

Les deux fichiers de mémoire sont chargés au début de chaque session. Ce qui est enregistré pendant une session sert à la session suivante. Hermes les gère lui-même avec son outil `memory`.

Les limites sont courtes : y mettre l'essentiel. Les procédures vont dans les skills, les gros documents restent dans les dossiers du client.

## Remplir la mémoire avec le client

Demander à Hermes, en une fois, en adaptant :

```
Utilise ton outil memory pour enregistrer ces informations :
- Je suis [Prénom Nom], [métier] à [ville], entreprise [nom], [n] salariés.
- Je vouvoie mes clients. Ton [courtois et direct]. Signature : [signature].
- Mes factures sont dans [dossier], mes devis dans [dossier].
- Mon logiciel de facturation est [nom]. Les exports sont dans [dossier].
- Ne jamais toucher à [dossier ou compte].
- Aucun mail ni message ne part sans ma validation explicite.
```

Puis vérifier que l'écriture a bien eu lieu (la doc signale que certains modèles disent « c'est noté » sans enregistrer) :

- Mac / Linux : ouvrir `~/.hermes/memories/USER.md` et `MEMORY.md`.
- Windows : `%LOCALAPPDATA%\hermes\memories\`.

Ensuite `/new` (nouvelle session) et demander « Que sais-tu de moi ? » : la réponse doit reprendre ces éléments.

## Personnalité (facultatif)

`SOUL.md` dans le dossier de données Hermes définit l'identité de l'assistant. Exemple court à adapter avec le client :

```
Tu es l'assistant de [entreprise]. Tu réponds en français, de façon brève et concrète.
Tu vouvoies les clients de l'entreprise. Tu ne promets jamais un prix, un délai ou une date sans validation.
Tu prépares, l'utilisateur valide : aucun envoi sortant sans son accord explicite.
```

## Bonnes pratiques à transmettre au client

- Faire `/new` au début de chaque journée ou de chaque nouveau sujet. Sur Telegram, la conversation est une session continue : sans `/new`, elle s'allonge et coûte plus cher.
- Pour faire retenir quelque chose : le demander explicitement (« retiens que... »).
- Pour corriger : « oublie que... » ou « corrige dans ta mémoire : ... ».

## Contrôle des écritures en mémoire (facultatif)

Pour un client prudent :

```bash
hermes config set memory.write_approval true
```

Les écritures faites depuis Telegram ou en arrière-plan sont mises en attente : `/memory pending`, `/memory approve all`.

## Plusieurs utilisateurs

- Même assistant partagé (même mémoire, mêmes comptes) : ajouter les identifiants Telegram dans `TELEGRAM_ALLOWED_USERS`. La mémoire est commune : ne pas y mettre d'information personnelle d'un utilisateur que les autres ne doivent pas voir.
- Assistants séparés : un profil par personne (`hermes profile create NOM`), chacun avec sa mémoire, ses skills, son `.env` et son propre bot Telegram (un token par profil, obligatoire). Prévoir 20 minutes par profil supplémentaire. À cadrer le matin.
