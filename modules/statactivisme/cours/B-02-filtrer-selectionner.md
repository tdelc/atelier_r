---
titre: Filtrer et sélectionner
resume: Garder certaines lignes avec filter(), certaines colonnes avec select().
partie: Lire une base de données
---

# filter() : garder certaines lignes

Un **verbe** du tidyverse prend un tableau en entrée et renvoie un tableau en sortie. C'est ce qui permet de les enchaîner avec `|>`.

::: usage
**À quoi ça sert ?** Réduire le nombre de **lignes** selon une ou plusieurs conditions, pour travailler sur une sous-population.

**Écriture :** `BDD |> filter(condition)`
:::

```r
# Naissances dans le Nord
db_nais |> filter(DEPNAIS == "59")
```

On passe de 742 052 à 32 220 lignes : ce sont les naissances du Nord.

# Trouver comment filtrer

Ici, la variable DEPNAIS est facile à comprendre ("Département de naissance") et la modalité ("59") fait directement référence au département. Ce n'est pas toujours le cas. Pour notre question principale, sur l'origine du nom de famille, la variable s'appelle `ORIGINOM` et possède cinq modalités d'après le dictionnaire des variables :

![Dictionnaire des données, variable ORIGINOM](images/bdd_nais_dico_origine.png "Nomenclature de la variable ORIGINOM"){width=80%}

Si vous ne retrouvez pas le dictionnaire des variables, et que vous souhaitez connaître le contenu d'une variable, vous pouvez utiliser la commande `count()` pour connaître la liste des modalités d'une variable, avec le nombre de lignes pour chacune.

```r
# Naissances selon l'origine du nom de famille
db_nais |> count(ORIGINOM)
```

Ici, on retrouve les 5 modalités, et le fait que certaines lignes ne sont pas renseignées. Nous travaillerons sur les comptages dans la leçon suivante ; ici, nous pouvons simplement nous servir de l'information du dictionnaire des variables pour sélectionner les naissances dont l'origine du nom de famille provient de la mère :

```r
# Naissances dont l'origine du nom de famille provient de la mère
db_nais |> filter(ORIGINOM == 2)
```

# Les opérateurs d'une condition

| Opérateur | Sens | Exemple |
|---|---|---|
| `==` | égal à | `DEPNAIS == "59"` |
| `!=` | différent de | `AMAR != "0000"` (parents mariés) |
| `>`, `>=`, `<`, `<=` | comparaisons | `AGEPERE >= 46` |
| `&` | ET (les deux conditions) | `DEPNAIS == "59" & SEXE == 1` |
| `\|` | OU (au moins une condition) | `DEPNAIS == "59" \| DEPNAIS == "62"` |
| `%in%` | fait partie de la liste | `DEPNAIS %in% c("59", "62")` |
| `is.na()` | valeur manquante | `is.na(ORIGINOM)` |
| `!` | contraire de | `!is.na(ORIGINOM)` |

```r
# Naissances de parents mariés
db_nais |> filter(AMAR != "0000")
```

::: piege
`=` sert à nommer ou à régler un argument ; `==` sert à **tester** une égalité. Dans `filter()`, c'est toujours `==`.
:::

# Plusieurs conditions

```r
# Enfants de parents mariés qui portent le seul nom de leur mère
db_nais |> filter(AMAR != "0000" & ORIGINOM == 2)
```

On obtient le même résultat en enchaînant deux filtres :

```r
db_nais |>
  filter(AMAR != "0000") |>
  filter(ORIGINOM == 2)
```

Il reste 1 174 lignes, sur plus de 270 000 naissances de parents mariés.

::: note
`ORIGINOM` est un nombre : pas de guillemets. `AMAR` est du texte : guillemets obligatoires. En cas de doute, `glimpse()` donne le type de chaque colonne.
:::

# %in% : une liste de valeurs

```r
# La mère transmet son nom : seul (2), en second (3) ou en premier (4)
db_nais |> filter(ORIGINOM %in% c(2, 3, 4))
```

::: usage
`%in%` teste si une valeur fait partie d'une liste créée avec `c()`. C'est beaucoup plus court qu'une suite de `|` :
`ORIGINOM == 2 | ORIGINOM == 3 | ORIGINOM == 4`

Avec du texte, on garde les guillemets : `DEPNAIS %in% c("59", "62", "02", "60", "80")` pour les Hauts-de-France.
:::

::: note
Avec `ORIGINOM == 2`, on garde 46 789 enfants. Avec `ORIGINOM %in% c(2, 3, 4)`, on en garde 142 368. Les deux filtres parlent pourtant de mères qui transmettent leur nom. Écrire un filtre, c'est déjà choisir une définition.
:::

# is.na() : les valeurs manquantes

```r
# Origine du nom de famille inconnue
db_nais |> filter(is.na(ORIGINOM))
```

761 naissances n'ont pas d'origine du nom : ce sont les naissances enregistrées par **jugement déclaratif**, pour lesquelles l'INSEE ne dispose pas de l'information.

```r
# Le contraire : origine connue
db_nais |> filter(!is.na(ORIGINOM)) |> count()
```

::: piege
On n'écrit jamais `ORIGINOM == NA` : le résultat est toujours `NA`, et `filter()` ne garde aucune ligne. Pour tester une valeur manquante, c'est `is.na()`.
:::

# select() : garder certaines colonnes

::: usage
**À quoi ça sert ?** Choisir les **colonnes** à conserver.

**Écriture :** `BDD |> select(COL1, COL2, ...)`
:::

```r
# Une petite base pour notre question : nom connu, et 5 colonnes
BDD_NOM <- db_nais |>
  filter(!is.na(ORIGINOM)) |>
  select(ORIGINOM, AMAR, ARECP, ARECC, AGEMERE)

BDD_NOM
```

::: note
**À retenir :** `filter()` agit sur les **lignes**, `select()` agit sur les **colonnes**.
:::

# Retirer des colonnes

Un signe `-` devant un nom **retire** la colonne. Les fonctions d'aide évitent de citer les colonnes une par une.

```r
# Retirer les jours, mois et années de reconnaissance
db_nais |>
  select(-starts_with("JREC"), -starts_with("MREC"), -starts_with("AREC")) |>
  ncol()
```

| Fonction | Sélectionne les colonnes… |
|---|---|
| `starts_with("AGE")` | dont le nom commence par `AGE` |
| `ends_with("M")` | dont le nom se termine par `M` |
| `contains("REC")` | dont le nom contient `REC` |
| `where(is.numeric)` | qui sont numériques |
