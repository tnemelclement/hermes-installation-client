# Méthode pendant la pause (12 h 30 - 13 h 45)

But : transformer le cahier des charges en 2 à 4 skills prêtes à installer à 13 h 45. Durée de travail : 60 minutes, plus 15 minutes pour manger.

Une skill est un fichier `SKILL.md` (plus éventuellement des fichiers annexes) que Hermes charge quand la tâche correspond. Elle décrit une procédure : quand l'utiliser, quoi faire étape par étape, les pièges, comment vérifier. Elle devient aussi une commande : `/nom-de-la-skill` dans le terminal ou sur Telegram (doc « Skills System »).

## Déroulé

| Temps | Action |
|---|---|
| 12 h 30 - 12 h 40 | Relire le cahier des charges. Pour chaque cas retenu : entrée (mail, PDF, export, vocal), sortie (brouillon, tableau, devis), règles métier, interdits. |
| 12 h 40 - 12 h 50 | Choisir l'exemple le plus proche dans `skills-exemples/` et le copier dans un dossier de travail du client (hors de ce repo si on y met des noms, tarifs ou adresses réels). |
| 12 h 50 - 13 h 25 | Adapter chaque skill : nom, description, déclencheurs, règles du client (ton, signature, tarifs, délais), outil de mail ou de stockage réellement connecté. 10 minutes par skill. |
| 13 h 25 - 13 h 30 | Relecture avec la checklist ci-dessous. |
| 13 h 30 - 13 h 45 | Manger. |

## Règles de rédaction

- Une skill = une tâche. Pas de skill « fait tout ».
- Nom en minuscules avec tirets, 64 caractères maximum. Il devient la commande `/nom`.
- Description en une phrase de 60 caractères maximum, terminée par un point. C'est elle que Hermes lit pour décider de charger la skill : la tâche doit y être claire dès le début. Mettre la description entre guillemets si elle contient deux-points.
- Étapes numérotées, chacune avec un critère de fin vérifiable (« terminé quand la liste contient tous les mails non lus des 24 dernières heures »).
- Citer les outils Hermes par leur nom (`read_file`, `search_files`, `write_file`, `web_search`, `web_extract`, `terminal`, `cronjob`), pas des commandes shell.
- Pas de chemin propre à une machine en dur sauf s'il est noté dans la section « Réglages du client » et vérifié sur la machine.
- Pas de secret dans une skill. Jamais.

## Règle absolue : aucun envoi sortant sans validation

Chaque skill qui produit quelque chose destiné à l'extérieur (mail, relance, devis, message) doit :

1. produire un brouillon (texte dans la conversation, fichier dans un dossier de brouillons, ou brouillon dans la messagerie si le connecteur le permet) ;
2. montrer au client le brouillon complet avec destinataire, objet et pièces jointes ;
3. attendre une validation explicite (« oui, envoie », « valide ») pour ce brouillon précis ;
4. ne jamais interpréter un silence, un « ok » ambigu ou une validation d'un autre brouillon comme un accord ;
5. dans une tâche planifiée, ne jamais envoyer : seulement préparer et notifier.

Cette règle est écrite dans chaque skill exemple, section « Garde-fous ». Ne pas l'enlever.

## Checklist de relecture

- [ ] Le fichier commence par `---` dès le premier caractère (pas de ligne vide avant).
- [ ] Champs présents : `name`, `description`, `version`, `author`, `license`, `platforms`, `metadata.hermes.tags`.
- [ ] Description de 60 caractères maximum, une phrase, un point final.
- [ ] Sections : quand l'utiliser, prérequis, procédure, garde-fous, pièges, vérification.
- [ ] La règle « aucun envoi sans validation » est présente si la skill produit un contenu sortant.
- [ ] Les réglages du client sont remplis (ton, signature, tarifs, dossiers).
- [ ] Aucun secret, aucun mot de passe.
- [ ] Le français est correct, le vouvoiement est indiqué pour les textes destinés aux clients du client (sauf choix contraire).

Vérification automatique du format (facultatif, sur l'ordinateur de l'intervenant) : voir le script dans `gabarit-SKILL.md`.

## Alternative : `/learn`

Hermes sait créer une skill à partir d'une description, d'un document ou d'une procédure qu'on vient de lui faire faire (`/learn ...`, doc « Skills System »). Utile au suivi J+7 pour que le client crée ses propres skills. Le jour J, on préfère partir des exemples relus, plus prévisibles.
