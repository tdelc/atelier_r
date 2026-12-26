---
titre: Pivoter un tableau
resume: pivot_wider() pour mettre une variable en colonnes, select() pour ordonner les colonnes.
partie: Lire une statistique
---

# Le problème : un tableau trop long

Dans la précédente leçon, nous avons obtenu un tableau trop long sur le taux de pauvreté en France par sexe.

```r
bdd_poverty <- get_eurostat("ilc_peps01n")

# Le taux de pauvreté en France depuis 2015
bdd_poverty |>
  filter(geo == "FR",
         age == "TOTAL",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,sex,values)
```

Il y a ici une ligne par sexe × année : il est impossible de comparer les années et/ou les sexes directement. Jamais un tableau n'est diffusé ainsi dans la presse. Il subit au préalable un pivot pour mettre en forme les données.

# pivot_wider() : une variable en colonnes

::: usage
**Écriture :** `pivot_wider(names_from = COLONNE_A_PIVOTER, values_from = VALEURS_CENTRALES)`
:::

```r
# Le taux de pauvreté en France depuis 2015
bdd_poverty |>
  filter(geo == "FR",
         age == "TOTAL",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,sex,values) |> 
  pivot_wider(names_from = sex, values_from = values)
```

::: usage
- Pour pouvoir pivoter, le tableau doit contenir **trois colonnes** : celle qui reste en lignes, celle qui passe en colonnes, et celle des valeurs.
- Pour choisir la colonne à pivoter, prenez celle qui a **le moins de modalités**, ou celle qui a le plus de sens pour vous.
:::

::: usage
**À vous !** Modifiez ce premier pivot dans Découverte pour mettre les années en colonnes et le sexe en lignes. Lequel des deux tableaux est le plus facile à lire ?
:::

Ici, par coup de chance, les trois modalités de la variable `sex` s'ordonnent proprement et nous n'avons pas besoin de réordonner les colonnes. Néanmoins, c'est rarement le cas, et le verbe `select()` permet autant de sélectionner les colonnes que de les ordonner. La fonction `print()` permet ensuite d'afficher tout le tableau.

```r
# Le taux de pauvreté en France depuis 2015
bdd_poverty |>
  filter(geo == "FR",
         age == "TOTAL",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,sex,values) |> 
  pivot_wider(names_from = sex, values_from = values) |> 
  select(TIME_PERIOD,F,M,T) |> 
  print(n = 15)
```

::: piege
Attention, si un croisement n'existe pas dans la base de données, le pivot va créer une case vide, avec un `NA`. Cela est logique car il n'y a pas d'indicateur disponible. Selon les situations, vous pourriez vouloir remplacer ces `NA` par des valeurs. Il faut alors utiliser l'argument **`values_fill = 0`** dans la fonction `pivot_wider()` et choisir la valeur pertinente à la place.
:::
