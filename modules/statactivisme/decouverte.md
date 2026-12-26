---
base: naissances
---

# Explorer une variable au choix

Les trois commandes de base pour découvrir une variable : un aperçu, un résumé, une distribution. Le code ci-dessous regarde l'âge de la mère.

```r
head(db_nais$AGEMERE)
summary(db_nais$AGEMERE)
hist(db_nais$AGEMERE)
```

## À essayer

- Remplacez `AGEMERE` par `AGEXACTM` (l'âge **exact** de la mère) : les deux histogrammes sont-ils identiques ?
- Étudiez la variable `AGEPERE` : est-ce que tout est normal ? Vous pouvez consulter le dictionnaire des variables pour comprendre.
- Essayez `hist(db_nais$AGEMERE, breaks = 30, col = "lightblue")`.
- Pour une variable catégorielle comme `SITUATPR`, remplacez `summary()` et `hist()` par `table(db_nais$SITUATPR, useNA = "ifany")`.
- Que donne `summary()` sur une colonne de texte, comme `DEPNAIS` ?

# Filtrer une population

Combien de naissances dans votre département ? Et parmi elles, combien de filles ?

```r
db_nais |>
  filter(DEPNAIS == "59") |>
  count()

db_nais |>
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

Un indicateur, calculé pour chaque modalité d'une variable de groupe. Ici, l'âge moyen des parents selon le nombre d'enfants issus de l'accouchement.

```r
db_nais |>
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

Découper l'âge de la mère en tranches, puis compter. Les bornes sont un **choix** : modifiez-les et regardez ce qui change.

```r
db_nais |>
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

Un `count()` sur deux variables, puis un `pivot_wider()` pour passer l'une d'elles en colonnes.

```r
db_nais |>
  group_by(INDNATM, SEXE) |>
  count() |>
  pivot_wider(names_from = SEXE, values_from = n, names_prefix = "SEXE_")
```

## À essayer

- Remplacez `INDNATM` par `ORIGINOM`, ou `SEXE` par `NBENF`.
- Que se passe-t-il si vous inversez `names_from = SEXE` et la variable des lignes ?
- Remplacez `count()` par `summarise(AGE_MERE = mean(AGEMERE))` (pensez à changer `values_from`).

# Classer les départements

Quels départements ont les mères les plus jeunes ? Un indicateur par département, puis un tri.

```r
db_nais |>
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

# Votre propre question

Un squelette à compléter. Choisissez une population (`filter`), des groupes (`group_by`) et un indicateur (`summarise`).

```r
db_nais |>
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

# Qui transmet son nom ?

La base `db_orignom` est celle de la partie « Produire une statistique ». Elle contient déjà les indicateurs sur le nom de la mère et les variables explicatives, sans calcul préparatoire à refaire. Ses variables sont décrites dans le **Dictionnaire**, onglet `db_orignom`.

```r
db_orignom |>
  group_by(FILIATION) |>
  summarise(NB = n(),
            NOM_MERE_SEUL     = mean(NOM_MERE_SEUL),
            NOM_MERE_TRANSMIS = mean(NOM_MERE_TRANSMIS))
```

## À essayer

- Remplacez `FILIATION` par `AGEMERE_CAT`, `NATIO_MERE` ou `SIT_MERE`.
- Ajoutez l'indicateur `NOM_MERE_PREMIER` : raconte-t-il la même chose que les deux autres ?
- Regroupez selon **deux** variables, par exemple `group_by(MARIAGE, NATIO_MERE)`, pour comparer à situation égale.
- Affichez toute la répartition des noms avec `count(MARIAGE, NOM)`, puis calculez les pourcentages.

# Simuler un sondage

La fonction `tirer_echantillon()` de la partie « Collecter des données » est déjà prête, et la base `POPULATION` aussi. Le code tire 200 échantillons de 1 000 naissances, calcule une estimation dans chacun, puis compare leur moyenne à la vraie valeur.

```r setup
tirer_echantillon <- function(base, n, replication = 1,
                              couverture = TRUE, tirage = 1,
                              volontariat = 1, reponse = 1) {
  base |>
    filter({{ couverture }}) |>
    mutate(TIRAGE = {{ tirage }},
           POIDS  = sum(TIRAGE) / (n * TIRAGE)) |>
    filter(sample(1000, n(), replace = TRUE) <= 1000 * TIRAGE * {{ volontariat }}) |>
    slice_sample(n = n * replication) |>
    mutate(NUMERO = (row_number() - 1) %/% n + 1,
           REPOND = sample(1000, n(), replace = TRUE) <= 1000 * {{ reponse }}) |>
    select(NUMERO, REPOND, POIDS, everything(), -TIRAGE)
}
```

```r
SONDAGES <- tirer_echantillon(POPULATION, n = 1000, replication = 200,
                              reponse = if_else(MARIAGE, 0.7, 0.4))

SONDAGES |>
  filter(REPOND) |>
  group_by(NUMERO) |>
  summarise(ESTIMATION = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS)) |>
  summarise(MOYENNE = mean(ESTIMATION), ECART_TYPE = sd(ESTIMATION),
            MIN = min(ESTIMATION), MAX = max(ESTIMATION))

100 * mean(POPULATION$NOM_MERE_TRANSMIS)   # la vraie valeur
```

## À essayer

- Supprimez l'argument `reponse` (et la virgule qui le précède) : tout le monde répond. Que devient le biais ?
- Changez la taille `n`, sans que `n * replication` dépasse 741 291. Qu'est-ce qui bouge : la moyenne ou l'écart-type ?
- Remplacez `POPULATION` par `POPULATION |> filter(DEPNAIS == "59")`, avec `replication = 25` : la précision change-t-elle beaucoup ?
- Remplacez `reponse = …` par `couverture = !OUTRE_MER`, puis par `volontariat = if_else(NOM_MERE_TRANSMIS, 0.06, 0.04)` avec `replication = 30`.
- Corrigez la non-réponse : ajoutez `group_by(NUMERO, MARIAGE) |> mutate(POIDS = POIDS / mean(REPOND)) |>` avant le `filter(REPOND)`. Et avec `AGEMERE_CAT` à la place de `MARIAGE` ?
- Remplacez `NOM_MERE_TRANSMIS` par `MARIAGE` dans l'estimation et dans la vraie valeur : le biais est-il plus fort ?
