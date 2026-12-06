---
titre: Introduction
resume: Présentation du module, ce qu'est le statactivisme, les notions abordées
partie: Introduction générale
---

# Bienvenue dans l'atelier
format: slide

Les statistiques pèsent lourd dans le débat public. Elles servent à justifier des politiques, à rendre visibles certaines réalités et à en ignorer d'autres. Les chiffres sont utilisés pour objectiver une situation, mais celui ou celle produisant, collectant, diffusant le chiffre garde la main sur sa définition, et donc sur son impact potentiel.

S'il est partout, et s'il sert pour des prises de décision, autant se l'approprier pour s'en servir comme d'un outil de lutte social. Pour dénombrer ce qui ne l'est pas encore, pour contrer les argumentaires fallacieux, avoir des notions de statistiques peut apporter beaucoup au débat. Il est loin d'être suffisant, il ne remplacera pas les actions concrètes de terrain, les mobilisations, les rapports de force. Mais il est utile en soutien, pour ne pas se laisser avoir par lui, pour produire un contre discours et, pourquoi pas, pour pousser à la mobilisation. Je reprends ici le terme de "statactivisme" (provenant de l'ouvrage collectif de 2014 dirigé par Isabelle Bruno, Emmanuel Didier et Julien Prévieux) : se réapproprier outil qu'est la statistique : utiliser, critiquer, détourner ou produire des chiffres pour soutenir l'action militante.

Exemple de projets :
Cartographe indépendante : Gaëlle Sutton https://gsutton.fr/
Monitore le climat :
Reporter sans frontière : analyse textuelle de CNEWS

Je travaille depuis plus de dix ans comme méthodologue statisticien à Statbel, l'office belge de statistiques. En parallèle à ce travail, et même avant celui-ci, j'ai collaboré à de nombreux projets annexes tournant autour de la statistiques et de la quantification. J'enseigne à l'université de Lille depuis environ dix ans également, à la fois un cours de webscraping et d'introduction à l'analyse de base de données. C'est l'occasion de former des futur·es économistes, sociologues, politologues à la statistique d'un point de vue très concret et utilisable rapidement. Enfin, je tiens depuis un an le blog "1000 personnes pensent que" sur le site web Mediapart où je décortique les sondages et d'autres statistiques médiatiques, pour parler de la méthodologie qui les a produit. 

C'est avec ces objectifs en tête que je propose cette formation en statactivisme. Il s'agit d'une formation en éducation populaire pour les militantes et militants progressistes qui veulent s'emparer des statistiques. Je souhaite essayer de vous faire acquérir à la fois des notions techniques de programmation, mais aussi des notions de lecture des statistiques, de recherche de bases de données déjà produites et de compréhension des instituts de statistiques et de leur méthodologie.

Comme association ou collectif militant, si vous avez des bases de données qui traînent dans votre ordinateur depuis des lustres et personne pour les traiter, cela peut être l'occasion de se lancer. Comme ASBL voulant répondre par des arguments chiffrées à des contre vérités circulant sur les réseaux sociaux, la formation peut vous fournir les outils. Comme individu cherchant un travail où la statistique peut être mobilisé, vous pouvez venir pour ajouter cette compétence à votre CV.

Concrètement, cette formation se déroulera sur dix semaines, avec un cours chaque lundi de 19h à 21h sur la plateforme Twitch. Il n'y a besoin d'aucun compte pour suivre le cours, mais je conseille tout de même de compléter le formulaire d'inscription pour avoir accès aux supports de cours et d'autres informations par mail. Entre les séances sur Twitch, afin d'échanger plus longuement entre vous et entre nous, je met à disposition un serveur Discord. Il s'agit d'un forum de discussion avec la possibilité pour les personnes inscrites (il suffit d'un compte gratuit) de poser des questions, d'échanger, d'accéder à des ressources plus facilement. Enfin, la formation s’appuiera beaucoup sur une plateforme d'atelier interactive développée spécifiquement pour les besoins. Accessible sans inscription, cet atelier reprend tout le support de cours, permet de découvrir la programmation en codant soi même directement dans l'interface sans rien installer sur votre ordinateur, et contient des exercices de validations des notions vues durant la formation. Cet atelier sera le support de cours durant les séances sur Twitch et accessible en autonomie entre les séances.

Vous n'avez besoin d'aucune connaissance préalable en statistique ou en programmation pour participer à cette formation. Nous partons de zéro à partir d'un logiciel libre, gratuit et facile à utiliser : R. Le logiciel R est aujourd'hui massivement utilisé pour réaliser de l'analyse de données, en entreprise, en institut de statistique publique. Il a été conçu pour rendre l'analyse de données accessible à touste, et sa communauté a toujours été toujours vers la pédagogie et l'enseignement. R est libre d'installation et de modification. Vous pouvez l'avoir sur votre propre PC, mais il est également chargé dans l'atelier, ainsi vous pouvez découvrir et programmer ici directement. Tout sera présenté sur place, avec des tutoriels, exercices et démonstrations pour vous aider à vous familiariser avec ces notions.

La formation ne se basera pas sur l'intelligence artificielle générative pour produire les chiffres ou le code informatique produisant ces chiffres. Mon objectif est de former à l'usage des outils et leur compréhension sans besoin de recourir à cette nouvelle technologie. Selon vos questions, et aussi à certains moments de la formation, je parlerais de comment utiliser intelligemment ces outils dans ce cadre. J'utilise pour ma part régulièrement l'IA générative et je pourrais vous expliquer pourquoi et dans quelle cadre je la mobilise. Je précise enfin que le support de cours sont relus et améliorés par IA, et que la première version de l'atelier interactif a été codé par elle, dans un language de programmation que je maîtrise, me permettant de garder la main sur toutes les étapes du processus.

Nous commencerons la formation par apprendre comment **lire une stat** (partie 1). Cela implique déjà de savoir où la chercher, où la récupérer. Nous verrons alors les fournisseurs de données statistiques en France, en Belgique et en Europe, et aussi les différents types de statistiques disponibles : sondage, recensement, registre. Concernant la programmation informatique, nous verrons comment automatiser une récupération, filtrer les données nécessaires et mettre en forme les chiffres voulues.

Nous aborderons ensuite comment **produire une stat** (partie 2) à partir de vos données ou de bases de données librement accessible. La production de statistique implique d'obtenir des micro données, de les filtrer, de les modifier pour créer les variables spécifiques à votre sujet. Il sera ici davantage question de programmation, mais surtout de comment traduire une question en code informatique.

Pour produire une stat, il faut avoir les micro-données déjà accessible. La partie suivante aborde justement comment **produire des données** en présentant les différents modes de collecte actuellement utilisés dans les institus de sondage, privés ou publics. Ce sera aussi le moment de présenter la théorie des sondage et l'impact de chaque type de sondage sur l'extrapolation qui peut être fait des résultats produits. Enfin, nous aborderons quelques notions d'extraction de données via internet.

Une fois lues, crées, produites, il faut encore **mettre en forme une stat** pour qu'elle soit diffusable et qu'elle est un impact sur le débat public. Nous verrons comment produire des tableaux de synthèse, des graphiques et des cartes. Il sera question de graphisme et de réseaux sociaux, d'autonomie de ces visuels.

# Premiers pas avec R

R est un langage de programmation et un logiciel libre destiné aux statistiques et à la science des données. R est également un logiciel libre d'utilisation, que vous pouvez installer gratuitement sur la plupart des ordinateurs actuels.

R se télécharge à partir du site web https://www.r-project.org/. Vous devez choisir votre système d'exploitation pour télécharger l'exécutable. Choisissez la version de base de R, contenant le moins de packages complémentaires, nous aborderons ces notions durant la formation.

En plus de R, je vous conseille d'installer le logiciel RStudio. C'est un environnement de développement intégré (IDE) libre également dédié à la programmation en R. Il rend l'usage de R bien plus aisé, car il intègre des fonctionnalités pour voir les données, l'aide sur les fonctions, la coloration syntaxique, etc.

Vous devez installer à la fois R et RStudio sur votre ordinateur, puis lancer uniquement RStudio. Ce logiciel est divisé en quatre fenêtres principales, chacune ayant un rôle spécifique.

![Interface de RStudio](images/RStudio.png "Capture d'écran")

La fenêtre de script : La première fenêtre, souvent située en haut à gauche, est celle du script. Cette zone permet de créer des fichiers de script (.R), de les exécuter en partie ou en totalité, et de sauvegarder le travail. L’éditeur de script supporte également des fonctionnalités telles que la coloration syntaxique, le balisage automatique et le repliement de code, ce qui facilite la lecture et la rédaction du code. Les scripts ne sont "que" des fichiers texte, et ne contiennent aucun résultat ou calcul.

La fenêtre de console : Juste en dessous de la fenêtre de script se trouve la console. C'est ici que le code R est exécuté, et où les résultats des commandes sont affichés. Il est possible d'y exécuter directement des commandes. Cette interaction directe avec l'environnement R est pratique pour tester des morceaux de code rapidement, vérifier les résultats des analyses et gérer les packages R.

:::note
Remarque : il est souvent plus pratique d'afficher la fenêtre de console en haut à droite. Cela se fait dans le menu `View -> Panes -> Console on Right`.
:::

La fenêtre d'environnement : En haut à droite, la fenêtre d'environnement montre une liste des objets R actuellement chargés, comme les vecteurs, les bases de données, et les fonctions. Cette fenêtre offre une vue d'ensemble et un accès rapide à l'ensemble des données avec lesquelles vous travaillez.

La fenêtre de fichiers, graphiques, packages et aide : En bas à droite, cette fenêtre permet de naviguer dans les fichiers du système, de visualiser les graphiques générés, de gérer les packages R et d'accéder à la documentation sur les fonctions et les packages R.


## Les packages R et le tidyverse

Le logiciel R est équipé d'une série de fonctions qui constituent la base de son fonctionnement. Pour répondre à des besoins spécifiques, il est nécessaire d'ajouter des packages. Ces derniers sont des collections de fonctions ciblées, conçues pour des domaines d'analyse particuliers. En tant que logiciel open-source, R permet à quiconque de développer et de proposer de nouveaux packages. Toutefois, tous les packages ne bénéficient pas de la même garantie de fiabilité. À cet égard, le Comprehensive R Archive Network (CRAN) joue un rôle essentiel en regroupant les packages et en s'efforçant de garantir leur qualité autant que possible. Je vous conseille donc de vous limiter aux packages accessibles directement via le CRAN, ou de faire preuve de prudence pour les autres packages.

Dans le cadre du cours, nous aurons essentiellement besoin d'un package : `tidyverse`. Le package `tidyverse` est une collection de packages devenus populaires en analyse de données. Il contient les packages `ggplot2` pour réaliser des graphiques, `dplyr` pour manipuler des bases de données, `tidyr` pour nettoyer des bases de données, `readr` pour importer, `purrr` pour automatiser certaines étapes, `stringr` pour manipuler des chaînes de caractères, `forcats` pour manipuler des données stockées sous forme de facteurs (vous pouvez retrouver la présentation de ces packages ici : https://www.tidyverse.org/packages/). Tous ces packages facilitent grandement l'écriture de code en R.

Sur votre ordinateur, dans RStudio, vous devez d'abord installer ce package `tidyverse`. Pour cela, vous pouvez créer un script R (bouton *New File* en haut à gauche) et y écrire la ligne suivante :

```r norun
install.packages("tidyverse") # une seule fois sur votre ordinateur
library(tidyverse) # à chaque ouverture de RStudio
```

La fonction `install.packages` viendra installer tous les fichiers nécessaires sur votre ordinateur. Vous avez pour cela besoin d'une connexion internet. La fonction `library` charge en mémoire le package durant votre session de programmation. Vous n'avez besoin d'installer le package qu'une seule fois, mais de charger le package à votre session.

Ici, rien n'a encore été exécuter dans votre logiciel R. Vous devez voir un script R comme un simple texte dans lequel sont écrites des lignes de programmation. Pour **exécuter** du code, il faut venir le placer dans la *Console* R (situé vraisembablement en bas à droite sur votre RStudio). Pour se faire, vous sélectionnez le code souhaité dans la fenêtre de script, et vous cliquez sur le bouton *Run* en haut à droite de la fenêtre de script. RStudio va alors copier coller le code sélectionné dans la console pour l'exécuter.

Vous pouvez tout à fait écrire et exécuter directement du code dans la console R. Mais alors, vous ne gardez aucune trace de ce que vous avez réalisé. Il est préférable de rédiger le code dans le script, puis de l'exécuter progressivement.

Remarquez ici qu'il est possible d'ajouter des commentaires dans votre code avec le symbole #. Automatiquement, la suite de la ligne est coloré en vert, et rien ne sera exécuter dans la console R. Cela permet de préciser le fonctionnement d'une ligne de code, ou de déjà indiquer certains résultats manuellement, pour vous même ou pour des camarades lisant le script après vous.

::: note
**Dans cet atelier, tout est déjà fait** : le tidyverse est chargé et les bases de données sont prêtes. Ces lignes ne sont pas exécutées ici, mais vous devrez les écrire dans vos propres scripts.
:::

## |> : le pipe

La commande "pipe" (`|>`), introduite par le package `magrittr`, est un opérateur qui simplifie la rédaction et la lecture du code en R. Il vous permet de passer le résultat d'une expression à la suivante, facilitant ainsi l'enchaînement d'étapes de modification de vos objets sans devoir emboîter toutes les fonctions. 

Le pipe prend le résultat de gauche et l'envoie dans la fonction de droite. Il se lit « **puis** ». Voici un exemple simple :

```r norun
db_nais |>                    # je prends la base des naissances,
  filter(DEPNAIS == 59) |>    # puis je garde le nord,
  count()                     # puis je compte les lignes
```

::: note
On passe à la ligne après chaque `|>` pour que le code reste lisible. Dans du code trouvé en ligne, vous verrez souvent `%>%` : c'est l'ancien pipe issu du package `magrittr`, qui fait la même chose dans presque tous les cas.
:::
