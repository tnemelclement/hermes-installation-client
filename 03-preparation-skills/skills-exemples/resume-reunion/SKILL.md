---
name: resume-reunion
description: "Résumer une réunion : décisions, actions, échéances."
version: 0.1.0
author: Clément Mouly (tnemelclement), Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [reunion, compte-rendu, actions, client]
    related_skills: [meeting-action-items, microsoft-office]
---

# Résumé de réunion

Transforme des notes, une transcription ou un vocal en compte rendu court : décisions, actions avec responsable et échéance, points ouverts. Prépare le mail de diffusion en brouillon.

## Quand l'utiliser

- Le client envoie ses notes ou un vocal après un rendez-vous et demande un compte rendu.
- Le client dépose une transcription dans un dossier et demande le résumé.
- Ne pas utiliser pour : procès-verbal juridique (AG, conseil) sans relecture, enregistrement d'une réunion sans l'accord des participants.

## Réglages du client

- Modèle de compte rendu : [titre, date, participants, décisions, actions, points ouverts]
- Dossier de sortie : [dossier « Comptes rendus »]
- Format : [Word, PDF ou texte]
- Diffusion habituelle : [liste ou « au cas par cas »]
- Ton : vouvoiement.

## Prérequis

- Notes, transcription (texte, PDF, Word) ou vocal transcrit.

## Procédure

1. Lire la source avec `read_file`. Repérer date, participants, sujets. Terminé quand chaque participant cité est listé.
2. Extraire les décisions (ce qui a été acté), les actions (qui, quoi, quand) et les points ouverts. Citer le passage source pour chaque action. Terminé quand chaque action a un responsable et une échéance, ou porte la mention « responsable à préciser » ou « échéance à préciser ».
3. Rédiger le compte rendu selon le modèle, en moins d'une page si possible. Enregistrer dans le dossier de sortie. Terminé quand le fichier existe.
4. Présenter au client le compte rendu et la liste des points à confirmer.
5. Si demandé : préparer le brouillon du mail de diffusion. Attendre la validation explicite avant tout envoi.
6. Si demandé : proposer de créer des rappels pour les actions du client (tâche planifiée ponctuelle). Créer seulement après accord.

## Garde-fous

- Aucun envoi sans validation explicite du client.
- Ne pas attribuer une action à une personne si la source ne le dit pas.
- Ne pas ajouter de décision absente de la source.
- Données sensibles (santé, conflit, RH) : les signaler, ne pas les reprendre dans un message Telegram.

## Pièges

- Une transcription automatique confond les noms propres : faire valider la liste des participants.
- Les dates relatives (« jeudi prochain ») : les convertir en date et le signaler.

## Vérification

- Chaque action du compte rendu renvoie à un passage de la source.
- Le client a relu et validé avant diffusion.
