---
base: naissances
---

# Explorer une variable au choix
groupe: Explorer et filtrer

Les trois commandes de base pour découvrir une variable : un aperçu, un résumé, une distribution. Le code ci-dessous regarde l'âge du père.

```r
head(BDD_NAIS$AGEPERE)
summary(BDD_NAIS$AGEPERE)
hist(BDD_NAIS$AGEPERE)
```

## À essayer

- Remplacez `AGEPERE` par `AGEXACTP` (l'âge **exact** du père) : les deux histogrammes sont-ils identiques ?
- Essayez `hist(BDD_NAIS$AGEMERE, breaks = 30, col = "lightblue")`.
- Pour une variable catégorielle comme `SITUATPR`, remplacez `summary()` et `hist()` par `table(BDD_NAIS$SITUATPR, useNA = "ifany")`.
- Que donne `summary()` sur une colonne de texte, comme `DEPNAIS` ?

# Filtrer une population
groupe: Explorer et filtrer

Combien de naissances dans votre département ? Et parmi elles, combien de filles ?

```r
BDD_NAIS |>
  filter(DEPNAIS == "59") |>
  count()

BDD_NAIS |>
  filter(DEPNAIS == "59" & SEXE == 2) |>
  count()
```

## À essayer

- Changez le département : `"75"`, `"69"`, `"2A"`, `"971"`…
- Retirez les guillemets autour de `"59"` : que se passe-t-il ? Pourquoi ?
- Remplacez `&` par `|` : le résultat a-t-il un sens ?
- Comptez les naissances dont la mère a **moins de 20 ans** dans toute la France.
- Utilisez `%in%` pour compter les naissances de plusieurs départements à la fois.

# Comparer des groupes
groupe: Comparer des groupes

Un indicateur, calculé pour chaque modalité d'une variable de groupe. Ici, l'âge moyen des parents selon le nombre d'enfants issus de l'accouchement.

```r
BDD_NAIS |>
  group_by(NBENF) |>
  summarise(NB       = n(),
            AGE_MERE = mean(AGEMERE),
            AGE_PERE = mean(AGEPERE))
```

## À essayer

- Remplacez `NBENF` par `SEXE`, puis par `INDNATM`, puis par `TUDOM`.
- Ajoutez un indicateur : `MEDIANE_MERE = median(AGEMERE)`.
- Ajoutez un `filter()` avant le `group_by()` pour ne garder qu'un département.
- Regroupez selon **deux** variables : `group_by(SEXE, NBENF)`.

# Créer des catégories avec cut()
groupe: Catégories et tableaux croisés

Découper l'âge de la mère en tranches, puis compter. Les bornes sont un **choix** : modifiez-les et regardez ce qui change.

```r
BDD_NAIS |>
  mutate(TRANCHE = cut(AGEMERE,
                       breaks = c(0, 25, 35, 50),
                       labels = c("25 ans ou moins", "26-35 ans", "36 ans ou plus"))) |>
  count(TRANCHE)
```

## À essayer

- Ajoutez une borne pour avoir 4 tranches (n'oubliez pas d'ajouter une étiquette !).
- Mettez une borne maximale à `40` au lieu de `50` : que deviennent les mères plus âgées ?
- Remplacez `count(TRANCHE)` par `group_by(TRANCHE) |> summarise(PART_MARIES = mean(AMAR != "0000"))`.

# Construire un tableau croisé
groupe: Catégories et tableaux croisés

Un `count()` sur deux variables, puis un `pivot_wider()` pour passer l'une d'elles en colonnes.

```r
BDD_NAIS |>
  group_by(INDNATM, SEXE) |>
  count() |>
  pivot_wider(names_from = SEXE, values_from = n, names_prefix = "SEXE_")
```

## À essayer

- Remplacez `INDNATM` par `ORIGINOM`, ou `SEXE` par `NBENF`.
- Que se passe-t-il si vous inversez `names_from = SEXE` et la variable des lignes ?
- Remplacez `count()` par `summarise(AGE_MERE = mean(AGEMERE))` (pensez à changer `values_from`).

# Classer les départements
groupe: Comparer des groupes

Quels départements ont les mères les plus jeunes ? Un indicateur par département, puis un tri.

```r
BDD_NAIS |>
  group_by(DEPNAIS) |>
  summarise(NB = n(),
            AGE_MERE = mean(AGEMERE)) |>
  arrange(AGE_MERE)
```

## À essayer

- Triez dans l'autre sens avec `arrange(desc(AGE_MERE))`.
- Classez les départements selon la part de naissances multiples : `mean(NBENF >= 2)`.
- Classez-les selon la part de mères nées à l'étranger : `mean(INDLNM == 4)`.
- Ajoutez `|> print(n = 20)` pour voir plus de lignes.

# Un premier graphique
groupe: Graphiques et cartes

Un graphique ggplot2 : on calcule d'abord un tableau, puis on le dessine.

```r
NAIS_MOIS <- BDD_NAIS |>
  count(MNAIS)

ggplot(NAIS_MOIS, aes(x = MNAIS, y = n)) +
  geom_col(fill = "#3b6ea5") +
  labs(title = "Naissances par mois", x = "Mois", y = "Naissances") +
  theme_minimal()
```

## À essayer

- Changez la couleur (`fill = "darkorange"`), le titre, le thème (`theme_classic()`).
- Remplacez `geom_col` par `geom_point(size = 3)`.
- Comptez par `MNAIS` **et** `SEXE`, puis ajoutez `fill = factor(SEXE)` dans `aes()` et `position = "dodge"` dans `geom_col()`.
- Dessinez un histogramme de l'âge du père : `ggplot(BDD_NAIS, aes(x = AGEPERE)) + geom_histogram(binwidth = 1)`.

# Votre propre question
groupe: À vous de jouer

Un squelette à compléter. Choisissez une population (`filter`), des groupes (`group_by`) et un indicateur (`summarise`).

```r
BDD_NAIS |>
  filter(DEPNAIS %in% c("59", "62")) |>
  group_by(DEPNAIS, SEXE) |>
  summarise(NB = n(),
            AGE_MOYEN_MERE = mean(AGEMERE),
            PART_JUMEAUX = mean(NBENF >= 2))
```

## À essayer

- Écrivez d'abord votre question **en français**, puis traduisez-la avec le dictionnaire de la leçon « Traduire une phrase en R ».
- Ouvrez le **Dictionnaire** (en haut de l'écran) pour trouver d'autres variables.
- Pensez à vérifier chaque variable créée avec `count()` ou `summary()`.

# Pourcentages : en ligne ou en colonne ?
groupe: Catégories et tableaux croisés

Le même tableau croisé, en pourcentage **en ligne**. Changez la variable du `group_by()` pour obtenir le pourcentage **en colonne**, et observez comment la lecture change.

```r
BDD_NAIS |>
  count(SEXE, NBENF) |>
  group_by(SEXE) |>
  mutate(PCT = round(100 * n / sum(n), 2)) |>
  ungroup() |>
  select(-n) |>
  pivot_wider(names_from = NBENF, values_from = PCT, names_prefix = "NBENF_")
```

## À essayer

- Remplacez `group_by(SEXE)` par `group_by(NBENF)` : qu'est-ce qui fait 100 % maintenant ?
- Supprimez le `group_by()` (et le `ungroup()`) : vous obtenez le pourcentage du total.
- Vérifiez vos pourcentages avec `round(100 * prop.table(table(BDD_NAIS$SEXE, BDD_NAIS$NBENF), margin = 1), 2)`, puis `margin = 2`.
- Croisez d'autres variables : `INDNATM` et `ORIGINOM`, `MNAIS` et `SEXE`…

# Une carte par département
groupe: Graphiques et cartes

Un indicateur par département, fusionné avec le fond de carte `CARTE_DEP`, puis dessiné. Changez l'indicateur !

```r
SYN <- BDD_NAIS |>
  group_by(DEPNAIS) |>
  summarise(INDICATEUR = mean(AGEPERE))

CARTE_DEP |>
  left_join(SYN, by = c("code_insee" = "DEPNAIS")) |>
  ggplot(aes(x = long, y = lat, group = groupe, fill = INDICATEUR)) +
  geom_polygon(colour = "white", linewidth = 0.2) +
  coord_quickmap() +
  scale_fill_distiller(palette = "YlOrBr", direction = 1) +
  labs(title = "Âge moyen du père", fill = NULL) +
  theme_void()
```

## À essayer

- Remplacez `mean(AGEPERE)` par `mean(AMAR == "0000")` (part hors mariage) ou `mean(INDNATM == 2)` (part de mères étrangères).
- Changez la palette : `"Blues"`, `"RdPu"`, `"Greens"`.
- Découpez l'indicateur en classes avec `cut()` et remplacez `scale_fill_distiller()` par `scale_fill_brewer()`.
