---
titre: Une analyse de A à Z - le nom de la mère
resume: Étude de cas complète - combien de mères transmettent leur nom de famille, et pourquoi ?.
partie: Étude de cas
---

# La démarche : par où commencer ?

Face à une base de données inconnue, la tentation est de se jeter sur la question de recherche. C'est le meilleur moyen de produire des résultats faux : une colonne mal comprise, des valeurs manquantes non repérées, et toute l'analyse s'effondre.

**On avance toujours dans le même ordre.**

::: etape
**Étape 0 — La question de recherche.** Qu'est-ce que je cherche à savoir ? Que dit la loi ? Quelles hypothèses puis-je tester avec cette base ?

**Étape 1 — Le tableau dans son ensemble.** Combien de lignes, de colonnes ? Que représente une ligne ? Où sont les valeurs manquantes ?

**Étape 2 — Chaque variable, une à une.** Que mesure cette colonne ? Quel est son type ? Ses valeurs sont-elles crédibles ? M'est-elle utile ?

**Étape 3 — Les variables supplémentaires.** De quoi ai-je besoin qui n'existe pas encore dans la base ? Je les crée, et je les vérifie.

**Étape 4 — La question de recherche, pour de bon.** Je produis les tableaux qui répondent à la question, du plus simple au plus fin, puis je conclus.
:::

Bien sûr, il y aura des allers et retours dans vos étapes, car l'analyse d'une nouvelle variable créée vous donnera de nouvelle idée dans votre question de recherche. Mais ne grillez pas les étapes.

::: note
**Tenez un journal de bord.** Dans votre script, écrivez en commentaire ce que vous apprenez sur chaque variable : sa définition, ses problèmes, votre décision (je la garde / je la corrige / je l'abandonne). C'est ce journal qui deviendra la partie « données et méthode » de votre rapport.
:::

# Étape 0 : la question de recherche

> **Combien de mères transmettent leur nom de famille à leur enfant ? Et quand elles le font, est-ce vraiment un choix ?**

Depuis 2005 en France, les parents peuvent choisir le nom de leur enfant : celui du père, celui de la mère, ou les deux. Sur le papier, c'est la fin d'une règle patriarcale. Un chiffre permet de voir si les pratiques ont suivi le droit : la part d'enfants qui portent le nom de leur mère.

Ce sera l'objectif de l'analyse ici : comprendre ce qu'a changé la loi, et comment cela s'est traduit dans les chiffres des naissances. Et, surtout, comprendre ce qu'il y a derrière les premiers résultats. 

# Étape 0 : ce que dit la loi

| Date | Texte | Ce qui change |
|---|---|---|
| Avant 2005 | Coutume, puis Code civil | L'enfant de parents mariés prend le nom du **mari**. L'enfant « naturel » prend le nom du parent qui l'a reconnu en premier, celui du **père** si les deux reconnaissances sont simultanées. |
| 4 mars 2002 | Loi relative au nom de famille (en vigueur au **1er janvier 2005**) | Les parents peuvent choisir : nom du père, de la mère, ou les deux accolés dans l'ordre de leur choix. Ce choix n'est possible que pour le premier enfant. **Sans déclaration, c'est le nom du père** qui s'applique. |
| 4 juillet 2005 | Ordonnance sur la filiation (en vigueur en 2006) | Fin de la distinction enfant « légitime » / « naturel ». La filiation **maternelle** est établie par l'acte de naissance ; le père non marié, lui, doit **reconnaître** l'enfant. |
| 17 mai 2013 | Loi ouvrant le mariage aux couples de même sexe | En cas de **désaccord** signalé à l'officier d'état civil, l'enfant porte les deux noms, dans l'ordre alphabétique. Sans déclaration, toujours le nom du père. |
| 2 août 2021 | Loi de bioéthique | PMA ouverte aux couples de femmes et aux femmes seules. Effet quasi nul sur les naissances de 2021. |
| 2 mars 2022 | Loi relative au choix du nom (en vigueur le 1er juillet 2022) | Chacun peut prendre le nom de l'autre parent comme nom d'usage, et changer de nom une fois dans sa vie par simple déclaration. Hors du champ de nos données. |

::: piege
**Un détail juridique qui change tout.** Quand la filiation n'est établie qu'à l'égard d'un seul parent, l'enfant prend **le nom de ce parent**. Un enfant que le père ne reconnaît pas porte donc obligatoirement le nom de sa mère : **il n'y a aucun choix**. Le « nom de la mère » mélange ainsi deux situations très différentes : un choix des parents, ou l'absence du père.
:::

# Étape 0 : des hypothèses aux indicateurs

| Hypothèse | Indicateur à calculer | Variables nécessaires |
|---|---|---|
| Le nom de la mère reste rare, même 15 ans après la loi | Part des enfants qui portent le nom de la mère (seul, en premier, d'une manière ou d'une autre) | `ORIGINOM` |
| Il est surtout transmis quand le père n'a pas établi sa filiation | Part du nom de la mère selon le mariage et la reconnaissance | `ORIGINOM`, `AMAR`, `ARECP`, `ARECC` |
| Les jeunes mères sont plus concernées… parce que les pères reconnaissent moins | Part du nom de la mère et part de non-reconnaissance par âge | `AGEMERE` |
| Le territoire, la nationalité, l'activité jouent aussi | Mêmes indicateurs selon ces variables | `TUDOM`, `INDNATM`, `SITUATMR`, `DEPNAIS` |
| Rien n'a bougé depuis 2015 | Évolution des parts année par année | Plusieurs fichiers annuels |

::: note
**Trois questions à se poser dès le départ :**

1. **La base peut-elle y répondre ?** `db_nais` décrit les naissances de **2021**. Pour parler d'évolution, il faudra **importer d'autres années** et les empiler (dernière partie).
2. **Quelle est ma population ?** Les naissances vivantes de 2021 dont l'origine du nom est connue.
3. **Que mesure-t-on vraiment ?** La base dit **qui a transmis son nom**, pas **pourquoi**. Le « choix » ne s'observe pas : on ne peut que l'approcher par les situations où il est possible.
:::

# Étape 1 : la taille et l'aperçu

```r
dim(db_nais)
glimpse(db_nais)
```

::: note
**Unité statistique :** une ligne = **une naissance**. 742 052 naissances, 32 variables. Pas d'identifiant : on ne peut pas suivre une famille, ni savoir si deux naissances ont la même mère.
:::

# Étape 1 : où sont les valeurs manquantes ?

```r
colSums(is.na(db_nais))
```

::: piege
**Lire les `NA` avec le dictionnaire des variables :**

- `ORIGINOM` : 761 `NA`, les **jugements déclaratifs** de naissance (naissance enregistrée par un tribunal) : l'origine du nom n'est pas connue ;
- `SITUATPR` : 36 771 `NA`, père **sans activité ou retraité**, une vraie modalité ;
- `DMARNAIS` : 471 267 `NA`, les parents **non mariés**.

Notre variable centrale a donc 761 valeurs manquantes, toutes expliquées. **Décision :** on retirera ces lignes, et on le notera.
:::

# Étape 2 : la variable clé, ORIGINOM

```r
table(db_nais$ORIGINOM, useNA = "ifany")
```

::: note
**Lecture des codes :** 1 = père, 2 = mère, 3 = père-mère, 4 = mère-père, 5 = autre. Sur 741 291 naissances au nom connu, **46 789** enfants portent le seul nom de leur mère.

`ORIGINOM` est stockée comme un **nombre**, mais c'est une **catégorie** : la moyenne de `ORIGINOM` n'a aucun sens. **Décision :** on la recode en libellés, et on crée des indicateurs VRAI / FAUX.
:::

# Étape 2 : mariage et reconnaissance

```r
db_nais |> count(AMAR == "0000")
db_nais |> count(ARECP) |> arrange(desc(n))
db_nais |> count(ARECC) |> arrange(desc(n))
```

::: note
**Lecture (dictionnaire de l'INSEE) :**

- `AMAR` : année du mariage, `"0000"` = parents **non mariés** ;
- `ARECP` : année de la reconnaissance **par le père seul**, `"0000"` = enfant né dans le mariage ou non reconnu par le père ;
- `ARECC` : année de la reconnaissance **conjointe** par les deux parents, même codage.

Les années vont de 2020 à 2022 : une reconnaissance peut avoir lieu **avant la naissance** (reconnaissance anténatale) ou juste après. **Décision :** le père a établi sa filiation s'il est marié, ou si `ARECP` **ou** `ARECC` n'est pas `"0000"`.
:::

# Étape 2 : les autres variables

```r
summary(db_nais$AGEMERE)
table(db_nais$INDNATM)
table(db_nais$TUDOM)
table(db_nais$SITUATMR, useNA = "ifany")
table(db_nais$NBENF)
```

::: piege
- `AGEMERE` est **plafonné** : 17 = « 17 ans ou moins », 46 = « 46 ans ou plus ».
- `INDNATM` (1 = française, 2 = étrangère), `TUDOM` (0 = rural… 8 = agglomération parisienne, 9 = étranger ou COM), `SITUATMR` (S, NS, ND, `NA` = sans activité) sont des **codes**.
- `NBENF` : nombre d'enfants nés du même accouchement (2 = jumeaux, 3 = triplés ou plus).
:::

# La fiche de synthèse des variables

| Variable | Contenu | Type | État | Décision |
|---|---|---|---|---|
| `ORIGINOM` | Origine du nom | Catégorielle (codée 1-5) | 761 `NA` = jugements | Retirer les `NA` → libellés + indicateurs |
| `AMAR` | Année du mariage | Texte | `"0000"` = non mariés | → `MARIAGE` (VRAI / FAUX) |
| `ARECP`, `ARECC` | Reconnaissance par le père, conjointe | Texte | `"0000"` = pas de reconnaissance | → `RECONNU_PERE` |
| `AGEMERE` | Âge de la mère | Numérique | Plafonné 17-46 | → tranches d'âge |
| `INDNATM` | Nationalité de la mère | Catégorielle (1/2) | Complet | → libellés |
| `TUDOM` | Taille de l'unité urbaine | Catégorielle (0-9) | Complet | → 6 catégories |
| `SITUATMR` | Situation pro. de la mère | Catégorielle | `NA` = sans activité | → libellés |
| `SITUATPR` | Situation pro. du père | Catégorielle | `ND` fréquent | Sert à vérifier `RECONNU_PERE` |
| `NBENF` | Naissance multiple | Numérique | Complet | → `JUMEAUX` |
| `DEPNAIS` | Département | Texte | Complet | Variable de groupe |

# Étape 3 : retirer les jugements, recoder le nom

```r
db_orignom <- db_nais |>
  filter(!is.na(ORIGINOM)) |>
  mutate(
    NOM = case_when(
      ORIGINOM == 1 ~ "1_Père",
      ORIGINOM == 2 ~ "2_Mère",
      ORIGINOM == 3 ~ "3_Père-Mère",
      ORIGINOM == 4 ~ "4_Mère-Père",
      ORIGINOM == 5 ~ "5_Autre"
    ),
    NOM_MERE_SEUL     = ORIGINOM == 2,
    NOM_MERE_PREMIER  = ORIGINOM %in% c(2, 4),
    NOM_MERE_TRANSMIS = ORIGINOM %in% c(2, 3, 4)
  )

nrow(db_nais) - nrow(db_orignom)   # 761 lignes retirées
```

::: usage
**Trois indicateurs, trois définitions.** « Transmettre son nom » peut vouloir dire le donner **seul**, le donner **en premier**, ou le donner **d'une manière ou d'une autre**. Aucun n'est « le bon » : durant les calculs, autant les montrer tous, et dire lequel on commente ensuite. Choisir sa définition, c'est déjà choisir son résultat.
:::

Avant de calculer le comptage de la variable `ORIGINOM` et des autres indicateurs, posez vous la question : selon vous, quelle est la modalité la plus fréquente ? Sans doute `"1-Père"`. Mais qu'en est-il des autres modalités ? Il est toujours de se poser la question avant de voir le résultat, pour confronter vos préjugés aux résultats de la base de données.

# Étape 3 : Compter des naissance par origine du nom de famille

```r
db_orignom |> 
  count(ORIGINOM, NOM, NOM_MERE_SEUL, NOM_MERE_PREMIER, NOM_MERE_TRANSMIS) |> 
  arrange(desc(n))
```

::: lecture
La commande calcule le croisement pour toutes les modalités de toutes les variables dans le verbe `count()`, mais cela donne toujours cinq lignes, car la variable `ORIGINOM` est la plus détaillée.
:::

L'ordre des attributions du nom de famille est donc :
::: etape
- Le nom du père seul avec 598.031 naissances
- L'association père-mère avec 74.594 naissances
- Le nom de la mère seul avec 46.789 naissances
- L'association mère-père avec 20.985 naissances
:::

# Étape 3 : mariage, reconnaissance, filiation

```r
db_orignom <- db_orignom |>
  mutate(
    MARIAGE      = AMAR != "0000",
    RECONNU_PERE = ARECP != "0000" | ARECC != "0000",
    FILIATION = case_when(
      MARIAGE      ~ "1_Parents mariés",
      RECONNU_PERE ~ "2_Non mariés, reconnu par le père",
      .default     = "3_Non mariés, non reconnu par le père"
    )
  )

# Vérification : un enfant de parents mariés n'a pas besoin d'être reconnu
db_orignom |> count(MARIAGE, RECONNU_PERE)
db_orignom |> count(FILIATION)
```

::: note
**Lecture :** aucun enfant de parents mariés n'a de reconnaissance, comme l'annonce le dictionnaire. On obtient trois groupes : 270 679 naissances de parents mariés, 348 796 reconnues par le père, et **121 816 sans reconnaissance du père** (26 % des naissances hors mariage).
:::

# Étape 3 : une vérification qui dérange

Logiquement, un enfant sans reconnaissance du père porte obligatoirement le nom de sa mère. On peut vérifier cela en filtrant ces naissances.

```r
db_orignom |>
  filter(FILIATION == "3_Non mariés, non reconnu par le père") |>
  count(NOM)
```

::: piege
**Surprise :** 63 000 de ces enfants portent le **nom du père**, ce qui est juridiquement impossible sans filiation paternelle. La variable ne capte donc pas **toutes** les reconnaissances : celle que le père fait dans l'acte de naissance lui-même n'est probablement pas codée de la même façon.
:::

# Étape 3 : chercher un indice

Quand le père est absent, sa situation professionnelle devrait être inconnue. Croisons-la avec le nom, dans ce groupe.

```r
db_orignom |>
  filter(FILIATION == "3_Non mariés, non reconnu par le père") |>
  count(SITUATPR, NOM) |>
  pivot_wider(names_from = NOM, values_from = n)
```

::: note
**Lecture :** quand la situation du père est déclarée (`S`, `NS`), presque tous les enfants portent son nom : le père est bien là. Quand elle est non déclarée ou absente (`ND`, `NA`), 57 % portent le nom de la mère.

**Décision :** on garde `FILIATION`, mais on écrit noir sur blanc que le groupe 3 signifie « **aucune reconnaissance enregistrée** » et qu'il mélange des pères absents et des pères présents. Nos écarts seront donc **sous-estimés**, pas exagérés.
:::

# Étape 3 : les variables explicatives

```r
db_orignom <- db_orignom |>
  mutate(
    AGEMERE_CAT = cut(AGEMERE,
                      breaks = c(0, 19, 24, 29, 34, 39, 50),
                      labels = c("19 ans ou moins", "20-24", "25-29", "30-34", "35-39", "40 ans ou plus")),
    NATIO_MERE = if_else(INDNATM == 1, "Française", "Étrangère"),
    SIT_MERE = case_when(
      SITUATMR == "S"  ~ "Salariée",
      SITUATMR == "NS" ~ "Non salariée",
      SITUATMR == "ND" ~ "Non déclarée",
      is.na(SITUATMR)  ~ "Sans activité"
    ),
    TAILLE_UU = case_when(
      TUDOM == 0     ~ "1_Rural",
      TUDOM %in% 1:3 ~ "2_Moins de 20 000 hab.",
      TUDOM %in% 4:6 ~ "3_20 000 à 199 999 hab.",
      TUDOM == 7     ~ "4_200 000 hab. ou plus",
      TUDOM == 8     ~ "5_Agglomération parisienne",
      .default       = "6_Étranger ou COM"
    ),
    JUMEAUX = NBENF > 1
  )

# Vérifications immédiates
db_orignom |> group_by(AGEMERE_CAT) |> summarise(MIN = min(AGEMERE), MAX = max(AGEMERE))
db_orignom |> count(SITUATMR, SIT_MERE)
db_orignom |> count(TUDOM, TAILLE_UU)
```

# Étape 4 : le chiffre de départ

```r
db_orignom |>
  summarise(NB_NAISSANCES     = n(),
            NOM_MERE_SEUL     = mean(NOM_MERE_SEUL),
            NOM_MERE_PREMIER  = mean(NOM_MERE_PREMIER),
            NOM_MERE_TRANSMIS = mean(NOM_MERE_TRANSMIS))
```

::: note
**Lecture :** en 2021, **6,3 %** des enfants portent le seul nom de leur mère, **9,1 %** le portent seul ou en premier, **19,2 %** le portent d'une manière ou d'une autre. Autrement dit, plus de huit enfants sur dix portent encore le seul nom du père, seize ans après la loi.
:::

# Étape 4 : la répartition complète

```r
db_orignom |>
  count(NOM) |>
  mutate(PART = n / sum(n))
```

::: note
**Lecture :** 80,7 % « Père », 10,1 % « Père-Mère », 2,8 % « Mère-Père ». Quand les parents choisissent le double nom, le nom de la mère vient **trois fois et demie plus souvent en second**. La loi a ouvert une porte ; le nom du père garde la première place.
:::

# Étape 4 : le facteur décisif, la filiation

```r
db_orignom |>
  group_by(FILIATION) |>
  summarise(NB = n(),
            NOM_MERE_SEUL    = mean(NOM_MERE_SEUL),
            NOM_MERE_PREMIER = mean(NOM_MERE_PREMIER))
```

::: note
**Lecture :** c'est le tableau central de l'analyse.

- Parents mariés : **0,4 %** des enfants portent le seul nom de la mère ;
- Non mariés, reconnu par le père : **0,9 %** ;
- Non mariés, sans reconnaissance du père : **34,9 %**.

L'écart n'est pas de quelques points : il est de **un à quarante**.
:::

# Étape 4 : retourner la question

Plutôt que « quelle part des enfants porte le nom de la mère ? », demandons : **parmi les enfants qui portent le nom de leur mère, quelle est la situation des parents ?**

```r
db_orignom |>
  filter(NOM_MERE_SEUL) |>
  count(FILIATION) |>
  mutate(PART = n / sum(n))
```

::: note
**Lecture :** **91 %** des enfants qui portent le seul nom de leur mère n'ont **pas été reconnus par leur père** à la naissance ; 2,5 % seulement ont des parents mariés. Le chiffre de 6,3 % ne mesure donc pas une conquête de l'égalité : il mesure surtout **l'absence des pères**.

:::

# Étape 4 : là où le choix existe vraiment

Et quand le père a établi sa filiation, par le mariage ou la reconnaissance ?

```r
db_orignom |>
  filter(FILIATION != "3_Non mariés, non reconnu par le père") |>
  summarise(NB = n(),
            NOM_MERE_SEUL    = mean(NOM_MERE_SEUL),
            NOM_MERE_PREMIER = mean(NOM_MERE_PREMIER))
```

::: note
**Lecture :** sur 619 475 naissances, **0,7 %** des enfants portent le seul nom de leur mère, et **3,5 %** le portent en premier. Voilà la mesure la plus honnête du « choix » du nom de la mère.
:::

# Étape 4 : l'âge de la mère

```r
db_orignom |>
  group_by(AGEMERE_CAT) |>
  summarise(NB = n(),
            NOM_MERE_SEUL = mean(NOM_MERE_SEUL),
            HORS_MARIAGE  = mean(!MARIAGE),
            NON_RECONNU   = mean(FILIATION == "3_Non mariés, non reconnu par le père"))
```

::: note
**Lecture :** les mères de 19 ans ou moins donnent leur nom dans **32 %** des cas, contre 4 % entre 30 et 34 ans. Mais regardez la dernière colonne : chez les plus jeunes, **la moitié** des enfants ne sont pas reconnus par le père. Est-ce l'âge, ou la reconnaissance, qui « explique » le nom ?
:::

# Étape 4 : croiser deux variables

On compare les âges **à situation de filiation égale**.

```r
db_orignom |>
  group_by(AGEMERE_CAT, FILIATION) |>
  summarise(NOM_MERE_SEUL = mean(NOM_MERE_SEUL)) |>
  pivot_wider(names_from = FILIATION, values_from = NOM_MERE_SEUL)
```

::: note
**Lecture :** chez les parents mariés, la part est de **0,4 %** à tous les âges ; chez les enfants reconnus, autour de **1 %** à tous les âges. L'effet de l'âge **disparaît** dès que le père a établi sa filiation. Il ne reste que dans le groupe sans reconnaissance (63 % chez les plus jeunes, 27 % entre 30 et 34 ans), où il reflète surtout la part de pères réellement absents, que notre variable ne capte qu'en partie.

C'est le raisonnement **« toutes choses égales par ailleurs »** : ici, l'âge n'agit presque qu'**à travers** la reconnaissance.
:::

# Étape 4 : qui sont les pères qui ne reconnaissent pas ?

La vraie question devient : **de quoi dépend la reconnaissance par le père ?** On se limite aux naissances hors mariage, les seules concernées.

```r
HORS_MARIAGE <- db_orignom |> filter(!MARIAGE)

HORS_MARIAGE |> group_by(TAILLE_UU)  |> summarise(NB = n(), NON_RECONNU = mean(!RECONNU_PERE))
HORS_MARIAGE |> group_by(NATIO_MERE) |> summarise(NB = n(), NON_RECONNU = mean(!RECONNU_PERE))
HORS_MARIAGE |> group_by(SIT_MERE)   |> summarise(NB = n(), NON_RECONNU = mean(!RECONNU_PERE))
HORS_MARIAGE |> group_by(JUMEAUX)    |> summarise(NB = n(), NON_RECONNU = mean(!RECONNU_PERE))
HORS_MARIAGE |> group_by(SEXE)       |> summarise(NB = n(), NON_RECONNU = mean(!RECONNU_PERE))
```

::: note
**Lecture :**

- **Territoire :** 15 % sans reconnaissance en commune rurale, environ 31 % dans les unités urbaines de plus de 20 000 habitants ;
- **Nationalité :** 38 % quand la mère est étrangère, 24 % quand elle est française ;
- **Activité :** 18 % pour les salariées, 36 % pour les mères sans activité, 40 % quand la situation n'est pas déclarée ;
- **Jumeaux :** 31 % contre 26 %. Une naissance multiple, plus lourde à assumer, est moins souvent reconnue ;
- **Sexe de l'enfant :** aucune différence (26 % dans les deux cas).

Les mères les plus fragiles socialement, sans emploi, jeunes, étrangères, sont celles que les pères laissent le plus souvent seules. Ce sont aussi elles qui « transmettent » leur nom.
:::

::: piege
**Activité de la mère : attention au sens de la flèche.** Une mère sans emploi est plus souvent seule, mais une mère seule a aussi plus de mal à garder un emploi. Le tableau montre une **association**, pas une cause.
:::

# Étape 4 : le détail géographique

On ajoute le nom des départements avec une **jointure**.

```r
db_orignom |>
  group_by(DEPNAIS) |>
  summarise(NB            = n(),
            NOM_MERE_SEUL = mean(NOM_MERE_SEUL),
            NON_RECONNU   = mean(FILIATION == "3_Non mariés, non reconnu par le père")) |>
  left_join(INFO_DEPARTEMENTS, by = c("DEPNAIS" = "code_departement")) |>
  select(DEPNAIS, nom_departement, NB, NOM_MERE_SEUL, NON_RECONNU) |>
  arrange(desc(NOM_MERE_SEUL))
```

::: note
**Lecture :** en tête, la Guadeloupe (**60 %**), la Guyane (55 %), la Martinique (50 %) et La Réunion (23 %), où la non-reconnaissance par le père est aussi la plus élevée (de 42 % à 72 %). Viennent ensuite les Ardennes (15 %), la Sarthe (13 %) et les Pyrénées-Orientales (10 %). En triant dans l'autre sens, on trouve la Lozère, le Cantal, la Savoie et les Hauts-de-Seine (autour de 3 %). Les deux colonnes vont ensemble : là où les pères reconnaissent moins, les enfants portent plus souvent le nom de leur mère.
:::

::: piege
Certains départements affichent très peu d'enfants « non reconnus » (moins de 3 % en Lozère ou en Savoie). Est-ce une réalité, ou une différence dans la façon dont les mairies codent la reconnaissance ? Une base administrative reflète aussi **les pratiques de ceux qui la remplissent**.
:::

# Étape 4 : conclure

::: usage
Une conclusion se construit en trois temps :

1. **Les faits** — les chiffres, avec leur unité et leur population ;
2. **L'interprétation** — ce qu'ils signifient ensemble, et ce qu'ils ne disent pas ;
3. **Les limites** — ce qui pourrait fragiliser le résultat.
:::

> En 2021, **6,3 %** des enfants nés en France portent le seul nom de leur mère, 9,1 % le portent seul ou en premier, et 19,2 % d'une manière ou d'une autre. Ces parts n'ont presque pas bougé depuis 2015. Le facteur décisif est la filiation paternelle : **91 %** des enfants qui portent le seul nom de leur mère n'ont pas été reconnus par leur père à la naissance. Quand le père est marié ou a reconnu l'enfant, le seul nom de la mère tombe à **0,7 %**, et ce chiffre ne varie plus selon l'âge de la mère. La non-reconnaissance, elle, est plus fréquente chez les mères jeunes, étrangères, sans emploi, en ville et dans les départements d'outre-mer.
>
> **Interprétation :** le nom de la mère n'est, dans l'immense majorité des cas, **pas un choix** mais la conséquence légale de l'absence du père. Seize ans après la réforme, transmettre son nom reste, pour une mère, d'abord le signe qu'elle élève seule son enfant. Le chiffre de 6 %, souvent cité comme un progrès, mesure en réalité une inégalité : celle de la charge parentale.

::: piege
**Les précautions à écrire noir sur blanc :**

- **La reconnaissance est mal mesurée** : une partie des pères qui ont reconnu l'enfant apparaissent « non reconnus » dans la base. Les écarts entre groupes sont donc sous-estimés.
- **Le choix n'est pas observé** : on observe des situations où il est possible, pas la décision elle-même, ni qui l'a prise dans le couple.
- **La filiation est observée à la naissance** : un père peut reconnaître l'enfant plus tard, et le nom peut alors changer.
- **Les âges sont plafonnés** à 17 et 46 ans ; **les regroupements** sont des choix.
- Un tableau croisé ne contrôle qu'**une variable à la fois**, et une association n'établit pas une **cause**.
:::
