---
titre: Les pourcentages d'un tableau croisé
resume: Passer des effectifs aux pourcentages avant de pivoter, et choisir le bon total.
partie: Produire une statistique
---

# Des effectifs difficiles à comparer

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

Nous repartons de `db_orignom`, la base préparée dans la leçon précédente. Croisons l'origine du nom et le mariage des parents.

```r
db_orignom |>
  count(MARIAGE, NOM) |>
  pivot_wider(names_from = NOM, values_from = n)
```

Hors mariage, 16 638 enfants portent le double nom mère-père, contre 4 347 pour les parents mariés. Mais il y a aussi beaucoup plus de naissances hors mariage : 470 612, contre 270 679. Pour comparer, il faut des **pourcentages**.

# Qu'est-ce qui fait 100 % ?

Un pourcentage est une division, et tout dépend de ce qu'on met en dessous. Pour un même tableau, il y a **trois** possibilités.

| Pourcentage | On divise par | La question posée |
|---|---|---|
| **du total** | toutes les naissances | Quelle part de l'ensemble représente chaque case ? |
| **en ligne** | le total de la ligne | Chez les parents non mariés, comment se répartissent les noms ? |
| **en colonne** | le total de la colonne | Parmi les enfants qui portent le nom de leur mère, combien ont des parents non mariés ? |

::: piege
C'est une erreur très fréquente, y compris dans la presse : calculer un pourcentage en ligne et le commenter comme un pourcentage en colonne. Avant chaque tableau, demandez-vous : **qu'est-ce qui fait 100 % ?**
:::

# Calculer le pourcentage avant de pivoter

Le calcul se fait sur le tableau **long**, celui qui sort du `count()`. Toutes les valeurs y sont dans une seule colonne, `n` : une seule division suffit.

```r
# Pourcentage du total
db_orignom |>
  count(MARIAGE, NOM) |>
  mutate(PCT = 100 * n / sum(n))
```

::: note
**Lecture :** 46,6 % des naissances de 2021 sont des naissances hors mariage où l'enfant porte le seul nom du père. Les dix lignes additionnées font 100 %. Ce pourcentage décrit l'ensemble, il ne permet pas de comparer les parents mariés aux autres.
:::

::: usage
**L'ordre à retenir :** compter, calculer le pourcentage, pivoter.

`count()` → `mutate(PCT = ...)` → `select(-n)` → `pivot_wider()`
:::

# Le pourcentage en ligne

Même calcul, avec un `group_by()` juste avant. `sum(n)` devient alors la somme **dans chaque groupe**, comme vu dans la leçon « Créer des variables ».

```r
db_orignom |>
  count(MARIAGE, NOM) |>
  group_by(MARIAGE) |>                  # 100 % = chaque situation de mariage
  mutate(PCT = round(100 * n / sum(n), 1)) |>
  ungroup() |>
  select(-n) |>
  pivot_wider(names_from = NOM, values_from = PCT)
```

::: note
**Lecture :** chaque **ligne** fait 100 %. **Parmi les enfants de parents non mariés**, 9,7 % portent le seul nom de leur mère. Parmi les enfants de parents mariés, ils sont 0,4 %.
:::

C'est le tableau qui répond à notre question : on compare deux groupes de parents, quelle que soit leur taille.

# Le pourcentage en colonne

On change une seule chose : la variable du `group_by()`.

```r
db_orignom |>
  count(MARIAGE, NOM) |>
  group_by(NOM) |>                      # 100 % = chaque origine du nom
  mutate(PCT = round(100 * n / sum(n), 1)) |>
  ungroup() |>
  select(-n) |>
  pivot_wider(names_from = NOM, values_from = PCT)
```

::: note
**Lecture :** chaque **colonne** fait 100 %. **Parmi les enfants qui portent le seul nom de leur mère**, 97,5 % ont des parents non mariés.
:::

# Deux phrases vraies, deux sens différents

::: colonnes
### En ligne
**9,7 %** des enfants de parents non mariés portent le seul nom de leur mère.
|||
### En colonne
**97,5 %** des enfants qui portent le seul nom de leur mère ont des parents non mariés.
:::

Les deux sont justes. Imaginez maintenant ce titre : « Hors mariage, 97,5 % des enfants portent le nom de leur mère ». Il est faux, et c'est pourtant le même tableau.

::: usage
**Pour ne pas se tromper**, écrivez la phrase en commençant par « **Parmi…** ». Ce qui suit « parmi » est ce qui fait 100 %, donc la variable du `group_by()`.
:::

::: usage
**À vous !** Un article affirme : « La majorité des mères qui transmettent leur nom sont françaises, les étrangères tiennent donc plus au nom du père. » De quel pourcentage s'agit-il ? Lequel faudrait-il calculer ?
:::

::: note cache Réponse
C'est un pourcentage en colonne : parmi les enfants qui portent le nom de leur mère, la part de mères françaises. Il est forcément élevé, puisque 82 % des naissances ont une mère française. Il faudrait calculer la part de transmission **parmi** les mères françaises, puis **parmi** les mères étrangères. Nous le ferons plus loin, avec une surprise.
:::

# L'oubli classique : garder la colonne n

Que se passe-t-il si on oublie le `select(-n)` avant de pivoter ?

```r
db_orignom |>
  count(MARIAGE, NOM) |>
  group_by(MARIAGE) |>
  mutate(PCT = round(100 * n / sum(n), 1)) |>
  ungroup() |>
  pivot_wider(names_from = NOM, values_from = PCT)
```

::: piege
Le tableau garde dix lignes, remplies de `NA`. Pour `pivot_wider()`, toute colonne qui n'est ni dans `names_from` ni dans `values_from` sert à identifier les lignes. Comme `n` est différent partout, rien ne se regroupe. Un pivot plein de `NA` doit vous faire chercher une colonne en trop.
:::

# Vérifier : la somme doit faire 100

```r
db_orignom |>
  count(MARIAGE, NOM) |>
  group_by(MARIAGE) |>
  mutate(PCT = 100 * n / sum(n)) |>
  summarise(TOTAL = sum(PCT))
```

::: note
On vérifie sur les pourcentages **non arrondis**. Avec des chiffres arrondis, il est normal de tomber sur 99,9 ou 100,1.
:::

# Plus court : prop.table()

Pour un coup d'œil rapide, R de base fait la même chose sur un `table()`.

```r
TAB <- table(db_orignom$MARIAGE, db_orignom$NOM)

round(100 * prop.table(TAB), 1)               # du total
round(100 * prop.table(TAB, margin = 1), 1)   # en ligne
round(100 * prop.table(TAB, margin = 2), 1)   # en colonne
```

# Et la moyenne d'un VRAI / FAUX ?

Vous connaissez déjà une autre façon de calculer un pourcentage en ligne :

```r
db_orignom |>
  group_by(MARIAGE) |>
  summarise(NB = n(),
            NOM_MERE_SEUL = mean(NOM_MERE_SEUL))
```

On retrouve 9,7 % et 0,4 %. Quand **une seule modalité** vous intéresse, la moyenne d'un indicateur suffit. Quand vous voulez montrer **toute la répartition**, passez par `count()` et les pourcentages.

# Points ou pour cent ?

De 0,4 % à 9,7 %, quelle est la différence ? Il y a deux façons de le dire :

- **en points** : 9,7 − 0,4 = **9,3 points de pourcentage** ;
- **en rapport** : 9,69 / 0,43 ≈ **22 fois plus**.

::: piege
« 22 fois plus » impressionne, « 9 points » beaucoup moins, et les deux sont justes. Un rapport calculé sur un très petit pourcentage devient vite énorme. Donnez toujours les deux pourcentages de départ. Et n'écrivez pas « augmente de 9 % » pour une hausse de 9 **points**.
:::

::: usage
**À vous !** Calculez la part de naissances hors mariage selon la nationalité de la mère (`NATIO_MERE`), avec les pourcentages en ligne. Écrivez ensuite la phrase de lecture, en commençant par « Parmi ».
:::

::: note cache Réponse
`count(NATIO_MERE, MARIAGE)`, puis `group_by(NATIO_MERE)`, puis `mutate()`. Parmi les naissances de mère française, 67,9 % ont lieu hors mariage. Parmi celles de mère étrangère, 43,6 %. Retenez ce résultat, il servira dans la leçon « Tenir compte d'une troisième variable ».
:::
