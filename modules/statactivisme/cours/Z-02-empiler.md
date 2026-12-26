---
titre: Empiler des bases
resume: Réunir les dix fichiers de naissances de l'INSEE, de 2014 à 2023, malgré leurs différences de format et de contenu.
partie: Annexe
fil_rouge: Les mères transmettent-elles plus souvent leur nom qu'il y a dix ans ?
---

# Une année ne suffit pas

`db_nais` contient les naissances de 2021. Elle dit combien de mères transmettent leur nom cette année-là, mais pas si la situation change. Pour cela, il faut plusieurs années, donc plusieurs fichiers à mettre les uns **sous** les autres : c'est ce qu'on appelle **empiler**.

L'INSEE publie un fichier de naissances par an. Entre 2014 et 2023, il a changé de format, de noms de colonnes, de variables, et parfois de codage sans changer le nom de la variable. Les premiers problèmes provoquent des erreurs dans R. Les derniers non : le code fonctionne, et le résultat est faux.

::: usage
**Empiler ou fusionner ?** Empiler ajoute des **lignes** : d'autres naissances. Fusionner ajoute des **colonnes** : d'autres informations sur les mêmes naissances.
:::

# Dix années, deux formats

| Année | Fichier | Lignes | Colonnes | Page de l'INSEE |
|---|---|---|---|---|
| 2014 | `nais2014.dbf` | 819 388 | 32 | [2014](https://www.insee.fr/fr/statistiques/2114964?sommaire=2114983) |
| 2015 | `nais2015.dbf` | 798 948 | 32 | [2015](https://www.insee.fr/fr/statistiques/2406436?sommaire=2406457) |
| 2016 | `nais2016.dbf` | 783 640 | 32 | [2016](https://www.insee.fr/fr/statistiques/3051485?sommaire=3051496) |
| 2017 | `nais2017.dbf` | 769 553 | 32 | [2017](https://www.insee.fr/fr/statistiques/3596190?sommaire=3596198) |
| 2018 | `Nais2018.csv` | 758 590 | 32 | [2018](https://www.insee.fr/fr/statistiques/4215180?sommaire=4215184) |
| 2019 | `FD_NAIS_2019.csv` | 753 383 | 32 | [2019](https://www.insee.fr/fr/statistiques/4768335?sommaire=4768339) |
| 2020 | `FD_NAIS_2020.csv` | 735 196 | 32 | [2020](https://www.insee.fr/fr/statistiques/5419785?sommaire=5419788) |
| 2021 | `FD_NAIS_2021.csv` | 742 052 | 32 | [2021](https://www.insee.fr/fr/statistiques/6652024) |
| 2022 | `FD_NAIS_2022.csv` | 725 997 | **14** | [2022](https://www.insee.fr/fr/statistiques/7708070) |
| 2023 | `FD_NAIS_2023.csv` | 677 803 | **14** | [2023](https://www.insee.fr/fr/statistiques/8285987) |

Le `.dbf` (dBase) est un vieux format de base de données. Il se lit avec `read.dbf()`, du paquet foreign, installé avec R.

::: etape
Les imports de cette leçon sont à lancer dans **RStudio** ; les résultats affichés sont ceux que vous devez obtenir. Pour les refaire :

1. Téléchargez les dix fichiers (dBase jusqu'en 2017, CSV ensuite).
2. Décompressez-les dans un même dossier, ici `naissances`. Le nom des fichiers peut différer un peu de ceux du tableau.
3. Gardez aussi le dictionnaire (« Liste des variables ») de chaque année. Il va servir.
:::

# bind_rows() : les noms doivent être identiques

`bind_rows()` associe les colonnes d'après leur **nom**. Voici quatre naissances, écrites comme dans les fichiers de 2017 et de 2018 :

```r
nais_a <- tibble(anais = c(2017, 2017), agemere = c(34, 28))
nais_b <- tibble(ANAIS = c(2018, 2018), AGEMERE = c(37, 41))

bind_rows(nais_a, nais_b)
```

Pour R, `agemere` et `AGEMERE` sont deux colonnes différentes. Il n'y a pas d'erreur, mais deux fois trop de colonnes, à moitié vides. Il faut d'abord harmoniser les noms :

```r
nais_a <- nais_a |> rename(ANAIS = anais, AGEMERE = agemere)

bind_rows(nais_a, nais_b)
```

::: usage
Avec 32 colonnes, on ne les renomme pas une par une : `rename_with(toupper)` met tous les noms en majuscules.
:::

# Les types doivent être compatibles

Essayons avec les vrais fichiers de 2017 et de 2018.

```r norun
library(tidyverse)
library(foreign)   # pour read.dbf()

nais_2017 <- read.dbf("naissances/nais2017.dbf") |> rename_with(toupper)
nais_2018 <- read_csv2("naissances/Nais2018.csv")

bind_rows(nais_2017, nais_2018)
```

```
Error in `bind_rows()`:
! Can't combine `..1$SEXE` <factor<6ab52>> and `..2$SEXE` <double>.
```

`read.dbf()` a lu `SEXE` comme un **facteur** (une variable catégorielle), et `read_csv2()` comme un nombre. R refuse de choisir. On est tenté de convertir le facteur avec `as.numeric()`. Regardez ce que cela donne sur quatre âges :

```r
ages <- factor(c("31", "25", "31", "40"))

as.numeric(ages)
```

::: piege
`as.numeric()` appliqué à un facteur ne renvoie pas la valeur, mais son **rang** dans la liste des modalités. Sur le fichier de 2017, l'âge moyen des mères serait de 14,8 ans au lieu de 30,8. Ici, l'erreur saute aux yeux. Sur un code de 1 à 4, elle passerait inaperçue.
:::

La solution est de tout lire en **texte**, d'empiler, puis de convertir en nombres les colonnes avec lesquelles on calcule :

- `read.dbf(…, as.is = TRUE)` garde le texte au lieu de créer des facteurs ;
- `read_csv2(…, col_types = cols(.default = col_character()))` lit toutes les colonnes en texte.

# Comparer les colonnes avant d'empiler

Le fichier perd plus de la moitié de ses colonnes en 2022. `setdiff(a, b)` donne ce qui est dans `a` mais pas dans `b`.

```r norun
nais_2022 <- read_csv2("naissances/FD_NAIS_2022.csv")
nais_2023 <- read_csv2("naissances/FD_NAIS_2023.csv")

setdiff(names(nais_2018), names(nais_2022))   # disparues en 2022
setdiff(names(nais_2022), names(nais_2023))   # disparues en 2023
setdiff(names(nais_2023), names(nais_2022))   # apparues en 2023
```

```
 [1] "AGEPERE"  "AGEXACTP" "AMAR"     "ARECC"    "ARECM"    "ARECP"    "DMARNAIS" "DURECEVP"
 [9] "INDLNP"   "INDNATP"  "JRECC"    "JRECM"    "JRECP"    "MRECC"    "MRECM"    "MRECP"
[17] "SITUATMR" "SITUATPR"

[1] "ACCOUCHR" "DEPDOM"   "ORIGINOM" "TUCOM"    "TUDOM"

[1] "REGNAIS"   "GAGPOM"    "GAGEXAPOM" "DEPDOMM"   "REGDOMM"
```

En 2022, tout ce qui concerne le père, le mariage, la reconnaissance et la situation professionnelle disparaît. L'INSEE signale que la rénovation des bulletins d'état civil a dégradé la qualité des informations sur le couple et sur le second parent. En 2023, c'est au tour de l'origine du nom.

::: note cache À vous ! `DEPDOM` et `DEPDOMM`, `AGEPERE` et `GAGPOM` : peut-on renommer l'une comme l'autre ?
**`DEPDOM` et `DEPDOMM` : oui.** Les deux contiennent le département de domicile de la mère. Seul le code `99` change un peu : en 2023, il réunit l'étranger et les collectivités d'outre-mer. Cela concerne moins d'une centaine de naissances par an.

**`AGEPERE` et `GAGPOM` : non.** `AGEPERE` est l'âge du père, année par année. `GAGPOM` est une tranche d'âge (`30` = de 30 à 34 ans), et elle concerne le **second parent**, père ou mère qui n'a pas accouché. On pourrait regrouper `AGEPERE` en tranches, pas retrouver l'âge exact à partir de `GAGPOM`.

Le dictionnaire de chaque année permet de trancher, pas la ressemblance entre les noms.
:::

# Lire et empiler les dix fichiers

Dix fichiers de 700 000 lignes prennent beaucoup de mémoire : on garde seulement les colonnes utiles. La base obtenue occupe quand même environ 500 Mo. `map()` applique le même traitement à chaque fichier de la liste.

```r norun
variables <- c("ANAIS", "DEPNAIS", "DEPDOM", "DEPDOMM", "AGEMERE",
               "INDLNM", "ORIGINOM", "AMAR", "TUCOM", "SITUATMR")

# 2014 à 2017 : dBase, noms en minuscules
fichiers_dbf <- list.files("naissances", pattern = "\\.dbf$", full.names = TRUE)

nais_dbf <- fichiers_dbf |>
  map(\(f) read.dbf(f, as.is = TRUE) |>
        rename_with(toupper) |>
        select(any_of(variables))) |>
  bind_rows()

# 2018 à 2023 : CSV, tout en texte
fichiers_csv <- list.files("naissances", pattern = "\\.csv$", full.names = TRUE)

nais_csv <- fichiers_csv |>
  map(\(f) read_csv2(f, col_types = cols(.default = col_character())) |>
        select(any_of(variables))) |>
  bind_rows()

# Une seule base
db_10ans <- bind_rows(nais_dbf, nais_csv) |>
  as_tibble() |>
  mutate(DEPDOM = coalesce(DEPDOM, DEPDOMM),   # DEPDOM, ou DEPDOMM s'il est vide
         ANAIS = as.numeric(ANAIS),
         AGEMERE = as.numeric(AGEMERE)) |>
  select(-DEPDOMM)

dim(db_10ans)
```

```
[1] 7564550       9
```

::: usage
- `any_of(variables)` prend les colonnes qui existent et ignore les autres, sans erreur. C'est ce qu'il faut ici, puisque la liste change selon l'année. Vérifiez donc l'orthographe : une faute de frappe ne sera pas signalée.
- Les codes (`INDLNM`, `ORIGINOM`…) restent en texte : on écrira `INDLNM == "1"`.
:::

# Vérifier : les lignes et les colonnes vides

Chaque année doit avoir autant de lignes que l'INSEE en annonce. Regardons en même temps la part de valeurs manquantes.

```r norun
db_10ans |>
  group_by(ANAIS) |>
  summarise(NB = n(),
            NA_AGEMERE = mean(is.na(AGEMERE)),
            NA_ORIGINOM = mean(is.na(ORIGINOM)),
            NA_AMAR = mean(is.na(AMAR)))
```

```
# A tibble: 10 × 5
   ANAIS     NB NA_AGEMERE NA_ORIGINOM NA_AMAR
   <dbl>  <int>      <dbl>       <dbl>   <dbl>
 1  2014 819388          0    0.000430       0
 2  2015 798948          0    0.000564       0
 3  2016 783640          0    0.000536       0
 4  2017 769553          0    0.000538       0
 5  2018 758590          0    0.000786       0
 6  2019 753383          0    0.000876       0
 7  2020 735196          0    0.000989       0
 8  2021 742052          0    0.00103        0
 9  2022 725997          0    0.000955       1
10  2023 677803          0    1              1
```

::: note
**Lecture :** les effectifs sont ceux des pages de l'INSEE. Une part de `NA` égale à 1 signale une colonne absente du fichier de cette année-là. On pourra suivre l'origine du nom jusqu'en 2022, et le mariage jusqu'en 2021.
:::

::: note cache À vous ! L'INSEE annonce 818 565 naissances en 2014, et le fichier en contient 819 388. Pourquoi ?
Ce n'est pas le même territoire. Le fichier de 2014 contient aussi les naissances de Saint-Pierre-et-Miquelon (`975`), Saint-Barthélemy (`977`) et Saint-Martin (`978`), retirées des fichiers à partir de 2015.

```
db_10ans |>
  filter(!DEPNAIS %in% c("975", "977", "978")) |>
  count(ANAIS)
```

Ce filtre retire 823 naissances, toutes en 2014 : on retrouve exactement 818 565. Les résultats de la suite les gardent, car elles ne changent pas les pourcentages. Pour publier un effectif, il faudrait les retirer.
:::

# Même nom, autre contenu : INDLNM

`INDLNM` est le lieu de naissance de la mère. La colonne est présente dans les dix fichiers, avec le même nom. Selon les dictionnaires de l'INSEE, de 2014 à 2023, `1` = France métropolitaine, `2` = département d'outre-mer (DOM), `3` = collectivité d'outre-mer (COM), `4` = étranger.

```r norun
db_10ans |>
  count(ANAIS, INDLNM) |>
  pivot_wider(names_from = INDLNM, values_from = n)
```

```
# A tibble: 10 × 5
   ANAIS    `1`   `2`    `3`    `4`
   <dbl>  <int> <int>  <int>  <int>
 1  2014 612324 27127   5663 174274
 2  2015 590702 26360   5873 176013
 3  2016 572277 26309   6188 178866
 4  2017 557304 25816   6052 180381
 5  2018 545278 25983   6348 180981
 6  2019 535090 32253    947 185093
 7  2020 524035 32237   1057 177867
 8  2021 533752 33330   1085 173885
 9  2022 514160 33786   1264 176787
10  2023 469767 33605 174431     NA
```

Prenez le temps de lire ce tableau, colonne par colonne.

::: piege cache À vous ! Quelles sont les deux ruptures ?
**En 2023, le code `4` n'existe plus**, et le code `3` passe d'un millier à 174 431. Les mères nées à l'étranger et dans une COM sont manifestement réunies dans le code `3`, alors que le dictionnaire de 2023 décrit toujours quatre modalités. Avec `filter(INDLNM == "4")`, il n'y aurait plus aucune mère née à l'étranger en France.

**En 2019, les mères nées dans un DOM augmentent de 24 %** (de 25 983 à 32 253), pendant que celles nées dans une COM passent de 6 348 à 947. Les données permettent de comprendre : parmi les naissances à Mayotte, 2 019 mères étaient nées « dans une COM » en 2018, et une seule en 2019. Mayotte est un DOM depuis 2011, mais les mères qui y sont nées n'ont été comptées dans les DOM qu'à partir de 2019. Nous n'avons pas trouvé ce changement dans la documentation.

Dans les deux cas, ce n'est pas la population qui a changé, mais le classement.
:::

# D'autres ruptures à trouver

Voici deux autres variables. À chaque fois, posez-vous la question : est-ce la société qui change, ou la mesure ?

```r norun
db_10ans |>
  filter(ANAIS <= 2021) |>
  count(ANAIS, SITUATMR) |>
  pivot_wider(names_from = SITUATMR, values_from = n)
```

```
# A tibble: 8 × 5
  ANAIS     ND    NS      S   `NA`
  <dbl>  <int> <int>  <int>  <int>
1  2014  66016 19102 571620 162650
2  2015 158268 18711 482227 139742
3  2016 158863 19032 467375 138370
4  2017 152620 19420 464045 133468
5  2018 139261 19978 470209 129142
6  2019 144063 20139 459368 129813
7  2020 156156 19671 434135 125234
8  2021 173126 21509 426005 121412
```

::: piege cache À vous ! Les mères salariées ont-elles perdu leur emploi en 2015 ?
Non. Elles passent de 571 620 à 482 227, mais les situations **non déclarées** (`ND`) passent de 66 016 à 158 268 la même année. C'est la qualité de la réponse qui a changé, pas l'emploi. Comparer 2014 à 2021 donnerait une chute spectaculaire du travail des mères, que ces données ne permettent pas de démontrer.
:::

```r norun
db_10ans |>
  filter(ANAIS <= 2022) |>
  count(ANAIS, TUCOM) |>
  pivot_wider(names_from = TUCOM, values_from = n)
```

```
# A tibble: 9 × 4
  ANAIS      M      P  `NA`
  <dbl>  <int>  <int> <int>
1  2014 356795 460687  1906
2  2015 343513 453408  2027
3  2016 332818 448874  1948
4  2017 320759 446740  2054
5  2018 315528 441194  1868
6  2019 310596 441049  1738
7  2020 306877 427040  1279
8  2021 317470 423444  1138
9  2022    101 724748  1148
```

::: piege cache À vous ! Que s'est-il passé dans les communes de moins de 10 000 habitants (`M`) en 2022 ?
Il n'y reste que 101 naissances, contre 317 470 l'année précédente. Dans le fichier de 2022, presque toutes les mères sont classées dans une commune de 10 000 habitants ou plus (`P`), y compris celles qui vivent dans une commune rurale d'après `TUDOM`. C'est très probablement une erreur du fichier. Le dictionnaire n'en dit rien.

`TUCOM` n'est donc pas utilisable en 2022. Même un fichier officiel peut contenir une erreur.
:::

# Décider quoi faire de chaque rupture

| Situation | Décision | Exemple |
|---|---|---|
| Même contenu, autre nom | renommer | `DEPDOMM` devient `DEPDOM` |
| Codes découpés autrement | regrouper jusqu'à ce que toutes les années soient comparables | `INDLNM` : métropole ou non |
| Variable absente certaines années | réduire la période | `ORIGINOM` : 2014 à 2022 |
| Valeurs fausses une année | écarter cette année | `TUCOM` en 2022 |
| Définition ou mesure différente | ne pas comparer, ou signaler la rupture | `SITUATMR` avant et après 2015 ; `TUDOM`, qui passe des unités urbaines de 2010 à celles de 2017 dans le fichier de 2020 |

Pour `INDLNM`, le code `1` est le seul qui garde le même sens pendant dix ans :

```r norun
db_10ans <- db_10ans |>
  mutate(MERE_METROPOLE = INDLNM == "1")

db_10ans |>
  group_by(ANAIS) |>
  summarise(PART_METROPOLE = mean(MERE_METROPOLE))
```

```
# A tibble: 10 × 2
   ANAIS PART_METROPOLE
   <dbl>          <dbl>
 1  2014          0.747
 2  2015          0.739
 3  2016          0.730
 4  2017          0.724
 5  2018          0.719
 6  2019          0.710
 7  2020          0.713
 8  2021          0.719
 9  2022          0.708
10  2023          0.693
```

::: note
On perd en détail ce qu'on gagne en comparaison. Écrivez chaque décision dans votre script, en commentaire : quelqu'un vous demandera pourquoi votre chiffre n'est pas celui d'un autre.
:::

# Réponse : qui transmet son nom ?

`ORIGINOM` a le même codage de 2014 à 2022. On peut enfin répondre à la question.

```r norun
db_10ans |>
  filter(!is.na(ORIGINOM)) |>
  group_by(ANAIS) |>
  summarise(NOM_MERE_SEULE = mean(ORIGINOM == "2"),
            DEUX_NOMS = mean(ORIGINOM %in% c("3", "4")),
            NOM_PERE_SEUL = mean(ORIGINOM == "1"))
```

```
# A tibble: 9 × 4
  ANAIS NOM_MERE_SEULE DEUX_NOMS NOM_PERE_SEUL
  <dbl>          <dbl>     <dbl>         <dbl>
1  2014         0.0652     0.103         0.830
2  2015         0.0635     0.106         0.829
3  2016         0.0628     0.109         0.827
4  2017         0.0621     0.112         0.825
5  2018         0.0622     0.116         0.821
6  2019         0.0663     0.118         0.815
7  2020         0.0689     0.119         0.811
8  2021         0.0631     0.129         0.807
9  2022         0.0659     0.136         0.795
```

::: note
**Lecture :** en 2014, 83 % des enfants recevaient le nom du père seul ; en 2022, ils sont encore 79 %. La hausse vient des doubles noms, de 10 % à 14 %. Le nom de la mère seule reste autour de 6 à 7 %.
:::

La réponse est oui, mais lentement : la part des enfants qui portent le nom de leur mère, seul ou accolé, passe de 17 % à 20 % en huit ans.

::: note cache À vous ! Est-ce parce que les parents se marient moins ?
Les enfants de parents non mariés portent plus souvent le nom de leur mère, et ils sont de plus en plus nombreux : 58,5 % des naissances en 2014, 63,5 % en 2021. Cela pourrait suffire à expliquer la hausse. Pour le vérifier, on calcule la part **dans chaque groupe** :

```
db_10ans |>
  filter(!is.na(ORIGINOM), ANAIS <= 2021) |>
  group_by(ANAIS, MARIAGE = AMAR != "0000") |>
  summarise(PART_NOM_MERE = mean(ORIGINOM %in% c("2", "3", "4"))) |>
  pivot_wider(names_from = MARIAGE, values_from = PART_NOM_MERE)
```

De 2014 à 2021, la part passe de 4,7 % à 6,7 % chez les parents mariés, et de 25,4 % à 26,4 % chez les autres. Elle augmente donc dans les deux groupes : le recul du mariage explique une partie de la hausse, pas tout.
:::

# Mémo : empiler des fichiers

::: etape
1. **Lire les dictionnaires** de toutes les années, pas seulement du dernier fichier.
2. **Comparer les noms** de colonnes : `names()`, `setdiff()`, `rename_with(toupper)`.
3. **Tout lire en texte**, et ne garder que les colonnes utiles.
4. **Empiler** avec `bind_rows()`, puis convertir les nombres.
5. **Compter les lignes par année** et comparer aux chiffres publiés.
6. **Croiser chaque variable avec l'année**, et chercher les sauts : `count(ANAIS, VARIABLE)`.
7. **Décider** pour chaque rupture : renommer, regrouper, réduire la période, écarter ou signaler.
:::

Une fois la base prête, enregistrez-la pour ne pas tout relire :

```r norun
saveRDS(db_10ans, "db_10ans.rds")
```

::: piege
Un saut d'une année à l'autre est d'abord suspect. Avant d'annoncer « +24 % en un an », vérifiez que ce n'est pas la définition qui a bougé.
:::
