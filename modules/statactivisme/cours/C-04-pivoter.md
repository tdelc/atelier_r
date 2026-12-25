---
titre: Pivoter un tableau
resume: pivot_wider() pour mettre une variable en colonnes, gt() pour le mettre en forme HTML.
partie: Lire une statistique
---

# Le problème : un tableau trop long

Dans la précédente leçon, nous avons obtenu un tableau trop long sur le taux de pauvreté des femmes en France par sous-catégorie d'âge.

```r
bdd_poverty <- get_eurostat("ilc_peps01n")

# Le taux de pauvreté des femmes en France depuis 2015
bdd_poverty |>
  filter(geo == "FR",
         sex == "F",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,age,values)
```

Il y a ici une ligne par catégorie d'âge × année : il est impossible de comparer années ou les catégorie d'âge directement.

# pivot_wider() : une variable en colonnes

::: usage
**Écriture :** `pivot_wider(names_from = COLONNE_A_PIVOTER, values_from = VALEURS_CENTRALES)`
:::

```r
bdd_poverty |>
  filter(geo == "FR",
         sex == "F",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,age,values) |> 
  pivot_wider(names_from = TIME_PERIOD, values_from = values)
```

::: usage
Mettre la **catégorie d'âge en ligne** et l'**année en colonne** permet de lire une tendance de haut en bas et une comparaison de gauche à droite.

- Le tableau doit contenir **trois colonnes** : celle qui reste en lignes, celle qui passe en colonnes, et celle des valeurs.
- Pour choisir la colonne à pivoter, prenez celle qui a **le moins de modalités**, où celle qui a le plus de sens pour vous.
:::

Ici on remarque qu'il y a toujours beaucoup trop de lignes (34). On peut remarquer qu'il existe de nombreuses catégories d'âge, et qu'un filtre préalable est nécessaire. On peut en profiter pour placer les catégories d'âge en colonne, maintenant qu'il y en a moins

```r
table(bdd_poverty$age)

bdd_poverty |>
  filter(geo == "FR",
         sex == "F",
         age %in% c("Y_LT16","Y16-24","Y25-49","Y50-64","Y_GE65","TOTAL"),
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,age,values) |> 
  pivot_wider(names_from = age, values_from = values)
```

::: piege
Attention, si un croisement n'existe pas dans la base de données, le pivot va créer une case vide, avec un `NA`. Cela est logique car il n'y a pas d'indicateur disponible. Selon les situations, vous pourriez vouloir remplacer ces `NA` par des valeurs. Il faut alors utiliser l'argument **`values_fill = 0`** et choisir la valeur pertinente à la place.
:::

# Mettre en forme le tableau

On dispose maintenant du tableau avec les données souhaitées. Il reste quelques étapes finales pour obtenir un tableau propre et diffusable. Nous allons les réaliser avec le package gt qui génère des tableaux professionnels en quelques commandes.

::: note
Le package gt produit un tableau HTML, qui s'affiche dans le **Viewer** de RStudio (le panneau en bas à droite). Dans l'atelier, il s'affiche de la même façon, sous le code. Dans RStudio, installez le paquet une fois avec `install.packages("gt")`, puis chargez-le avec `library(gt)` ; dans l'atelier, il est déjà chargé.
:::

Le cours sur la diffusion des résultats traitera spécifiquement de tous les cas possible, ici nous allons juste en montrer une introduction avec un cas simple.

```r
bdd_poverty |>
  filter(geo == "FR",
         sex == "F",
         age %in% c("Y_LT16","Y16-24","Y25-49","Y50-64","Y_GE65","TOTAL"),
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,age,values) |> 
  mutate(TIME_PERIOD = year(TIME_PERIOD),
         values = values / 100) |> 
  pivot_wider(names_from = age, values_from = values) |> 
  select(TIME_PERIOD,"Y_LT16","Y16-24","Y25-49","Y50-64","Y_GE65","TOTAL") |> 
  gt() |> 
  tab_header(
    title = "Taux de pauvreté des femmes en France de 2015 à 2025",
    subtitle = "Selon différente catégories d'âge"
  ) |> 
  cols_label(
    TIME_PERIOD = "Année",
    Y_LT16 = "Moins de 16 ans",
    "Y16-24" = "Entre 16 et 24 ans",
    "Y25-49" = "Entre 25 et 49 ans",
    "Y50-64" = "Entre 50 et 64 ans",
    "Y_GE65" = "Plus de 64 ans",
    TOTAL = "Total"
  ) |>
  fmt_percent(columns = -TIME_PERIOD, decimals = 1, locale = "fr")
```

::: usage
| Fonction gt | Rôle |
|---|---|
| `gt()` | transforme un tibble en tableau gt |
| `tab_header(title, subtitle)` | titre et sous-titre |
| `cols_label(COLONNE = "Libellé")` | libellés des colonnes |
| `fmt_percent(columns, decimals, locale)` | affiche 0,679 en « 67,9 % » |
:::

Remarquez que nous avons utiliser `select()` pour forcer l'ordre des colonnes, et `mutate()` pour modifier des colonnes, nous reviendrons sur cette modification de variables dans la leçon sur la diffusion des stats.
