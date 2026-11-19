# Bibliothèque de cas d'usage par métier

Pour chaque métier : ce que Hermes peut faire réellement, avec quels moyens, et les limites. Les moyens cités sont documentés (skills fournies avec Hermes, outils intégrés, voir `SOURCES.md`). Ce qui dépend d'un logiciel tiers non vérifié est marqué « à vérifier ».

## Briques disponibles dans Hermes

Ces briques servent dans tous les métiers.

| Brique | Ce que ça permet | Source |
|---|---|---|
| Lecture de documents | Lire des PDF, des fichiers Word, Excel, PowerPoint (conversion en texte). PDF scannés : extraction plus fragile. | Doc « Document Extraction », skills `pdf`, `ocr-and-documents` |
| Production de documents | Créer ou modifier Word, Excel, PowerPoint, PDF. | Skills `microsoft-office`, `pdf` |
| Mails | Lire, chercher, préparer des réponses, envoyer (IMAP/SMTP via la skill `himalaya`, ou Gmail via `google-workspace`). Tri avec brouillons : skill `email-inbox-triage`. | Catalogue des skills |
| Agenda, Drive, Sheets, Docs (Google) | Lire et créer des événements, chercher dans Drive, lire et écrire des Sheets. | Skill `google-workspace` |
| Microsoft 365 (Outlook, OneDrive) | Mail Outlook par IMAP possible selon la configuration du compte. Agenda et OneDrive : à vérifier (pas de skill fournie dédiée trouvée dans la doc). | à vérifier |
| Web | Recherche, lecture de pages, navigation dans un site avec un navigateur piloté. | Doc « Tools & Toolsets » |
| Mémoire | Retenir les préférences, le contexte de l'entreprise, le ton. | Doc « Persistent Memory » |
| Tâches planifiées | Lancer une tâche à heure fixe et envoyer le résultat sur Telegram. Nécessite que la passerelle Hermes tourne. | Doc « Scheduled Tasks (Cron) » |
| Telegram | Écrire, envoyer des vocaux (transcription si un service STT est configuré), des photos, des fichiers ; recevoir des fichiers. | Doc « Telegram » |
| Connecteurs MCP | Brancher un service tiers qui fournit un serveur MCP. | Doc « MCP Integration » |
| Skills sur mesure | Écrire une procédure métier que Hermes suit à chaque fois. | Doc « Skills System » |

Limite générale : Hermes n'est pas un logiciel de comptabilité. Il ne remplace ni l'expert-comptable ni le logiciel de facturation. Il prépare, rapproche, résume, rédige, rappelle.

## Comptabilité et factures (indépendants, TPE, cabinets)

| Cas d'usage | Comment | Faisable dans la journée |
|---|---|---|
| Lister les factures impayées à partir d'un export (CSV, Excel) du logiciel de facturation, avec le retard en jours | Lecture du fichier, calcul, tableau | Oui |
| Préparer les brouillons de relance (1re relance aimable, 2e ferme, mise en demeure à valider par le client) | Skill `relances-factures-impayees` | Oui, en brouillon |
| Classer les factures fournisseurs reçues par mail dans un dossier par mois | Mail + fichiers | Oui si accès mail |
| Extraire montant, date, fournisseur des factures PDF dans un tableau pour l'expert-comptable | Lecture PDF, création Excel | Oui (vérifier les PDF scannés) |
| Créer une facture dans le logiciel de facturation | API du logiciel ou navigation dans le site | à vérifier selon le logiciel (Pennylane, Abby, Tiime, Indy, Sellsy, autre) |
| Rapprochement bancaire automatique | | Non le premier jour. À étudier selon l'export bancaire |
| Rappel des échéances (TVA, URSSAF, CFE) | Tâche planifiée avec la liste fournie par le client | Oui, dates fournies par le client ou l'expert-comptable |

## Artisan (bâtiment, dépannage, réparation)

| Cas d'usage | Comment | Faisable dans la journée |
|---|---|---|
| Préparer un devis à partir d'un vocal ou de notes envoyés sur Telegram depuis le chantier | Skill `preparation-devis` + grille tarifaire du client | Oui, en brouillon |
| Répondre aux demandes de devis reçues par mail (prise de rendez-vous, questions de base) | Skill `tri-mails-brouillons` | Oui, en brouillon |
| Résumé des mails et rendez-vous du jour à 7 h sur Telegram | Tâche planifiée | Oui si mail et agenda connectés |
| Relances de devis non signés après 15 jours | Export ou dossier des devis + brouillons | Oui si les devis sont accessibles |
| Rédiger des comptes rendus d'intervention à partir de photos et d'un vocal | Telegram (photos, vocal) + modèle de document | Oui, transcription à vérifier |
| Veille sur les aides (MaPrimeRénov', CEE) et les évolutions de normes | Skill `veille-secteur` | Oui. Vérifier toujours la source officielle |

## Profession libérale (avocat, consultant, thérapeute, architecte, expert)

| Cas d'usage | Comment | Faisable dans la journée |
|---|---|---|
| Trier les mails et préparer les réponses simples | Skill `tri-mails-brouillons` | Oui, en brouillon |
| Résumé de réunion ou d'entretien à partir de notes, avec actions et échéances | Skill `resume-reunion` (ou skill fournie `meeting-action-items`) | Oui |
| Extraire obligations et échéances d'un contrat ou d'un document | Skill fournie `document-to-action-items` | Oui |
| Préparer une lettre de mission ou une proposition à partir d'un modèle Word | Skill `microsoft-office` + modèle du client | Oui |
| Facturation des honoraires et relances | Voir « Comptabilité et factures » | Partiel |
| Veille juridique ou réglementaire | Skill `veille-secteur` | Oui, sources à citer |

Attention : secret professionnel. Pour les données de santé ou les dossiers couverts par le secret, voir `annexes/securite-rgpd.md` avant tout branchement de la boîte mail. Un modèle local peut être nécessaire.

## Commerce (boutique, e-commerce, restauration)

| Cas d'usage | Comment | Faisable dans la journée |
|---|---|---|
| Répondre aux questions fréquentes des clients reçues par mail (horaires, stock, livraison) | Skill `tri-mails-brouillons` + fiche FAQ | Oui, en brouillon |
| Résumé des ventes de la semaine à partir d'un export de caisse ou de la boutique en ligne | Lecture CSV/Excel, tableau, tâche planifiée | Oui si export disponible |
| Rédiger les fiches produits et les posts réseaux sociaux | Rédaction, création d'images possible selon le fournisseur | Oui |
| Suivi des commandes fournisseurs et relances | Mail + tableau | Oui, en brouillon |
| Surveiller les prix de concurrents ou fournisseurs | Skill fournie `product-price-monitor` | Oui, à tester sur les sites cibles |
| Connexion directe à la boutique en ligne (Shopify, WooCommerce, PrestaShop) | API ou MCP | à vérifier |

## Association

| Cas d'usage | Comment | Faisable dans la journée |
|---|---|---|
| Préparer les convocations et comptes rendus d'AG et de bureau | Skill `resume-reunion` + modèles | Oui |
| Suivi des cotisations à partir du tableau des adhérents, brouillons de relance | Lecture Excel/Sheets + brouillons | Oui |
| Répondre aux mails des bénévoles et adhérents | Skill `tri-mails-brouillons` | Oui, en brouillon |
| Veille sur les appels à projets et subventions | Skill `veille-secteur` | Oui |
| Plusieurs bénévoles qui utilisent le même assistant | Plusieurs utilisateurs autorisés sur Telegram, ou un profil par personne | Oui, à cadrer (mémoire partagée) |

Attention : données des adhérents. Limiter ce qui est donné à Hermes au strict nécessaire.

## Agence (communication, web, immobilier, voyage)

| Cas d'usage | Comment | Faisable dans la journée |
|---|---|---|
| Préparer les propositions commerciales à partir d'un brief | Skill `preparation-devis` adaptée + modèle | Oui |
| Comptes rendus de réunion client avec actions | Skill `resume-reunion` | Oui |
| Veille concurrentielle sur des entreprises nommées | Skill fournie `competitor-news-monitor` ou `veille-secteur` | Oui |
| Rédaction (articles, posts, annonces immobilières) avec le ton de l'agence | Mémoire + SOUL.md (personnalité) + skill | Oui |
| Reporting hebdomadaire (tableau, PDF) envoyé sur Telegram | Tâche planifiée + création de document | Oui si les données sont accessibles |
| Plusieurs collaborateurs, chacun son assistant | Profils Hermes, un bot Telegram par profil | Oui, prévoir plus de temps |

## Gestion spécifique du métier

Pour un métier qui n'est pas dans la liste, appliquer la même méthode :

1. Repérer les documents d'entrée (mails, PDF, exports, notes vocales).
2. Repérer le document ou l'action de sortie (brouillon, tableau, devis, rappel).
3. Écrire les règles métier en clair avec le client (tarifs, délais, mentions obligatoires, ton).
4. En faire une skill (`03-preparation-skills/`).
5. Garder la validation humaine sur tout ce qui sort.
