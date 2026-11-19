# Gabarit de SKILL.md

Format vérifié dans la doc officielle (« Skills System », section « SKILL.md Format ») et dans la skill `hermes-agent-skill-authoring` de l'installation de Clément. Exigences minimales du validateur Hermes : le fichier commence par `---`, l'en-tête YAML se ferme par `---`, contient `name` et `description`, et le corps n'est pas vide.

Copier le bloc ci-dessous dans `NOM-DE-LA-SKILL/SKILL.md`, remplacer ce qui est entre crochets.

```markdown
---
name: [nom-en-minuscules-avec-tirets]
description: "[Une phrase de 60 caractères maximum, avec un point.]"
version: 0.1.0
author: [Prénom Nom de l'intervenant], Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [client, metier, a-adapter]
    related_skills: []
---

# [Titre de la skill]

[2 ou 3 phrases : ce que fait la skill, ce qu'elle ne fait pas.]

## Quand l'utiliser

- [Déclencheur 1, par exemple : « le client demande de trier ses mails »]
- [Déclencheur 2]
- Ne pas utiliser pour : [cas exclus]

## Réglages du client

- Ton : [vouvoiement, formel / chaleureux]
- Signature : [texte de signature]
- Dossiers ou boîtes concernés : [à remplir]
- Règles métier : [tarifs, délais, mentions obligatoires]
- Interdits : [ce que la skill ne doit jamais toucher]

## Prérequis

- [Compte ou connecteur nécessaire, par exemple skill `himalaya` configurée]
- [Fichiers nécessaires]

## Procédure

1. [Étape]. Terminé quand [critère vérifiable].
2. [Étape]. Terminé quand [critère vérifiable].
3. Présenter le résultat au client. Terminé quand le client a validé ou demandé une correction.

## Garde-fous

- Aucun envoi sortant (mail, message, document) sans validation explicite du client pour ce contenu précis.
- En tâche planifiée : préparer et notifier seulement, ne jamais envoyer.
- Ne pas inventer de montant, de date, de nom ou d'engagement : signaler ce qui manque.
- Ne pas copier de données sensibles dans la réponse au-delà du nécessaire.

## Pièges

- [Piège connu et comment l'éviter]

## Vérification

- [Comment prouver que la skill a bien marché]
```

## Champs de l'en-tête

| Champ | Obligatoire | Règle |
|---|---|---|
| `name` | Oui (validateur) | Minuscules, tirets, 64 caractères max. Devient `/name` |
| `description` | Oui (validateur) | 60 caractères max (standard de la doc), une phrase. Guillemets si deux-points |
| `version` | Recommandé | Commencer à 0.1.0 |
| `author` | Recommandé | La personne d'abord, puis « Hermes Agent » |
| `license` | Recommandé | MIT par défaut |
| `platforms` | Facultatif | Restreint la skill à des OS. `[linux, macos, windows]` si elle n'utilise que les outils Hermes |
| `metadata.hermes.tags` | Recommandé | Mots-clés |
| `metadata.hermes.related_skills` | Facultatif | Noms de skills installées |
| `required_environment_variables` | Facultatif | Clés nécessaires. Hermes les demande de façon sécurisée en local, jamais dans le chat Telegram |

## Où mettre la skill

- Mac et Linux : `~/.hermes/skills/[categorie]/[nom]/SKILL.md`
- Windows : `%LOCALAPPDATA%\hermes\skills\[categorie]\[nom]\SKILL.md`
- Avec un profil nommé : dans le dossier `skills/` du profil.

Voir `04-configuration-metier/01-installer-les-skills.md`.

## Vérification automatique du format

Sur l'ordinateur de l'intervenant, avec Python et PyYAML :

```python
import pathlib, re, yaml
for p in pathlib.Path("skills-exemples").glob("*/SKILL.md"):
    c = p.read_text(encoding="utf-8")
    assert c.startswith("---"), p
    m = re.search(r"\n---\s*\n", c[3:])
    fm = yaml.safe_load(c[3:m.start() + 3])
    assert "name" in fm and "description" in fm, p
    assert len(fm["description"]) <= 60, (p, len(fm["description"]))
    assert fm["description"].endswith("."), p
    assert c[m.end() + 3:].strip(), p
    print("OK", p, fm["name"])
```
