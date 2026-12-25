---
titre: Filtrer et sélectionner
resume: Garder certaines lignes avec filter(), certaines colonnes avec select().
partie: Lire une statistique
---

# filter() : garder certaines lignes

::: usage
**À quoi ça sert ?** Réduire le nombre de **lignes** selon une ou plusieurs conditions, pour travailler sur une sous-population. Ici, la "population" est une série d'indicateurs. Le filtre est obligatoire pour ne pas traiter ensemble des taux et des milliers de personnes, selon des sous-groupes différents.

**Écriture :** `BDD |> filter(condition)`
:::

```r
# Les indicateurs de pauvreté d'Eurostat
bdd_poverty <- get_eurostat("ilc_peps01n")
head(bdd_poverty)
```

# Les opérateurs d'une condition

| Opérateur | Sens | Exemple |
|---|---|---|
| `==` | égal à | `geo == "FR"` |
| `!=` | différent de | `geo != "BE"` |
| `>`, `>=`, `<`, `<=` | comparaisons | `values > 35` |
| `&` | ET (les deux conditions) | `geo == "FR" & values > 35` |
| `\|` | OU (au moins une condition) | `geo == "FR" \| geo == "BE"` |
| `%in%` | fait partie de la liste | `geo %in% c("FR", "BE")` |
| `is.na()` | valeur manquante | `is.na(values)` |
| `!` | contraire de | `!is.na(values)` |

```r
# Les indicateurs pour la France
bdd_poverty |> filter(geo == "FR")

# Pour avoir le compte (nombre de lignes)
bdd_poverty |> filter(geo == "FR") |> count()
```

::: note
**Lecture :** sur 133.412 lignes, 3.481 lignes (indicateurs de pauvreté) concernent la France.
:::

# Plusieurs conditions

```r
# Les indicateurs de pauvreté des femmes en France
bdd_poverty |> filter(geo == "FR" & sex == "F")

# Même chose en enchaînant deux filtres
bdd_poverty |> filter(geo == "FR") |> filter(sex == "F") |> count()
  
# Il est possible de revenir à la ligne pour enchaîner les commandes
bdd_poverty |>
  filter(geo == "FR") |>
  filter(sex == "F") |>
  count()
```

::: piege
`=` sert à nommer un argument ; `==` sert à **tester** une égalité. Dans `filter()`, c'est toujours `==`. Et le texte s'écrit entre guillemets, **exactement** comme dans la base : `"FR"`, pas `"fr"`.
:::

# Filtrer sur une date

Une colonne de type `<date>` se compare à une date écrite entre guillemets, au format année-mois-jour, transformée avec `as.Date()`.

```r
# Les indicateurs de pauvreté des femmes en France entre 2020 et 2026
bdd_poverty |>
  filter(geo == "FR",
         sex == "F",
         TIME_PERIOD >= as.Date("2020-01-01"),
         TIME_PERIOD <= as.Date("2026-01-01"))
```

::: note
Dans `filter()`, une **virgule** entre deux conditions équivaut à `&`.
:::

# %in% : une liste de valeurs

```r
# Les indicateurs de cinq pays de l'Europe de l'Ouest
bdd_poverty |> filter(geo %in% c("FR", "BE", "DE", "NL", "ES"))
```

::: usage
`%in%` teste si une valeur fait partie d'une liste créée avec `c()` : beaucoup plus court qu'une suite de `|`.
:::

# is.na() : les valeurs manquantes

```r
# Les indicateurs de pauvreté manquants (il n'y en a pas ici)
bdd_poverty |> filter(is.na(values))
```

::: piege
On n'écrit jamais `values == NA` : le résultat est toujours `NA`, et `filter()` ne garde aucune ligne. Pour tester une valeur manquante, c'est `is.na()`.
:::

# select() : garder certaines colonnes

Une fois les filtres appliqués, plusieurs colonnes n'ont plus aucun intérêt (elles comportent toutes la même valeur). Il est possible de restreindre la base de données aux seules colonnes utiles avec le verbe `select()`. 

```r
# Le taux de pauvreté des femmes en France depuis 2015
bdd_poverty |>
  filter(geo == "FR",
         sex == "F",
         age == "TOTAL",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,age,values)
```

::: note
**À retenir :** `filter()` agit sur les **lignes**, `select()` agit sur les **colonnes**.
:::

# Obtenir des données exploitables

Dans cette base de données, la définition de la variable `values` dépend des modalités de toutes les autres variables. Ainsi, si la variable `geo` vaut `'FR'`, les indicateurs porteront sur la France, si la variable `unit` vaut `PC`, il s'agira de pourcentages, etc.

Par exemple, voici le code pour obtenir le taux de pauvreté des femmes en France en 2020 :

```r
# Le taux de pauvreté des femmes en France en 2020
bdd_poverty |>
  filter(geo == "FR",
         age == "TOTAL",
         sex == "F",
         unit == "PC",
         TIME_PERIOD == as.Date("2020-01-01")) |> 
  select(values)
```

Avec un seul chiffre, il est difficile de tirer des conclusions. Relâchons la contrainte temporelle pour obtenir plusieurs années de mesures :

```r
# Le taux de pauvreté des femmes en France depuis 2015
bdd_poverty |>
  filter(geo == "FR",
         age == "TOTAL",
         sex == "F",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,values)
```

Ici, les données laissent entendre que la pauvreté féminine a légèrement augmenté au fil du temps. Mais il nous manque un point de comparaison : le total de la population, ou juste les hommes.

# Obtenir trop de données exploitables

Voici le code pour obtenir le taux de pauvreté des femmes, des hommes et du total, par année, en France :

```r
# Le taux de pauvreté en France depuis 2015
bdd_poverty |>
  filter(geo == "FR",
         age == "TOTAL",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,sex,values)
```

Nous obtenons bien plus de modalités de sexe, mais le tableau est beaucoup trop long (33 lignes) et n'est pas exploitable. Il faut le pivoter pour le rendre lisible.

C'est le sujet de la prochaine leçon.