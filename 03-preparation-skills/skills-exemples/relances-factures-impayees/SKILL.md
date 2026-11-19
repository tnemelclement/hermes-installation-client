---
name: relances-factures-impayees
description: Lister les factures impayées et préparer les relances.
version: 0.1.0
author: Clément Mouly (tnemelclement), Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [factures, impayes, relances, comptabilite, client]
    related_skills: [himalaya, google-workspace, pdf]
---

# Suivi des factures impayées et relances en brouillon

Établit la liste des factures échues non payées à partir d'un export du logiciel de facturation (ou d'un dossier de factures et d'un tableau de suivi), calcule le retard et prépare des brouillons de relance graduée. Hermes ne marque aucune facture comme payée et n'envoie aucune relance sans validation.

## Quand l'utiliser

- Le client demande « quelles factures sont en retard ? », « prépare les relances ».
- Tâche planifiée hebdomadaire (liste + brouillons, sans envoi).
- Ne pas utiliser pour : mise en demeure envoyée sans relecture, recouvrement judiciaire, modification de la comptabilité.

## Réglages du client

- Source des factures : [export CSV/Excel du logiciel X dans le dossier ..., ou tableau de suivi ...]
- Colonnes attendues : numéro, client, adresse mail, date d'émission, date d'échéance, montant TTC, statut de paiement.
- Délai de paiement standard : [30 jours]
- Niveaux de relance :
  - Niveau 1 (J+7 après échéance) : rappel aimable.
  - Niveau 2 (J+21) : relance ferme, rappel des pénalités prévues aux conditions générales.
  - Niveau 3 (J+45) : brouillon de mise en demeure, à faire relire par le client (et son conseil si besoin).
- Mentions à rappeler : [pénalités de retard et indemnité forfaitaire pour frais de recouvrement prévues par les conditions générales du client, à vérifier avec lui ou son expert-comptable]
- Ton : vouvoiement, courtois.
- Signature : [à remplir]
- Clients à ne jamais relancer automatiquement : [liste]

## Prérequis

- Un export récent (moins de 24 h) ou un accès en lecture à la source des factures.
- Accès mail configuré si les relances doivent partir par mail (après validation).

## Procédure

1. Lire la source avec `read_file` (CSV, Excel ou PDF). Terminé quand chaque facture a un numéro, un client, une échéance, un montant et un statut, ou est listée comme « incomplète ».
2. Garder les factures non payées dont l'échéance est dépassée à la date du jour. Calculer le retard en jours. Terminé quand la liste est triée du plus grand retard au plus petit.
3. Vérifier dans la boîte mail (si accessible) les relances déjà envoyées et les réponses du client (promesse de paiement, contestation). Terminé quand chaque facture a son historique ou « aucun historique trouvé ».
4. Attribuer un niveau de relance selon le retard et l'historique. Une facture contestée ne reçoit pas de relance : la signaler au client.
5. Rédiger un brouillon par client (regrouper ses factures) : numéro, date, montant, échéance, retard, moyen de paiement, coordonnées pour joindre le client. Terminé quand chaque brouillon reprend exactement les montants de la source.
6. Présenter au client : un tableau récapitulatif (client, factures, total dû, retard, niveau proposé) et les brouillons. Terminé quand le tableau et les brouillons sont affichés.
7. Attendre la validation explicite de chaque relance. Envoyer seulement celles validées. Terminé quand chaque relance a une décision.
8. Proposer d'enregistrer un tableau de suivi (Excel) avec date de relance et niveau, dans le dossier indiqué par le client.

## Garde-fous

- Aucun envoi sans validation explicite du client pour chaque relance.
- En tâche planifiée : liste et brouillons seulement, notification sur Telegram, aucun envoi.
- Ne jamais modifier le logiciel de facturation ni marquer une facture payée.
- Montants recopiés à l'identique depuis la source. En cas de doute, ne pas rédiger, signaler.
- Un brouillon de mise en demeure est toujours signalé comme « à relire avant envoi ».
- Sur Telegram, afficher le total et le nombre de factures, pas les coordonnées bancaires.

## Pièges

- Un export ancien fait relancer des clients qui ont payé : vérifier la date de l'export et la signaler.
- Les avoirs et paiements partiels : les déduire, ou signaler la facture si la source ne permet pas de conclure.
- Formats de date (jour/mois ou mois/jour) dans les CSV : contrôler sur une facture connue.

## Vérification

- Le total des impayés calculé correspond au total affiché par le logiciel du client (contrôle avec lui le jour J).
- Chaque relance envoyée correspond à une validation.
