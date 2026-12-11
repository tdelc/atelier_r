---
titre: Qu'est-ce que le webscraping ?
resume: Plan de la formation, objectifs du webscraping, aspects de recherche et juridique.
partie: Avant de scraper
---

# Le webscraping
format: slide

::: centre
Introduction au webscraping
:::

---

## Le plan de la formation

::: incremental
0. **Introduction.** Ce qu'est le webscraping, le lien avec la recherche, les aspects techniques et légaux
1. **Une page statique.** Découvrir le webscraping avec l'extraction d'un site web statique
2. **Une page dynamique.** Vers les cas plus complexes où les données ne sont pas accessibles directement
3. **Un page protégée.** Le cas le plus complexe où les protections du site web s'accumulent
:::

---

## Retours d'expérience

Entre chaque partie, un retour d'expérience avec un cas concret :
::: incremental
1. **Le critère de Pareto.** Analyse lexicométrique du choix d'un mot dans un corpus d'articles scientifiques
2. **Les prix des billets SNCF.** Évolution des tarifs des trains sur la période de Noël
3. **Les mots des chaînes d’info.** Analyse lexicométrique des thématiques des chaînes d'information en continu
:::

---

## Objectifs

Deux objectifs à la formation 

::: incremental
1. **Découvrir** le webscraping, comprendre son principe
2. **Réaliser** votre premier programme de webscraping
:::

---

## Définition du webscraping

Le **webscraping** consiste à récupérer des informations accessibles sur Internet pour les transformer en **données exploitables**.

::: incremental
- Un programme **navigue** sur Internet, et **collecte** les informations affichées ;
- il **structure** les informations dans un format exploitable ensuite pour l'analyse ;
- il le fait **à grande échelle** : des centaines ou des milliers de pages, et autant de fois que nécessaire.
:::

---

## Le lien avec la recherche universitaire

::: incremental
- Les données du web sont abondantes, mais il leur manque souvent l'essentiel : le **contexte**, le « pourquoi » des actions observées.
- Les données du web sont biaisés : tout n'est pas sur Internet ("Twitter n'est pas représentatif du peuple français")
- Le webscraping **complète** les autres méthodes (enquêtes, terrain), il ne s'y substitue pas.
:::

---

## Une contrainte non négociable

::: centre
Les données ciblées doivent être **accessibles légalement**.
:::

Pas de piratage, pas de contournement : tout ce qu'on collecte est disponible ouvertement sur Internet, librement ou derrière une authentification à laquelle on a droit.

---

## Quoi faire avec les données collectées ?

::: incremental
- On pourrait copier le contenu de milliers de pages et confier cette masse de texte à des programmes d'intelligence artificielle. 
- Ce n'est **pas** ce que nous faisons ici : l'objectif est de garder le contrôle sur chaque étape, de l'extraction à la structuration.
- L'intelligence artificielle peut aider à l'écrire du code, mais faites l'extraction vous-même
:::

---

## La production de tableaux de données

Notre objectif est donc simple : produire **un ou plusieurs tableaux** à deux dimensions, où **chaque ligne** est une extraction issue d'Internet et **chaque colonne** une information sur cette extraction.

::: etape
Avant d'écrire la moindre ligne de code, répondez à cette question : **que représente une ligne de mon tableau ?** Un film ? Un billet de train pour un trajet donné ? Un article scientifique ? Un commentaire sur un réseau social ?
:::

---

## L'envergure de votre récupération

::: incremental
- Si votre projet ne concerne qu'une **centaine** de données, faites-le **à la main** : parcourez le site et remplissez un tableur. 
- Écrire un programme de webscraping est long ; il se justifie pour des extractions de grande ampleur (des milliers de lignes) ou répétées (tous les jours, toutes les semaines).
:::

---

## Origine des données

Selon la provenance de la données, et son mécanisme de création.

| Type | Exemples | À retenir |
|---|---|---|
| **Données** | le nom d'un film, le prix d'un billet, les auteurs d'un article | Ne soyez pas trop économe : une information disponible aisément et liée à votre sujet, collectez-la |
| **Métadonnées** | la date et l'heure de l'extraction, l'adresse de la page | Indispensables : Internet change, et l'analyse a souvent lieu bien après la collecte |
| **Texte** | articles, publications, tableaux HTML | La grande majorité du web ; les nombres y sont d'abord du texte, à convertir ensuite |
| **Images, sons, vidéos** | photos, podcasts | On télécharge le fichier et on range son **nom** dans le tableau |
---

## Format des données

Toute information visible sur Internet est potentiellement récupérable : texte, chiffres, images, son. Et certaines informations invisibles à l'écran sont tout aussi importantes.

| Type | Exemples | À retenir |
|---|---|---|
| **Données** | le nom d'un film, le prix d'un billet, les auteurs d'un article | Ne soyez pas trop économe : une information disponible aisément et liée à votre sujet, collectez-la |
| **Métadonnées** | la date et l'heure de l'extraction, l'adresse de la page | Indispensables : Internet change, et l'analyse a souvent lieu bien après la collecte |
| **Texte** | articles, publications, tableaux HTML | La grande majorité du web ; les nombres y sont d'abord du texte, à convertir ensuite |
| **Images, sons, vidéos** | photos, podcasts | On télécharge le fichier et on range son **nom** dans le tableau |

---

## Accessibilité des données

| Accessibilité | Exemples | Conséquence pour la collecte |
|---|---|---|
| **Archivées** | recueils d'articles, actualités d'un office statistique | Stables : on peut collecter en plusieurs fois, et revenir chercher une information oubliée |
| **Éphémères** | actualité en temps réel, réseaux sociaux | Une extraction ne se refait pas : l'**heure de collecte** devient cruciale, et le programme doit être prêt avant |
| **Par API** | Insee (API Melodi), SNCF, Google | Un accès prévu pour les programmes : rapide et fiable, avec ses règles, ses limites et parfois un tarif |

::: usage
**Avant tout projet**, cherchez s'il existe une **API**. Si elle couvre vos besoins, utilisez-la : c'est plus simple pour vous et plus léger pour le site. Sinon, ou si elle n'en couvre qu'une partie, le webscraping devient nécessaire.
:::

---

### Le cadre juridique et les bonnes pratiques

Avant de se lancer dans le webscraping, il est important de définir ce que nous avons le droit de faire, et les bonnes pratiques en terme de webscraping.

::: note
Le point est fait sur le droit français et européen, sans être juriste. Le cadre a beaucoup évolué ces dernières années.
:::

---

## Quatre limites possibles

::: incremental
- **Le droit d'auteur** : extraire et reproduire un contenu sont, par principe, des droits exclusifs de son titulaire.
- **Le droit des bases de données** (directive 96/9/CE) : il protège le producteur contre l'extraction d'une partie substantielle de sa base, même si elle n'est pas originale.
- **Les conditions générales d'utilisation** : si elles interdisent le webscraping, les enfreindre est une rupture de contrat.
- **Le fichier robots.txt** : une simple instruction aux robots, sans valeur légale propre, mais qui renforce une interdiction des CGU.
:::

---

## L'exception pour la recherche

La directive (UE) 2019/790 crée une exception obligatoire de **fouille de textes et de données** (TDM). Son **article 3** vise la recherche scientifique.

::: incremental
- Pensée pour l'entraînement de l'intelligence artificielle, elle vaut pour **tout projet de recherche** qui extrait des données ;
- l'**article 7** rend « non exécutoire » toute clause contractuelle contraire ;
- pour un organisme de recherche, les quatre limites précédentes sont donc **neutralisées**…
- … à condition que l'**accès** au contenu soit **licite** : avoir le droit de le voir, sans contourner de protection technique.
:::

---

## Le texte de l'article 3

![Article 3 de la directive (UE) 2019/790](images/directive_article3.png "Directive (UE) 2019/790 sur le droit d'auteur et les droits voisins dans le marché unique numérique, article 3")

---

## Les données personnelles : le RGPD s'applique

::: piege
**Une idée fausse très répandue** : les données personnelles visibles sur un site public (réseau social, forum) ne seraient plus protégées. C'est **inexact**.
:::

::: incremental
- Le RGPD s'applique à toute information relative à une personne physique identifiée ou identifiable. Le webscraping est un **traitement** de ces données.
- Celui qui collecte en devient **responsable** et doit respecter toutes les obligations du règlement, en particulier la **minimisation** (ne collecter que le nécessaire) et la protection des données. 
- L'autorité de protection des données peut sanctionner un manquement, même dans le cadre d'une recherche.
:::

---

## Pour résume sur le droit

::: centre
Pour la recherche scientifique, le webscraping est en principe autorisé et même encouragé par le droit européen, dès lors que l'accès initial est licite. 

Mais cette autorisation n'est pas une immunité : les exigences du RGPD s'ajoutent, elles ne disparaissent pas.
:::

---

## Les bonnes pratiques

::: incremental
1. **Ménager les serveurs.** Espacez vos requêtes (une pause entre deux pages), préférez les heures creuses, et utilisez l'API quand elle existe.
2. **Gérer les données avec éthique.** Évitez de collecter des données personnelles sans consentement, anonymisez ce qui pourrait identifier une personne. Le plus souvent, diffusez vos **résultats** et gardez pour vous les données collectées.
3. **Créditer les sources.** Citez les sites dont viennent vos données.
:::

---

## Les outils : R, RStudio et deux paquets

Sur votre ordinateur, il faut installer **R** et **RStudio**, et lancer RStudio. Deux paquets suffisent pour tout le cours :

- **tidyverse**, une collection de paquets d'analyse de données ;
- **rvest**, qui lit le code source d'une page web et permet d'en extraire les informations.

Sur votre ordinateur, vous devez installer les packages une fois (avec `install.packages`) puis charger les packages à chaque session (avec `library`).

::: note
 Derrière un proxy d'entreprise, une ligne de plus est nécessaire : `Sys.setenv(https_proxy = "http://login:mdp@proxy:port")`.
:::

---

## Concernant cet atelier interactif

Vous pouvez également suivre la formation et vous exercer directement à partir de cet atelier interactif. **Dans l'atelier, tout est déjà chargé, données et packages.**

https://tdelc-atelier-dev.share.connect.posit.cloud/

::: piege
L'atelier, lui, n'a **pas accès à Internet**. Les pages utilisées dans le cours ont donc été **copiées** le 7 décembre 2026, et `read_html()` lit ces copies quand vous lui donnez leur adresse. Le code est exactement celui que vous écrirez dans RStudio.
:::


