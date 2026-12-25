---
titre: Importer une statistique avec Eurostat
resume: Statistiques officielles, importer des statistiques
partie: Lire une statistique
---

# Des données prêtes à l'emploi

Eurostat, l'office statistique de l'Union européenne, met à disposition des milliers de tableaux : pauvreté, chômage, PIB, démographie, environnement… Le paquet **eurostat** permet de les chercher et de les télécharger directement depuis R.

```r norun
install.packages("eurostat")   # une seule fois
library(eurostat)
library(tidyverse)
```

Cette leçon propose un travail complet réalisé sur la base des indicateurs publiés par Eurostat. La même méthodologie serait réplicable pour des données de l'INSEE (à travers l'API Melodi) ou après l'import d'un fichier d'indicateurs.

# Une question pour piloter l'exploration

On va ici s'intéresser à la pauvreté monétaire et non monétaire, et se demander comment celle-ci a évolué au cours du temps, pour en arriver à la question centrale :

::: centre
La pauvreté des femmes a-t-elle diminué au fil des années en France et en Europe ?
:::

# Trouver les données

Eurostat permet de télécharger facilement la liste des "produits statistiques" à partir d'un mot-clé. Nous allons donc ici chercher les indicateurs liés à la pauvreté.

```r
search_poverty <- search_eurostat("poverty")
head(search_poverty)
```

::: usage
`search_eurostat("mot-clé")` renvoie la liste des tableaux dont le titre contient le mot-clé (en anglais), avec leur **code**. Ici, un tableau peut nous intéresser : *People at risk of poverty or social exclusion by age and sex*, code `ilc_peps01n`.
:::

```r
bdd_poverty <- get_eurostat("ilc_peps01n")
head(bdd_poverty)
```

Vous disposez à présent d'une base de données contenant des indicateurs de pauvreté pour toute l'Union européenne et quelques pays voisins.

# Comprendre les données : chaque ligne

Eurostat fournit des bases de données d'indicateurs. C'est-à-dire que chaque ligne est un indicateur pour une date, une zone géographique, une sous-population et une unité données.

```r
head(bdd_poverty)
```

Ici, les quatre premières lignes de la base de données indiquent le taux de pauvreté en pourcentage (car `unit = 'PC'`) des femmes (car `sex = 'F'`) de tous les âges (car `age = 'TOTAL'`) en Albanie (car `geo = 'AL'`) pour des années entre 2017 et 2020.

::: piege
Aucune moyenne ne doit être calculée ici à partir du tableau, car il s'agit d'indicateurs déjà calculés.
:::

`label_eurostat()` remplace les codes (`PC`, `TOTAL`…) par leurs libellés et simplifie la lecture.

```r
bdd_poverty_FR <- label_eurostat(bdd_poverty, lang = "fr")
head(bdd_poverty_FR)
```

::: usage
Souvent, on garde les **codes** pour filtrer (ils sont stables et courts), et on applique les **libellés** pour s'y retrouver et, à la fin du processus, pour la création des tableaux.
:::

# Comprendre les données : chaque colonne

Pour savoir ce qu'il y a dans une base de données, le plus simple est de réaliser une synthèse de chaque colonne.

Habituellement, on utilise la commande `table()` sur chaque variable catégorielle, pour connaître la liste des modalités. Et on utilise la commande `summary()` sur une variable numérique pour connaître la distribution de la variable.

```r
table(bdd_poverty$freq) # toujours la même valeur : annuelle
table(bdd_poverty$unit) # plusieurs unités : il faudra en choisir une
table(bdd_poverty$age)  # des tranches d'âge, et un total (TOTAL)
table(bdd_poverty$sex)  # F, M et un total (T)
table(bdd_poverty$geo)  # un code par pays
table(bdd_poverty$TIME_PERIOD) # une date au 1er janvier par année
summary(bdd_poverty$values) # la valeur, dont l'unité dépend de unit
```

Au besoin, on peut le faire sur l'objet qui a été traduit avec les libellés en français.

```r
table(bdd_poverty_FR$freq)
table(bdd_poverty_FR$unit)
table(bdd_poverty_FR$age)
table(bdd_poverty_FR$sex)
table(bdd_poverty_FR$geo)
table(bdd_poverty_FR$TIME_PERIOD)
```

Voilà, on a une meilleure vue sur les données disponibles dans la base de données. L'étape suivante sera de filtrer ce dont on a besoin.

# Filtrer les données

Les bases de données d'indicateurs (comme celles d'Eurostat) sont très longues et, bien souvent, seule une partie des données nous intéresse. Nous allons donc **filtrer** sur les seules données nécessaires pour notre question.

C'est le sujet de la prochaine leçon.
