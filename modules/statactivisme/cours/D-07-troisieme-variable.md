---
titre: Tenir compte d'une troisième variable
resume: Comparer à situation égale, voir un écart disparaître ou s'inverser, et se méfier des corrélations trompeuses.
partie: Produire une statistique
---

# Un écart entre Françaises et étrangères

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

```r
db_orignom |>
  group_by(NATIO_MERE) |>
  summarise(NB = n(),
            NOM_MERE_TRANSMIS = mean(NOM_MERE_TRANSMIS))
```

::: note
**Lecture :** 20,0 % des mères françaises transmettent leur nom, seul ou accolé, contre 15,6 % des mères étrangères. Un écart de 4,4 points.
:::

On voit d'ici l'éditorial : « les étrangères plus soumises au patriarcat ». Le chiffre est exact. L'explication, elle, n'a pas été vérifiée. En quoi ces deux groupes de mères sont-ils différents, à part la nationalité ?

# Chercher la troisième variable

Une troisième variable peut expliquer l'écart si elle est liée **aux deux** autres. Le mariage est un bon candidat : nous savons déjà qu'il est lié au nom. Est-il lié à la nationalité ?

```r
db_orignom |>
  group_by(NATIO_MERE) |>
  summarise(PART_MARIEES = mean(MARIAGE))
```

::: note
**Lecture :** 56 % des mères étrangères sont mariées avec l'autre parent, contre 32 % des mères françaises.
:::

# Comparer à situation égale

On compare donc les Françaises et les étrangères **séparément** chez les parents mariés, puis chez les parents non mariés. Avant d'exécuter, pariez sur le résultat.

```r
db_orignom |>
  group_by(MARIAGE, NATIO_MERE) |>
  summarise(PART = round(100 * mean(NOM_MERE_TRANSMIS), 1)) |>
  pivot_wider(names_from = NATIO_MERE, values_from = PART) |>
  select(MARIAGE, Française, Étrangère)
```

::: note
**Lecture :** chez les parents mariés, 6,7 % contre 6,6 % : presque aucun écart. Chez les parents non mariés, 26,3 % contre 27,4 % : l'écart est petit, et **dans l'autre sens**.
:::

L'écart de départ venait du mariage. Les mères étrangères sont plus souvent mariées, et les couples mariés, quelle que soit la nationalité, donnent presque toujours le nom du père.

# La recette

::: etape
1. Calculer l'écart **global** entre les groupes.
2. Chercher une variable liée **à la fois** aux groupes et à l'indicateur.
3. Recalculer l'écart **dans chaque modalité** de cette variable : `group_by(TROISIEME, GROUPE)`, puis `pivot_wider()`.
4. Conclure : l'écart reste-t-il, diminue-t-il, disparaît-il, s'inverse-t-il ?
:::

C'est l'idée du raisonnement **« toutes choses égales par ailleurs »**. Les économistes utilisent des modèles de régression pour contrôler beaucoup de variables d'un coup. Avec un tableau, on en contrôle une ou deux, mais on voit exactement ce que l'on fait.

::: piege
On n'a contrôlé que ce que l'on a pensé à contrôler, et que la base contient. « À mariage égal » est exact. « Toutes choses égales par ailleurs » ne l'est jamais complètement.
:::

# La définition compte encore

Refaisons le même tableau avec le seul nom de la mère.

```r
db_orignom |>
  group_by(MARIAGE, NATIO_MERE) |>
  summarise(PART = round(100 * mean(NOM_MERE_SEUL), 1)) |>
  pivot_wider(names_from = NATIO_MERE, values_from = PART) |>
  select(MARIAGE, Française, Étrangère)
```

::: note
**Lecture :** hors mariage, 16,7 % des mères étrangères transmettent leur **seul** nom, contre 8,7 % des mères françaises. Leurs 27,4 % de tout à l'heure cachent donc moins de doubles noms et plus d'enfants au seul nom de la mère, une situation où, nous l'avons vu, le choix n'existe souvent pas.
:::

# L'âge : un effet qui passe par autre chose

Les très jeunes mères transmettent beaucoup plus souvent leur seul nom. Est-ce l'âge ?

```r
db_orignom |>
  group_by(AGEMERE_CAT, FILIATION) |>
  summarise(PART = round(100 * mean(NOM_MERE_SEUL), 1)) |>
  pivot_wider(names_from = FILIATION, values_from = PART)
```

::: note
**Lecture :** chez les parents mariés, la part reste sous 1 % à tous les âges. Quand le père a reconnu l'enfant, elle va de 0,8 % à 1,5 %. L'effet de l'âge disparaît presque dès que la filiation du père est établie.
:::

Il ne reste que dans le troisième groupe, de 63 % chez les plus jeunes à 27 % entre 30 et 34 ans. L'âge joue donc surtout **à travers** la filiation : les plus jeunes mères ont plus souvent un enfant sans reconnaissance du père enregistrée.

::: note
**Cela ne veut pas dire que l'âge « ne compte pas ».** Pour l'âge, la filiation est une étape sur le chemin : âge → filiation → nom. Dire « à filiation égale, l'âge ne joue plus » explique *comment* il agit. Il reste à comprendre pourquoi les jeunes mères sont plus souvent dans cette situation.
:::

# Une corrélation trompeuse : la cause commune

```r
db_orignom |>
  mutate(PERE_NON_DECLARE = SITUATPR %in% "ND") |>
  group_by(PERE_NON_DECLARE) |>
  summarise(NB = n(), NOM_MERE_SEUL = mean(NOM_MERE_SEUL))
```

Quand la situation professionnelle du père n'est pas déclarée, 23,4 % des enfants portent le seul nom de leur mère, contre 1,3 % dans les autres cas. Faut-il demander aux pères de mieux remplir le formulaire ?

::: note cache Réponse
Non. Une case vide ne change pas le nom d'un enfant. Les deux ont probablement une **cause commune** : quand le père n'a pas établi sa filiation, il n'y a personne pour déclarer sa profession, **et** l'enfant porte le nom de sa mère.
:::

On peut le vérifier avec la recette : regardons seulement les enfants dont la filiation est établie avec le père.

```r
db_orignom |>
  filter(FILIATION != "3_Sans reconnaissance enregistrée") |>
  mutate(PERE_NON_DECLARE = SITUATPR %in% "ND") |>
  group_by(PERE_NON_DECLARE) |>
  summarise(NB = n(), NOM_MERE_SEUL = mean(NOM_MERE_SEUL))
```

L'écart a presque disparu : 0,8 % contre 0,7 %.


# L'autre corrélation trompeuse : le hasard

Avec peu d'observations, une corrélation peut apparaître par pur coup de chance. Prenons deux choses sans grand rapport : le nombre de naissances d'un département et la part de mères qui transmettent leur nom.

```r
DEP <- db_orignom |>
  group_by(DEPNAIS) |>
  summarise(NB = n(), PART = mean(NOM_MERE_TRANSMIS))

# Tous les départements
cor(DEP$NB, DEP$PART)

# Six départements tirés au hasard
DEP |>
  sample_n(6) |>
  summarise(CORRELATION = cor(NB, PART))
```

::: usage
**À vous !** Relancez ce code une dizaine de fois. Quelle est la corrélation la plus forte que vous obtenez ?
:::

::: note cache Réponse
Sur les 101 départements, la corrélation est faible : -0,11. Avec six départements seulement, elle change de signe d'un tirage à l'autre, et on dépasse régulièrement -0,6. En ne montrant que ce tirage-là, on « prouverait » que le nom de la mère recule dans les grands départements.
:::

::: piege
Même problème si vous testez des dizaines de variables : l'une d'elles finira par « marcher ». Dites combien vous en avez essayé, et pas seulement celle qui vous arrange.
:::

# Le sens de la flèche

Dernière précaution. Les mères sans activité transmettent plus souvent leur seul nom. Une mère sans emploi est peut-être plus souvent seule avec son enfant. Mais une mère seule a aussi plus de mal à garder un emploi. Le tableau montre une **association**, il ne dit pas dans quel sens elle va.

::: etape
**Devant une corrélation, quatre questions :**

1. Est-ce le **hasard**, faute d'un nombre suffisant d'observations ?
2. Y a-t-il une **cause commune** ?
3. La flèche pourrait-elle aller **dans l'autre sens** ?
4. L'effet passe-t-il **par une autre variable** ?
:::

::: usage
**À vous !** Les mères sans activité (`SIT_MERE`) transmettent-elles encore plus souvent leur seul nom à filiation égale ? Utilisez la recette.
:::

::: note cache Réponse
Chez les parents mariés et quand le père a reconnu l'enfant, non : la part reste autour de 0,3 à 1,1 % pour toutes les situations professionnelles. L'écart ne subsiste que sans reconnaissance enregistrée : 56 % pour les mères sans activité, 27 % pour les salariées. Comme l'âge, l'activité joue surtout à travers la filiation.
:::
