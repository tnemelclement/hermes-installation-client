---
name: preparation-devis
description: Préparer un devis brouillon depuis une note ou un vocal.
version: 0.1.0
author: Clément Mouly (tnemelclement), Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [devis, chiffrage, artisan, client]
    related_skills: [microsoft-office, pdf]
---

# Préparation de devis

Transforme une demande (mail, note, vocal Telegram, photos de chantier) en devis brouillon à partir de la grille tarifaire et du modèle du client. Le devis reste un brouillon : le client relit, corrige, puis l'envoie lui-même ou valide l'envoi.

## Quand l'utiliser

- Le client envoie depuis Telegram « devis pour Mme Martin, remplacement chauffe-eau 200 L, pose comprise ».
- Une demande de devis arrive par mail et le client demande de la préparer.
- Ne pas utiliser pour : facture définitive, contrat, prix hors grille sans accord du client.

## Réglages du client

- Grille tarifaire : [fichier Excel ou CSV : désignation, unité, prix unitaire HT, taux de TVA]
- Modèle de devis : [fichier Word ou Excel du client]
- Mentions obligatoires : [à fournir par le client : SIRET, assurance, durée de validité, conditions de paiement, autres mentions de son métier]
- Taux de TVA applicables : [à confirmer avec le client ou son expert-comptable]
- Numérotation : [format, dernier numéro utilisé]
- Dossier de sortie : [dossier « Devis brouillons »]
- Ton du mail d'accompagnement : vouvoiement.

## Prérequis

- Grille tarifaire et modèle de devis copiés sur la machine où tourne Hermes.
- Skill `microsoft-office` (Word, Excel) ou `pdf` disponible.

## Procédure

1. Lire la demande (texte, transcription du vocal, photos). Lister : client, adresse du chantier, prestations, quantités, contraintes. Terminé quand chaque prestation a une quantité ou est marquée « quantité à préciser ».
2. Associer chaque prestation à une ligne de la grille tarifaire avec `read_file`. Terminé quand chaque prestation a une ligne de grille ou est marquée « hors grille, prix à fixer par le client ».
3. Si une information manque (quantité, référence, accès), poser au plus 3 questions groupées au client. Ne pas deviner.
4. Remplir le modèle de devis : lignes, quantités, prix unitaires HT, TVA, totaux, mentions. Enregistrer avec `write_file` (ou la skill `microsoft-office`) dans le dossier de sortie, nom `DEVIS-BROUILLON-[client]-[date]`. Terminé quand le fichier existe et que les totaux sont recalculés.
5. Envoyer au client un récapitulatif : lignes, total HT, TVA, total TTC, points à vérifier, chemin du fichier. Sur Telegram, joindre le fichier.
6. Préparer, si demandé, un brouillon de mail d'accompagnement. Ne pas l'envoyer sans validation explicite.

## Garde-fous

- Aucun envoi au client final sans validation explicite.
- Aucun prix inventé : une prestation hors grille reste « prix à fixer ».
- Ne pas modifier la grille tarifaire.
- Le mot « BROUILLON » reste dans le nom du fichier tant que le client n'a pas validé.

## Pièges

- La transcription d'un vocal peut déformer les chiffres et les références : relire les quantités avec le client.
- Les taux de TVA dépendent de la nature des travaux et du client : ne jamais choisir à la place du client.
- Un modèle Word complexe (tableaux imbriqués) peut mal se remplir : tester au premier usage, sinon passer par Excel.

## Vérification

- Total HT = somme des lignes. Total TTC = HT + TVA.
- Chaque ligne du devis renvoie à une ligne de la grille ou est signalée.
- Le fichier est dans le dossier de sortie et s'ouvre.
