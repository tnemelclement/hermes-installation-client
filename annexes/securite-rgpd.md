# Sécurité et RGPD

Ce document sert à expliquer au client ce qui se passe avec ses données, et à choisir le fournisseur de modèle. Il ne remplace pas un avis juridique. Sources : FAQ officielle (« Is my data sent anywhere? », « Can I use it offline / with local models? »), doc « Security », « Local Models », « Telegram ».

## Ce qui reste sur la machine

D'après la FAQ officielle : Hermes ne collecte pas de télémétrie ni de statistiques d'usage. Les conversations, la mémoire et les skills sont stockées localement, dans le dossier de données Hermes (`~/.hermes/` sur Mac et Linux, `%LOCALAPPDATA%\hermes\` sur Windows).

## Ce qui part à l'extérieur

| Vers | Quoi | Pourquoi |
|---|---|---|
| Fournisseur du modèle (Nous Portal, OpenRouter, Anthropic, OpenAI, Mistral, etc.) | Chaque demande, et tout ce que Hermes lit pour y répondre : extraits de mails, contenu des PDF, résultats de recherche, mémoire et instructions | Le modèle doit voir le texte pour répondre |
| Telegram | Les messages échangés avec le bot, les vocaux, photos et fichiers | Transport des messages |
| Services d'outils (recherche web, transcription vocale, images) selon la configuration | Les requêtes de recherche, l'audio des vocaux | Fonctions correspondantes |
| Google, Microsoft, hébergeur mail | Les actions faites sur les comptes connectés | Normal, ce sont les comptes du client |

Point clé pour le client : un mail lu par Hermes est envoyé, au moins en partie, au fournisseur du modèle.

## Choisir le fournisseur de modèle

Critères à vérifier pour chaque fournisseur au moment de la vente (conditions changeantes, à vérifier sur leurs pages officielles) :

- Localisation du traitement (UE ou hors UE) et transferts de données.
- Engagement de non-utilisation des données pour l'entraînement (offres API et offres grand public diffèrent souvent).
- Durée de conservation des requêtes.
- Existence d'un accord de traitement des données (DPA, article 28 du RGPD).
- Pour OpenRouter : c'est un intermédiaire, les données passent ensuite chez le fournisseur du modèle choisi. Les règles dépendent des deux.

Options à présenter (positionnement à vérifier) :

| Option | Pour qui |
|---|---|
| Nous Portal | Installation la plus simple (un abonnement, modèle et outils) |
| Fournisseur API grand compte (Anthropic, OpenAI) | Qualité élevée, conditions API à vérifier |
| Fournisseur européen (Mistral, ou hébergement UE via un agrégateur) | Client sensible à la localisation UE |
| Modèle local | Données sensibles, secret professionnel |

Décision par défaut : à prendre par Clément.

## Option modèle local

D'après la doc « Local Models » : Hermes peut faire tourner des modèles ouverts sur la machine, sans compte, sans clé et sans accès réseau une fois le modèle téléchargé. La fonction est disponible dans Hermes Desktop sur macOS, Windows et Linux. Autre voie : un serveur local compatible (Ollama, llama.cpp, LM Studio) configuré comme « Custom endpoint » via `hermes model`.

Limites à expliquer :

- Machine puissante nécessaire (mémoire, GPU ou puce Apple récente). Configuration minimale : à vérifier selon le modèle.
- Qualité et fiabilité des outils inférieures aux grands modèles en ligne. La doc signale que les petits modèles (moins de 30 milliards de paramètres environ) oublient souvent d'appeler l'outil de mémoire.
- Hermes demande un contexte d'au moins 64 000 tokens avec un modèle local (FAQ).
- Telegram reste un service externe : les messages Telegram sortent quand même. Pour des données très sensibles, utiliser Hermes uniquement sur l'ordinateur.

## Mesures de sécurité appliquées pendant la journée

- Le client saisit lui-même tous les secrets. L'intervenant n'en garde aucune copie.
- Accès Telegram limité aux identifiants autorisés (refus par défaut des inconnus).
- Approbation des commandes dangereuses active (mode `smart` par défaut, `manual` possible).
- Aucun envoi sortant sans validation du client, écrit dans les skills, la mémoire et `SOUL.md`.
- Comptes connectés limités aux besoins du cahier des charges, en lecture seule quand c'est possible.
- Sauvegarde `hermes backup` remise au client (elle contient ses secrets : stockage chiffré ou hors ligne).

## RGPD : points à aborder avec le client

- Le client reste responsable de traitement. Le fournisseur du modèle agit comme sous-traitant ou destinataire selon son offre (à vérifier dans ses conditions).
- Inscrire le traitement « assistant IA » dans le registre des traitements du client, s'il en tient un.
- Minimisation : ne connecter que les boîtes et dossiers nécessaires.
- Données de santé, données sensibles (article 9 du RGPD), secret professionnel : modèle local ou fournisseur avec garanties adaptées, après avis du DPO ou du conseil du client. À défaut, exclure ces données du périmètre.
- Information des personnes : si Hermes traite les mails des clients du client, la politique de confidentialité du client peut devoir le mentionner (à vérifier avec son conseil).
