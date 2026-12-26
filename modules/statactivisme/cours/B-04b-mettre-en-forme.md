---
titre: Trier et pivoter
resume: Passer des modalités en colonnes avec pivot_wider(), trier avec arrange(), dédoublonner avec distinct().
partie: Lire une base de données
---

# Le problème : un tableau trop long

Après un `group_by()` sur deux variables, on obtient une ligne par croisement. Difficile à lire !

```r
# 1 ligne par croisement ORIGINOM × INDLNM
db_nais |>
  group_by(ORIGINOM, INDLNM) |>
  count()
```

# pivot_wider() : passer une variable en colonnes

::: usage
**À quoi ça sert ?** Rendre lisible un tableau croisé : les modalités d'une des deux variables passent **en colonnes**.

**Écriture :** `pivot_wider(names_from = COLONNE_A_PIVOTER, values_from = VALEURS_CENTRALES)`
:::

```r
# 1 ligne par ORIGINOM, 1 colonne par INDLNM
db_nais |>
  group_by(ORIGINOM, INDLNM) |>
  count() |>
  pivot_wider(names_from = INDLNM, values_from = n)
```

::: note
- Le tableau doit contenir **trois colonnes** : celle qui reste en lignes, celle qui passe en colonnes, et celle des valeurs.
- Pour choisir la colonne à pivoter, prenez celle qui a **le moins de modalités**.
- Après un `count()`, la colonne des valeurs s'appelle `n`.
:::

# names_prefix : des noms de colonnes lisibles

```r
db_nais |>
  group_by(SEXE, ORIGINOM) |>
  summarise(AGE_MERE = mean(AGEMERE)) |>
  pivot_wider(names_from = SEXE,
              values_from = AGE_MERE,
              names_prefix = "SEXE_")
```

::: usage
`names_prefix = "SEXE_"` ajoute un préfixe aux nouveaux noms de colonnes : `SEXE_1`, `SEXE_2` au lieu de `1`, `2` (des noms qui commencent par un chiffre sont pénibles à manipuler).
:::

# arrange() et desc() : trier les lignes

::: usage
**Écriture :** `BDD |> arrange(COLONNE)` (croissant) ou `BDD |> arrange(desc(COLONNE))` (décroissant)
:::

```r
# Les départements avec le plus de naissances
db_nais |>
  count(DEPNAIS) |>
  arrange(desc(n))
```

::: note
`count(DEPNAIS)` est un raccourci pour `group_by(DEPNAIS) |> count()`.
:::

# Tout combiner : où transmet-on le nom de la mère ?

« Nombre de naissances par département et par origine du nom, avec une colonne par origine. Dans quel département le nom de la mère est-il le plus transmis seul ? »

```r
db_nais |>
  group_by(DEPNAIS, ORIGINOM) |>
  count() |>
  pivot_wider(names_from = ORIGINOM, names_prefix = "NOM_", values_from = n) |>
  arrange(desc(NOM_2))
```

::: piege
Ce tableau répond à « quel département a le **plus d'enfants** qui portent le seul nom de leur mère ». Le Nord (`59`) et Paris (`75`) arrivent 5e et 6e… parce que ce sont les départements qui ont le plus de naissances tout court ! Pour savoir où ce nom est **le plus transmis**, il faut le rapporter au total des naissances du département.
:::

# Pour aller plus loin : la part plutôt que le nombre

On remplace le **nombre** par une **part** : la proportion des enfants qui portent le seul nom de leur mère, dans chaque département.

```r
db_nais |>
  filter(!is.na(ORIGINOM)) |>
  group_by(DEPNAIS) |>
  summarise(NB_NAISSANCES = n(),
            PART_NOM_MERE = mean(ORIGINOM == 2)) |>
  arrange(desc(PART_NOM_MERE))
```

::: note
`mean(ORIGINOM == 2)` : la condition donne `TRUE` / `FALSE` pour chaque naissance, et la moyenne en donne la proportion. Le classement change : Paris passe de la 6e à la 75e place. Comparer des **effectifs** ou des **proportions** ne répond pas à la même question.
:::

::: piege
Quatre départements d'outre-mer sont en tête : la Guadeloupe (`971`), la Guyane (`973`), la Martinique (`972`) et La Réunion (`974`). La base ne dit pas pourquoi. Avant de publier un classement comme celui-ci, demandez-vous ce que le public va en conclure à votre place.
:::

# distinct() : supprimer les doublons

```r
db_nais |>
  select(SEXE, NBENF) |>
  distinct()
```

::: usage
`distinct()` ne garde que les **lignes uniques**. Souvent utilisé après un `select()` pour voir les combinaisons de valeurs qui existent.
:::
