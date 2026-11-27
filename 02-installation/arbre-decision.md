# Arbre de décision : système x disposition

À trancher pendant le cadrage, noter le résultat dans le cahier des charges. Ensuite, suivre les fiches dans l'ordre indiqué.

## Question 1 : quel système ?

```
Mac ?
├── Puce Apple (M1 ou plus récent) ........ mac.md
└── Mac Intel ............................. pas d'application Desktop. Ligne de commande : à vérifier.
                                            Proposer plutôt l'option serveur (dispositions.md, cas 4).

Windows ?
├── Windows 11 22H2 ou plus récent ........ windows.md (Desktop MSIX ou ligne de commande)
├── Windows 10 ............................ windows.md (ligne de commande seulement, le MSIX demande Windows 11 22H2)
└── Windows sur ARM (Surface, Snapdragon) . windows.md, section « Windows ARM »
```

Pas de WSL2 par défaut sur Windows : Hermes tourne nativement sur Windows 10 et 11 (doc « Windows (Native) Guide »). WSL2 reste une option pour un client technique.

## Question 2 : quelle disposition ?

```
Le client a-t-il un ordinateur allumé en permanence (ou presque) ?
├── Oui, un fixe ............................................. Cas 1 : fixe seul
│   └── et il veut aussi Hermes sur son portable ? ........... Cas 2 : fixe + portable
├── Non, seulement un portable ............................... Cas 3 : portable seul
│   └── il veut des tâches planifiées ou Telegram 24 h/24 ? .. Cas 4 : serveur (recommandé)
└── Plusieurs utilisateurs, ou besoin de disponibilité forte . Cas 4 : serveur
```

Détail de chaque cas : `dispositions.md`.

## Question 3 : quelle interface ?

| Besoin | Interface |
|---|---|
| Client peu à l'aise avec un terminal | Hermes Desktop (application) |
| Telegram et tâches planifiées qui doivent tourner même application fermée | Ligne de commande + passerelle installée comme service (`hermes gateway install`) |
| Les deux | Ligne de commande + service, puis `hermes desktop` pour l'application |

Point à vérifier avant la première intervention : si on installe uniquement le paquet Hermes Desktop, la passerelle Telegram et les tâches planifiées continuent-elles quand l'application est fermée ? La doc indique que l'application gère son propre backend local. Tant que ce n'est pas testé, installer la ligne de commande et la passerelle en service.

## Ordre des fiches

L'assistant `setup.sh` / `setup.ps1` suit cet ordre (voir `assistant-terminal.md`). Les fiches restent la référence.

1. `prise-en-main-a-distance.md` (distanciel seulement)
2. `mac.md` ou `windows.md`
3. `dispositions.md`, section du cas retenu
4. `telegram.md`
5. `verification.md`
