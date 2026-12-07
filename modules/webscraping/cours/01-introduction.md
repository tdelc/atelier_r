---
titre: Qu'est-ce que le webscraping ?
resume: Transformer des pages web en tableaux de données : l'objectif, les données disponibles sur Internet, et comment l'atelier vous fait travailler sans connexion.
partie: Avant de scraper
---

# Le webscraping
format: slide

## Récupérer ce qui est affiché sur Internet

Le **webscraping** consiste à récupérer des informations accessibles sur Internet pour les transformer en **données exploitables**.

::: incremental
- Un programme **navigue** sur Internet, comme vous le feriez avec votre navigateur ;
- il **collecte** les informations affichées, et parfois remplit des formulaires ;
- il le fait **à grande échelle** : des centaines ou des milliers de pages, et autant de fois que nécessaire.
:::

---

## Ce que le webscraping ne remplace pas

Les données du web sont abondantes, mais il leur manque souvent l'essentiel : le **contexte**, le « pourquoi » des actions observées.

::: incremental
- Les traces laissées sur Internet ne disent pas les **motivations** des personnes ;
- elles ne disent presque rien de leur classe sociale, de leur genre, de leur situation ;
- le webscraping **complète** les autres méthodes (enquêtes, terrain), il ne s'y substitue pas.
:::

::: notes
Insister : on peut utiliser ces données seules, ou pour enrichir d'autres sources. Le cours apprend l'outil, et discute au passage de la pertinence de l'usage.
:::

---

## Une contrainte non négociable

::: centre
Les données ciblées doivent être **accessibles légalement**.
:::

Pas de piratage, pas de contournement : tout ce qu'on collecte est disponible ouvertement sur Internet, librement ou derrière une authentification à laquelle on a droit. Le cadre juridique fait l'objet de la leçon suivante.

# L'objectif : un tableau de données

On pourrait copier le contenu de milliers de pages et confier cette masse de texte à des programmes d'intelligence artificielle. Ce n'est **pas** ce que nous faisons ici : l'objectif est de garder le contrôle sur chaque étape, de l'extraction à la structuration.

Notre objectif est donc simple : produire **un ou plusieurs tableaux** à deux dimensions, où **chaque ligne** est une extraction issue d'Internet et **chaque colonne** une information sur cette extraction.

::: etape
Avant d'écrire la moindre ligne de code, répondez à cette question : **que représente une ligne de mon tableau ?** Un film ? Un billet de train pour un trajet donné ? Un article scientifique ? Un commentaire sur un réseau social ?
:::

::: piege
Si votre projet ne concerne qu'une **centaine** de données, faites-le **à la main** : parcourez le site et remplissez un tableur. Écrire un programme de webscraping est long ; il se justifie pour des extractions de grande ampleur (des milliers de lignes) ou répétées (tous les jours, toutes les semaines).
:::

# Les données sur Internet

Toute information visible sur Internet est potentiellement récupérable : texte, chiffres, images, son. Et certaines informations invisibles à l'écran sont tout aussi importantes.

| Type | Exemples | À retenir |
|---|---|---|
| **Données** | le nom d'un film, le prix d'un billet, les auteurs d'un article | Ne soyez pas trop économe : une information disponible aisément et liée à votre sujet, collectez-la |
| **Métadonnées** | la date et l'heure de l'extraction, l'adresse de la page | Indispensables : Internet change, et l'analyse a souvent lieu bien après la collecte |
| **Texte** | articles, publications, tableaux HTML | La grande majorité du web ; les nombres y sont d'abord du texte, à convertir ensuite |
| **Images, sons, vidéos** | photos, podcasts | On télécharge le fichier et on range son **nom** dans le tableau |

::: note
Un tableau HTML bien formé (balises `<table>`, `<tr>`, `<th>`, `<td>`) se collecte très facilement : nous le verrons avec Wikipédia. Un texte affiché sous forme d'**image** demande, lui, de la reconnaissance de caractères (OCR), un sujet que nous ne traitons pas.
:::

# Données archivées, éphémères, ou par API

| Accessibilité | Exemples | Conséquence pour la collecte |
|---|---|---|
| **Archivées** | recueils d'articles, actualités d'un office statistique | Stables : on peut collecter en plusieurs fois, et revenir chercher une information oubliée |
| **Éphémères** | actualité en temps réel, réseaux sociaux | Une extraction ne se refait pas : l'**heure de collecte** devient cruciale, et le programme doit être prêt avant |
| **Par API** | Insee (API Melodi), SNCF, Google | Un accès prévu pour les programmes : rapide et fiable, avec ses règles, ses limites et parfois un tarif |

::: usage
**Avant tout projet**, cherchez s'il existe une **API**. Si elle couvre vos besoins, utilisez-la : c'est plus simple pour vous et plus léger pour le site. Sinon, ou si elle n'en couvre qu'une partie, le webscraping devient nécessaire.
:::

# Dans cet atelier : des copies des pages

Le cours s'appuie sur deux sites : les **actualités de Statbel**, l'office belge de statistique, et les **articles de Wikipédia** sur six pays européens.

L'atelier, lui, n'a **pas accès à Internet**. Les pages utilisées dans le cours ont donc été **copiées** le 7 décembre 2026, et `read_html()` lit ces copies quand vous lui donnez leur adresse. Le code est exactement celui que vous écrirez dans RStudio.

```r
pages_disponibles()
```

::: note
`pages_disponibles()` n'existe que dans l'atelier : elle liste les adresses dont une copie est disponible. Dans RStudio, `read_html()` lit la page en direct, et la page aura changé depuis la copie : les titres et les dates ne seront plus les mêmes, mais le code fonctionnera de la même façon, tant que le site ne change pas sa structure.
:::

# Les outils : R, RStudio et deux paquets

Sur votre ordinateur, il faut installer **R** puis **RStudio**, et lancer RStudio. Deux paquets suffisent pour tout le cours :

- **tidyverse**, une collection de paquets d'analyse de données (dplyr, tidyr, readr, purrr, stringr…) ;
- **rvest**, qui lit le code source d'une page web et permet d'y localiser et d'en extraire les informations.

```r norun
install.packages("tidyverse")   # une seule fois par ordinateur
install.packages("rvest")

library(tidyverse)              # à chaque nouvelle session
library(rvest)
```

::: note
**Dans l'atelier, tout est déjà chargé.** Ces lignes ne sont pas exécutées ici, mais elles ouvriront tous vos scripts dans RStudio. Derrière un proxy d'entreprise, une ligne de plus est nécessaire : `Sys.setenv(https_proxy = "http://login:mdp@proxy:port")`.
:::

::: piege
Au chargement, des messages en rouge apparaissent souvent (conflits de noms entre paquets). Rouge ne veut pas dire erreur : **lisez** le message avant de vous inquiéter.
:::
