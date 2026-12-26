---
titre: Calculer par groupe
resume: Découper la base avec group_by() pour obtenir un résultat par modalité.
partie: Lire une base de données
---

# Principe du `group_by()`

::: usage
**`group_by()`** : préparer un découpage de la base selon les modalités d'une (ou plusieurs) variable(s) catégorielle(s), pour que le calcul suivant (`summarise` ou `count`) soit fait **dans chaque groupe**.

**Écriture :** `BDD |> group_by(VARIABLE) |> summarise(...)`
:::

Si nous ne mettons aucun calcul à faire après le `group_by()`, rien ne se passe. `group_by()` ne calcule rien : il **prépare** le découpage. C'est le verbe suivant qui calcule, dans chaque groupe.

```r
# Aucun calcul demandé : ne fait rien
db_nais |>
  group_by(SEXE)
```

::: piege
En statistique, on compare souvent deux groupes sur un ou plusieurs indicateurs. Ici, nous n'abordons pas la notion de significativité ("est-ce que cette différence est suffisamment grande pour être considérée comme sûre ?"), nous nous limitons au calcul et à la présentation de cette différence.
:::

# `group_by()` puis `summarise()`

Avec la fonction `summarise()`, on demande une synthèse, ici l'âge moyen des mères, et la fonction `group_by()` placée avant va générer cette synthèse pour chaque modalité de la variable de regroupement, ici le sexe de l'enfant. Vous pouvez deviner le nombre de lignes du résultat avant d'exécuter : autant de lignes que de modalités de la variable de regroupement.

```r
db_nais |>
  group_by(SEXE) |>
  summarise(NB = n(), AGE_MERE = mean(AGEMERE))
```

::: note
Ici, avant le calcul `AGE_MERE = mean(AGEMERE)`, on calcule le nombre de lignes avec `NB = n()`. C'est une pratique courante, pour interpréter les moyennes obtenues avec en tête la taille de chaque groupe.
:::

Ici, de manière attendue, l'âge moyen de la mère est **le même** pour les garçons et pour les filles. Qu'en est-il pour l'âge moyen de la mère selon l'origine du nom de famille attribué à l'enfant ?

# Enchaîner les calculs

Avec les verbes `filter()`, `group_by()`, `summarise()` et `count()`, vous pouvez déjà répondre à beaucoup de questions sur votre base de données.

::: usage
**L'ordre des verbes** suit presque toujours la même logique :

1. `filter()` — de qui parle-t-on ?
2. `group_by()` — comparé selon quoi ?
3. `summarise()` ou `count()` — quel calcul ?
:::

Ici, avec une syntaxe R, on calcule le nombre de naissances, puis l'âge moyen des pères et des mères par origine du nom de famille :

```r
# Selon l'origine du nom de famille de l'enfant
db_nais |>
  group_by(ORIGINOM) |>
  summarise(NB       = n(),
            AGE_MERE = mean(AGEMERE),
            AGE_PERE = mean(AGEPERE))
```

::: note
**Lecture :** `ORIGINOM` = 1 (nom du père) concerne l'immense majorité des naissances. Quand l'enfant porte le nom de sa mère (2), les parents sont en moyenne plus jeunes d'environ 1,5 an.
:::

En ajoutant une ligne, on peut sélectionner une partie de la base de données et ainsi voir s'il y a une spécificité pour une zone géographique ou pour une population. Ici, les parents non mariés :

```r
# Parents non mariés : âge moyen selon l'origine du nom de famille de l'enfant
db_nais |>
  filter(AMAR == "0000") |>
  group_by(ORIGINOM) |>
  summarise(NB       = n(),
            AGE_PERE = mean(AGEPERE),
            AGE_MERE = mean(AGEMERE))
```

::: note
Regardez la colonne `NB` à la ligne `ORIGINOM` = 2 : 45 615 des 46 789 enfants qui portent le seul nom de leur mère ont des parents non mariés. La base montre l'écart, elle ne dit pas d'où il vient.
:::

# Regrouper selon deux variables

Pour l'instant, le `group_by()` a été réalisé avec une seule variable de regroupement. Qu'en est-il si nous plaçons deux variables ? Par exemple, comptons le nombre de naissances selon l'origine du nom de famille et le lieu de naissance de la mère (variable `INDLNM`).

```r
db_nais |>
  group_by(ORIGINOM, INDLNM) |>
  count()
```

On obtient **une ligne par croisement** : 6 modalités × 4 modalités = 24 lignes. Ce tableau de sortie n'est pas très lisible, on doit regarder les deux colonnes de regroupement avant d'analyser la variable de comptage. Habituellement, on va *pivoter* le tableau, de sorte à avoir l'origine du nom de famille en ligne, le lieu de naissance de la mère en colonne, et le comptage des naissances en valeur dans le tableau. C'est le sujet de la leçon suivante, mais voici déjà un aperçu du résultat :

```r
db_nais |>
  group_by(ORIGINOM, INDLNM) |>
  count() |> 
  pivot_wider(names_from = 'INDLNM', values_from = 'n')
```


