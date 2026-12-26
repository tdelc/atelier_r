---
titre: Croiser avec une variable numérique
resume: Découper en tranches, lire un nuage de points, comprendre la corrélation et l'échelle logarithmique.
partie: Produire une statistique
---

# Une moyenne par groupe

```r setup
db_orignom <- db_nais |>
  filter(!is.na(ORIGINOM)) |>
  mutate(
    NOM = factor(ORIGINOM, levels = c(1, 2, 3, 4, 5),
                 labels = c("Père", "Mère", "Père-Mère", "Mère-Père", "Autre")),
    NOM_MERE_SEUL     = ORIGINOM == 2,
    NOM_MERE_PREMIER  = ORIGINOM %in% c(2, 4),
    NOM_MERE_TRANSMIS = ORIGINOM %in% c(2, 3, 4),
    MARIAGE      = AMAR != "0000",
    RECONNU_PERE = ARECP != "0000" | ARECC != "0000",
    FILIATION = case_when(
      MARIAGE      ~ "1_Parents mariés",
      RECONNU_PERE ~ "2_Reconnu par le père",
      .default     = "3_Sans reconnaissance enregistrée"),
    AGEMERE_CAT = cut(AGEMERE, breaks = c(0, 19, 24, 29, 34, 39, 50),
                      labels = c("19 ans ou moins", "20-24", "25-29",
                                 "30-34", "35-39", "40 ans ou plus")),
    NATIO_MERE = if_else(INDNATM == 1, "Française", "Étrangère"),
    SIT_MERE = case_when(
      SITUATMR == "S"  ~ "Salariée",
      SITUATMR == "NS" ~ "Non salariée",
      SITUATMR == "ND" ~ "Non déclarée",
      is.na(SITUATMR)  ~ "Sans activité")
  )
```

Commençons par un cas que vous connaissez déjà : une variable **numérique**, l'âge de la mère, comparée entre plusieurs groupes.

```r
db_orignom |>
  group_by(NOM) |>
  summarise(NB = n(),
            AGE_MOYEN  = mean(AGEMERE),
            AGE_MEDIAN = median(AGEMERE))
```

::: note
**Lecture :** les mères qui transmettent leur seul nom ont en moyenne 29,5 ans, contre un peu plus de 31 ans pour celles dont l'enfant porte le seul nom du père.
:::

Une moyenne résume tout le groupe en un chiffre. Elle peut cacher que les très jeunes mères **et** les plus âgées se ressemblent. Retournons donc la question : pour chaque âge, quelle part de mères transmet son nom ?

# Découper en tranches

On **discrétise** la variable numérique avec `cut()`, puis on calcule l'indicateur dans chaque tranche. On revient ainsi à une comparaison entre groupes.

```r
db_orignom |>
  group_by(AGEMERE_CAT) |>
  summarise(NB = n(),
            NOM_MERE_SEUL     = mean(NOM_MERE_SEUL),
            NOM_MERE_TRANSMIS = mean(NOM_MERE_TRANSMIS))
```

::: note
**Lecture :** 32 % des mères de 19 ans ou moins transmettent leur seul nom, contre 4,3 % entre 30 et 34 ans. Puis la part remonte, jusqu'à 7,9 % à 40 ans ou plus.
:::

# Le choix des tranches change le résultat

Avec deux tranches seulement :

```r
db_orignom |>
  mutate(DEUX_TRANCHES = cut(AGEMERE, breaks = c(0, 30, 50),
                             labels = c("30 ans ou moins", "31 ans ou plus"))) |>
  group_by(DEUX_TRANCHES) |>
  summarise(NB = n(), NOM_MERE_SEUL = mean(NOM_MERE_SEUL))
```

::: piege
7,9 % contre 5,0 % : la remontée après 35 ans a disparu, et l'écart paraît modeste. Des tranches trop larges cachent des choses, des tranches trop fines contiennent trop peu de monde. Essayez-en plusieurs, et écrivez celles que vous retenez.
:::

::: usage
**Comment choisir ses bornes ?** Des tranches habituelles (celles de l'INSEE, pour pouvoir comparer), des seuils qui ont un sens (la majorité, l'âge de la retraite) ou des groupes de même taille avec `ntile(AGEMERE, 4)`.
:::

# Regarder chaque âge

Avec 740 000 naissances, on peut se passer de tranches : un calcul par âge, puis un graphique rapide avec `plot()`.

```r
PAR_AGE <- db_orignom |>
  group_by(AGEMERE) |>
  summarise(NB = n(),
            PART_MERE_SEUL = 100 * mean(NOM_MERE_SEUL))

plot(PAR_AGE$AGEMERE, PAR_AGE$PART_MERE_SEUL,
     xlab = "Âge de la mère",
     ylab = "Seul nom de la mère (%)")
```

::: note
La courbe descend très vite jusqu'à 30 ans, puis remonte après 35 ans. Une forme en **U**, plus haute à gauche.
:::

Ce graphique est peu présentable, et ce n'est pas le but. Il sert à nous faire comprendre. Les graphiques à diffuser viendront dans la partie « Mettre en forme une stat ».

::: usage
**À vous !** Refaites le graphique par âge avec `NOM_MERE_TRANSMIS` à la place de `NOM_MERE_SEUL`. La courbe a-t-elle la même forme ?
:::

::: note cache Réponse
On retrouve un U, mais plus équilibré : la part descend de 52 % à 17 ans ou moins jusqu'à 16 % vers 30 ans, puis remonte à 24 % à 42 ans et 32 % à 46 ans ou plus. Le double nom, lui, est plus fréquent chez les mères de plus de 35 ans.
:::

# Deux variables numériques : le nuage de points

Quand l'indicateur et la variable explicative sont tous les deux numériques, commencez toujours par un nuage de points.

```r
set.seed(2021)
ECHANTILLON <- db_orignom |> sample_n(2000)

plot(ECHANTILLON$AGEMERE, ECHANTILLON$AGEPERE,
     xlab = "Âge de la mère", ylab = "Âge du père")

cor(db_orignom$AGEMERE, db_orignom$AGEPERE)
```

::: usage
**`cor()`**, le coefficient de corrélation, mesure à quel point les points s'alignent sur une **droite** :

- proche de **1** : les deux augmentent ensemble ;
- proche de **-1** : quand l'une augmente, l'autre diminue ;
- proche de **0** : pas de relation **en ligne droite**.

S'il y a des valeurs manquantes, ajoutez `use = "complete.obs"`.
:::

::: note
**Lecture :** 0,70 entre l'âge des deux parents, c'est une corrélation forte.
:::

# Ce que cor() ne voit pas

Calculons-la entre l'âge de la mère et la transmission de son seul nom (`TRUE` compte 1, `FALSE` compte 0).

```r
cor(db_orignom$AGEMERE, db_orignom$NOM_MERE_SEUL)
```

::: piege
-0,08, presque zéro. On pourrait conclure que l'âge ne joue pas. Or la part passe de 41 % à 17 ans ou moins à 4 % à 30 ans ! Une relation en U n'est pas une droite, et `cor()` la rate. **Regardez toujours le graphique avant de croire le coefficient.**
:::

# Travailler sur des départements

Si on regroupe d'abord les données par département, le graphique a une tout autre forme.

```r
DEP <- db_orignom |>
  group_by(DEPNAIS) |>
  summarise(NB = n(),
            AGE_MERE = mean(AGEMERE),
            PART_MERE_SEUL = 100 * mean(NOM_MERE_SEUL))

plot(DEP$AGE_MERE, DEP$PART_MERE_SEUL,
     xlab = "Âge moyen des mères", ylab = "Seul nom de la mère (%)")

cor(DEP$AGE_MERE, DEP$PART_MERE_SEUL)
```

Quatre points sont très au-dessus des autres : la Guadeloupe, la Guyane, la Martinique et La Réunion. Tous les autres sont écrasés en bas du graphique, on n'y voit rien.

# Changer d'échelle

Avec `log = "y"`, l'axe vertical passe en échelle **logarithmique** : la même distance sépare 2 de 4, 4 de 8 et 30 de 60. On ne compare plus des différences, mais des **rapports**.

```r
plot(DEP$AGE_MERE, DEP$PART_MERE_SEUL, log = "y",
     xlab = "Âge moyen des mères",
     ylab = "Seul nom de la mère (%), échelle log")
```

::: note
Les points du bas s'étalent, et une tendance apparaît : là où les mères sont plus âgées, le seul nom de la mère est plus rare.
:::

::: usage
L'échelle logarithmique est utile quand quelques valeurs sont beaucoup plus grandes que les autres : revenus, population des communes, taille des entreprises. `log = "x"` agit sur l'axe horizontal, `log = "xy"` sur les deux. Elle ne marche pas avec des zéros. Et si vous publiez un tel graphique, **écrivez-le** sur l'axe : la plupart des gens lisent une échelle ordinaire.
:::

# Quelques points peuvent tout changer

Refaisons le calcul sans les cinq départements d'outre-mer.

```r
DEP_METRO <- DEP |>
  filter(!DEPNAIS %in% c("971", "972", "973", "974", "976"))

cor(DEP$AGE_MERE, DEP$PART_MERE_SEUL)
cor(DEP_METRO$AGE_MERE, DEP_METRO$PART_MERE_SEUL)
```

::: note
**Lecture :** la corrélation passe de -0,27 à -0,52, simplement en retirant 5 lignes sur 101. Montrez les deux résultats.
:::

::: piege
**Retirer des points n'est pas neutre.** Écarter l'outre-mer « parce que ça gêne », c'est faire disparaître 40 000 naissances et une réalité sociale. On peut le faire pour comprendre, à condition de le dire. Et ce qui se passe dans ces départements mérite alors une analyse à part.
:::


