---
titre: Introduction
resume: Présentation du module, ce qu'est le statactivisme, les notions abordées
partie: Introduction générale
---

# Bienvenue dans l'atelier
format: slide

## Ce que vous allez apprendre

Les chiffres sont partout, tout le temps, en appuie aux décisions ménagériales, aux argumentaires politiques, aux débats télévisuels. Il est partout, il sert de preuve, mais aussi, il inquiète et est suspect : "on peut tout faire dire aux chiffres", "ce n'est pas mon avis", "les chiffres servent des intérêt".

S'il est partout, et s'il sert pour des prises de décision, autant se l'approprier pour s'en servir comme d'un outil de lutte social. Il est loin d'être suffisant, mais il est nécessaire de le maîtriser pour ne pas se laisser avoir par lui, pour produire un contre discours et, pourquoi pas, pour pousser à la mobilisation.

C'est avec ces objectifs en tête que je propose cette formation en statactivisme. Après 10 ans de travail comme méthodologue statisticien à Statbel, l'office belge de statistiques, après beaucoup de projets annexes comme collègues, soutien, militant, après un an d'écriture de billets de blog sur ce qu'il faut retenir et ignorer des chiffres qui nous entoure, j'ai envie de proposer cette formation pour armer intellectuellement d'autres dans leurs luttes au quotidien.

Exemple de projets :
Cartographe indépendante : Gaëlle Sutton https://gsutton.fr/
Monitore le climat :
Reporter sans frontière : analyse textuelle de CNEWS

## Pour qui ?

Des collectifs militants qui ont des bases de données qui traînent depuis des lustres et personnes pour y consacrer du temps.
Des associations qui veulent répondre par des arguments chiffrés à des contre vérités.
Des individus qui cherchent du travail et qui veulent ajouter cette compétence à leur CV.

## Les grandes sections du module

Lire une stat
- Où aller chercher l'info
- type de stat différente
- automatiser la récupération

Produire une stat
- Obtenir des micro données
- Modifier les micro données
- Traduire une question en code

Produire des données 
- Les différents modes de collecte
- Les types de sondage et leur impact sur l'extrapolation
- L'extraction via le web

Mettre en forme une stat
- produire des tableaux de synthèse
- produire des graphiques
- produire des cartes

## Les objectifs

Deux principaux :
- Comprendre les stats pour mieux y répondre, pour ne pas se laisser avoir par elle, et pourquoi pas s'en servir dans nos actions
- Produire des stats, des résultats, des tableaux de bord

La programmation ici est surtout nécessaire pour l'objectif n°2, non pas pour le premier.

## Les prérequis

Aucune en programmation, nous verrons tout cela à partir de 0

## L'outil utilisé

Le logiciel R est massivement utilisé pour réaliser de l'analyse de données. Il a été conçu pour rendre l'analyse de données accessible à touste, et sa communauté a toujours été toujours vers la pédagogie et l'enseignement.

R est libre d'installation et de modification. Vous pouvez l'avoir sur votre propre PC, mais il est également chargé dans cet environnement, ainsi vous pouvez découvrir et programmer ici directement.


# A ajouter dans cette partie

Introduction de base de R, et un tout petit de code : package, rép de travail, charger une DB

Problème : tout est lié. Importer une DB de stat sans la mettre en forme ne sert à rien, importer une DB d'open data dans la traiter non plus. Bref, il faudra suivre toutes les étapes.

Peut être que produire une stat est plus 

::: incremental
- **Lire** une base de données : ses lignes, ses colonnes, ses types
- **Filtrer**, **compter**, **résumer** avec quelques verbes du tidyverse
- **Croiser** et **représenter** les résultats
- **Interpréter**, et dire les limites de ce qu'on trouve
:::



## À vous de jouer

1. Lisez la carte, puis **exécutez** le code dans **Découverte** (bouton sous la carte).
2. Modifiez-le : changez une valeur, une colonne.
3. Vérifiez vos acquis dans **Exercices**.

::: centre
Une erreur n'est pas un échec : c'est R qui vous parle. Lisez le message.
:::

# Charger le tidyverse et la base

Dans RStudio, ces commandes se placent **en haut de chaque script**.

```r norun
install.packages("tidyverse")   # une seule fois sur votre ordinateur
library(tidyverse)              # à chaque ouverture de RStudio

setwd("G:/Mon Drive/Cours/Initiation R/M1 2026")   # votre dossier de travail
```

::: note
**Dans cet atelier, tout est déjà fait** : le tidyverse est chargé et les bases de données sont prêtes. Ces lignes ne sont pas exécutées ici, mais vous devrez les écrire dans vos propres scripts.
:::

# |> : le pipe

Le pipe prend le résultat de gauche et l'envoie dans la fonction de droite. Il se lit « **puis** ».

```r norun
db_nais |>                    # je prends la base des naissances,
  filter(DEPNAIS == 59) |>    # puis je garde le nord,
  count()                     # puis je compte les lignes
```

::: note
On passe à la ligne après chaque `|>` pour que le code reste lisible. Dans du code trouvé en ligne, vous verrez souvent `%>%` : c'est l'ancien pipe, qui fait la même chose dans presque tous les cas.
:::
