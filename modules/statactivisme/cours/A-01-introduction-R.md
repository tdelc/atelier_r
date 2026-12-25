---
titre: Introduction à R
resume: R, RStudio, et l'atelier
partie: Introduction générale
---

# Premiers pas avec R

R est un langage de programmation et un logiciel libre destiné aux statistiques et à la science des données. R est également un logiciel libre d'utilisation, que vous pouvez installer gratuitement sur la plupart des ordinateurs actuels.

R se télécharge à partir du site web https://www.r-project.org/. Vous devez choisir votre système d'exploitation pour télécharger l'exécutable. Choisissez la version de base de R, contenant le moins de packages complémentaires, nous aborderons ces notions durant la formation.

# Utiliser R avec RStudio

En plus de R, je vous conseille d'installer le logiciel RStudio. C'est un environnement de développement intégré (IDE) libre également dédié à la programmation en R. Il rend l'usage de R bien plus aisé, car il intègre des fonctionnalités pour voir les données, l'aide sur les fonctions, la coloration syntaxique, etc.

Vous devez installer à la fois R et RStudio sur votre ordinateur, puis lancer uniquement RStudio. Ce logiciel est divisé en quatre fenêtres principales, chacune ayant un rôle spécifique.

![Interface de RStudio](images/RStudio.png "Capture d'écran")

La fenêtre de script : La première fenêtre, souvent située en haut à gauche, est celle du script. Cette zone permet de créer des fichiers de script (.R), de les exécuter en partie ou en totalité, et de sauvegarder le travail. L'éditeur de script supporte également des fonctionnalités telles que la coloration syntaxique, le balisage automatique et le repliement de code, ce qui facilite la lecture et la rédaction du code. Les scripts ne sont "que" des fichiers texte, et ne contiennent aucun résultat ou calcul.

La fenêtre de console : Juste en dessous de la fenêtre de script se trouve la console. C'est ici que le code R est exécuté, et où les résultats des commandes sont affichés. Il est possible d'y exécuter directement des commandes. Cette interaction directe avec l'environnement R est pratique pour tester des morceaux de code rapidement, vérifier les résultats des analyses et gérer les packages R.

::: note
Remarque : il est souvent plus pratique d'afficher la fenêtre de console en haut à droite. Cela se fait dans le menu `View -> Panes -> Console on Right`.
:::

La fenêtre d'environnement : En haut à droite, la fenêtre d'environnement montre une liste des objets R actuellement chargés, comme les vecteurs, les bases de données, et les fonctions. Cette fenêtre offre une vue d'ensemble et un accès rapide à l'ensemble des données avec lesquelles vous travaillez.

La fenêtre de fichiers, graphiques, packages et aide : En bas à droite, cette fenêtre permet de naviguer dans les fichiers du système, de visualiser les graphiques générés, de gérer les packages R et d'accéder à la documentation sur les fonctions et les packages R.


# Les packages R et le tidyverse

Le logiciel R est équipé d'une série de fonctions qui constituent la base de son fonctionnement. Pour répondre à des besoins spécifiques, il est nécessaire d'ajouter des packages. Ces derniers sont des collections de fonctions ciblées, conçues pour des domaines d'analyse particuliers. En tant que logiciel open-source, R permet à quiconque de développer et de proposer de nouveaux packages. Toutefois, tous les packages ne bénéficient pas de la même garantie de fiabilité. À cet égard, le Comprehensive R Archive Network (CRAN) joue un rôle essentiel en regroupant les packages et en s'efforçant de garantir leur qualité autant que possible. Je vous conseille donc de vous limiter aux packages accessibles directement via le CRAN, ou de faire preuve de prudence pour les autres packages.

Dans le cadre du cours, nous aurons essentiellement besoin d'un package : `tidyverse`. Le package `tidyverse` est une collection de packages devenus populaires en analyse de données. Il contient les packages `ggplot2` pour réaliser des graphiques, `dplyr` pour manipuler des bases de données, `tidyr` pour nettoyer des bases de données, `readr` pour importer, `purrr` pour automatiser certaines étapes, `stringr` pour manipuler des chaînes de caractères, `forcats` pour manipuler des données stockées sous forme de facteurs (vous pouvez retrouver la présentation de ces packages ici : https://www.tidyverse.org/packages/). Tous ces packages facilitent grandement l'écriture de code en R.

Sur votre ordinateur, dans RStudio, vous devez d'abord installer ce package `tidyverse`. Pour cela, vous pouvez créer un script R (bouton *New File* en haut à gauche) et y écrire la ligne suivante :

```r norun
install.packages("tidyverse") # une seule fois sur votre ordinateur
library(tidyverse) # à chaque ouverture de RStudio
```

La fonction `install.packages` viendra installer tous les fichiers nécessaires sur votre ordinateur. Vous avez pour cela besoin d'une connexion internet. La fonction `library` charge en mémoire le package durant votre session de programmation. Vous n'avez besoin d'installer le package qu'une seule fois, mais vous devez le charger à chaque session.

# Script et console

En écrivant les commandes de la carte précédente, rien n'a encore été exécuté dans votre logiciel R. Vous devez voir un script R comme un simple texte dans lequel sont écrites des lignes de programmation. Pour **exécuter** du code, il faut venir le placer dans la *Console* R (située vraisemblablement en bas à gauche sur votre RStudio). Pour ce faire, vous sélectionnez le code souhaité dans la fenêtre de script, et vous cliquez sur le bouton *Run* en haut à droite de la fenêtre de script. RStudio va alors copier-coller le code sélectionné dans la console pour l'exécuter.

Vous pouvez tout à fait écrire et exécuter directement du code dans la console R. Mais alors, vous ne gardez aucune trace de ce que vous avez réalisé. Il est préférable de rédiger le code dans le script, puis de l'exécuter progressivement.

Remarquez ici qu'il est possible d'ajouter des commentaires dans votre code avec le symbole #. Automatiquement, la suite de la ligne est colorée en vert, et rien ne sera exécuté dans la console R. Cela permet de préciser le fonctionnement d'une ligne de code, ou de déjà indiquer certains résultats manuellement, pour vous-même ou pour des camarades lisant le script après vous.

# L'atelier

### Introduction à l'atelier

::: note
**Dans cet atelier, tout est déjà fait** : le tidyverse est chargé et les bases de données sont prêtes.
:::

Vous pouvez librement utiliser l'atelier pour apprendre à utiliser R, découvrir les fonctions et faire des exercices. L'environnement est sécurisé et il n'est pas possible de réaliser des commandes hors de celles définies en liste blanche. Vous verrez apparaître des messages d'erreur comme sur votre propre ordinateur, et ainsi comprendre comment vous corriger.

Pensez également à configurer R et à vous exercer sur votre ordinateur, car il y a toujours des subtilités (chemin d'accès, configuration réseau, ...) propres à chaque situation. Le cadre de l'atelier est un cadre idéal pour débuter.

### Comment se présente une leçon

- **Des cartes** : Chaque carte présente une notion : une explication, **le code**, son **résultat** réellement calculé, puis un commentaire.
- **Des diapositives** : Certaines cartes sont des **diaporamas** : avancez avec **→**, revenez avec **←**, et passez en plein écran avec **F**.

### À vous de jouer

1. Lisez la carte, puis **exécutez** le code dans **Découverte** (bouton sous la carte).
2. Modifiez-le : changez une valeur, une colonne.
3. Vérifiez vos acquis dans **Exercices**.
