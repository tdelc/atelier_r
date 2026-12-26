---
titre: Créer des variables
resume: mutate(), les variables VRAI / FAUX, if_else(), case_when(), cut() et les calculs par groupe.
partie: Lire une base de données
---

# mutate() : créer une colonne

::: usage
**À quoi ça sert ?** Ajouter une nouvelle colonne calculée à partir des autres. **Le nombre de lignes ne change pas.**

**Écriture :** `BDD <- BDD |> mutate(NOUVELLE_COLONNE = calcul)`
:::

```r
# Un calcul : l'écart d'âge entre les parents
db_nais <- db_nais |>
  mutate(DIFF_AGE = AGEPERE - AGEMERE)

db_nais |>
  filter(DIFF_AGE > 20) |>
  select(AGEMERE, AGEPERE, DIFF_AGE)
```

::: piege
N'oubliez pas le `db_nais <-` au début : sans lui, la colonne est calculée, affichée… et perdue.
:::

# Toujours vérifier une variable créée

On sélectionne les colonnes de départ et la nouvelle colonne, puis on regarde quelques lignes tirées au hasard.

```r
db_nais |>
  select(AGEMERE, AGEPERE, DIFF_AGE) |>
  sample_n(10)
```

::: usage
`sample_n(10)` tire **10 lignes au hasard**. Relancez le code : les lignes changent. C'est mieux que `head()`, qui montre toujours le début de la base.
:::

::: note
Refaites le calcul à la main sur deux ou trois lignes : `AGEPERE` moins `AGEMERE` donne-t-il bien `DIFF_AGE` ? Si oui, le code fait ce que vous vouliez.
:::

# Une variable VRAI / FAUX

Le résultat d'une comparaison est déjà `TRUE` ou `FALSE` : pas besoin de fonction particulière.

```r
# Les parents sont-ils mariés ?
db_nais <- db_nais |>
  mutate(MARIAGE = AMAR != "0000")

# Les parents ont-ils la même situation professionnelle ?
db_nais <- db_nais |>
  mutate(MEME_PROF = SITUATMR == SITUATPR)

# Plusieurs tests combinés : parents mariés, ou reconnaissance du père enregistrée ?
db_nais <- db_nais |>
  mutate(RECON_PERE = AMAR != "0000" | JRECC != "00" | JRECP != "00")

# Vérification
db_nais |>
  select(AMAR, MARIAGE) |>
  sample_n(10)

db_nais |>
  select(SITUATMR, SITUATPR, MEME_PROF) |>
  sample_n(10)
```

::: piege
`MEME_PROF` contient des `NA` : quand la situation d'un des parents est manquante, R ne peut pas dire si elle est identique à celle de l'autre.
:::

# La moyenne d'une variable VRAI / FAUX

```r
db_nais |>
  group_by(AGEMERE) |>
  summarise(PART_RECON_PERE = mean(RECON_PERE))
```

::: usage
**Astuce :** `TRUE` compte 1 et `FALSE` compte 0. La **moyenne** d'une variable VRAI / FAUX donne donc la **proportion** de VRAI ; sa **somme** donne le **nombre** de VRAI.
:::

::: note
**Lecture :** chez les mères de 17 ans ou moins, 40 % des enfants ont des parents mariés ou une reconnaissance du père enregistrée ; la part dépasse 80 % à partir de 25 ans, puis redescend légèrement chez les mères les plus âgées. Attention : une reconnaissance absente du fichier ne veut pas dire que le père est absent.
:::

# if_else() : deux cas possibles

::: usage
**Écriture :** `if_else(condition, valeur_si_vrai, valeur_si_faux)`
:::

```r
db_nais <- db_nais |>
  mutate(PERE_PLUS_AGE = if_else(AGEPERE > AGEMERE, "Oui", "Non"))

db_nais |> group_by(PERE_PLUS_AGE) |> count()
```

# case_when() : plusieurs cas possibles

::: usage
**À quoi ça sert ?** Créer une variable avec **plus de deux** modalités, selon une série de conditions **testées dans l'ordre**.

```
case_when(
  condition_1 ~ "valeur 1",
  condition_2 ~ "valeur 2",
  .default = "valeur pour tous les autres cas"
)
```
:::

```r
# L'origine du nom, en toutes lettres
db_nais <- db_nais |>
  mutate(NOM = case_when(
    ORIGINOM == 1 ~ "Père",
    ORIGINOM == 2 ~ "Mère",
    ORIGINOM == 3 ~ "Père-Mère",
    ORIGINOM == 4 ~ "Mère-Père",
    ORIGINOM == 5 ~ "Autre",
    .default = "Non connu"
  ))

# Vérification : chaque code correspond à un seul libellé
db_nais |> group_by(ORIGINOM, NOM) |> count()
```

# case_when() : la saison de naissance

```r
db_nais <- db_nais |>
  mutate(SNAIS = case_when(
    MNAIS %in% c("01", "02", "03") ~ "Hiver",
    MNAIS %in% c("04", "05", "06") ~ "Printemps",
    MNAIS %in% c("07", "08", "09") ~ "Été",
    MNAIS %in% c("10", "11", "12") ~ "Automne",
    .default = "Erreur"
  ))

# Vérification : chaque mois tombe dans une seule saison
db_nais |> group_by(MNAIS, SNAIS) |> count()
```

::: note
**Astuce :** mettre `.default = "Erreur"` permet de repérer immédiatement les cas qu'on a oublié de prévoir.
:::

# cut() : découper un nombre en classes

::: usage
**Écriture :** `cut(COLONNE, breaks = c(bornes), labels = c(noms des classes))`

- Il faut **une étiquette de moins que de bornes**.
- Par défaut, chaque classe inclut sa borne **droite** : `(20, 30]` va de 21 à 30 ans.
- Une valeur en dehors des bornes devient `NA`.
:::

```r
db_nais <- db_nais |>
  mutate(AGEMERE_CAT = cut(AGEMERE,
                           breaks = c(0, 20, 30, 40, 50),
                           labels = c("20 ans ou moins", "21-30", "31-40", "41-50")))

# Vérification
db_nais |>
  select(AGEMERE, AGEMERE_CAT) |>
  sample_n(10)

# Utilisation : même part (mariage ou reconnaissance enregistrée), par tranche d'âge de la mère
db_nais |>
  group_by(AGEMERE_CAT) |>
  summarise(PART_RECON_PERE = mean(RECON_PERE))
```

# group_by() + mutate() : un calcul dans chaque groupe

Après un `group_by()`, `mutate()` calcule **dans chaque groupe**, mais garde **toutes les lignes** (contrairement à `summarise()`).

```r
db_nais <- db_nais |>
  group_by(ORIGINOM) |>
  mutate(N_ORIGINOM = n(),
         AGE_MEDIAN_ORIGINOM = median(AGEMERE)) |>
  ungroup()

# distinct() : ne garder que les lignes uniques
db_nais |>
  select(ORIGINOM, N_ORIGINOM, AGE_MEDIAN_ORIGINOM) |>
  distinct()
```

::: piege
Ajoutez toujours `ungroup()` après un calcul groupé : sinon, les calculs suivants resteront découpés par groupe, sans que vous le voyiez.
:::

# Où en est notre question ?

On peut maintenant coder « la mère transmet son nom » dans une variable VRAI / FAUX, et la croiser avec `MARIAGE`.

```r
db_nais |>
  filter(!is.na(ORIGINOM)) |>
  mutate(NOM_MERE = ORIGINOM %in% c(2, 3, 4)) |>
  group_by(MARIAGE) |>
  summarise(NB = n(),
            PART_NOM_MERE = mean(NOM_MERE))
```

::: note
**Lecture :** 7 % des enfants de parents mariés portent le nom de leur mère, seul ou accolé, contre 26 % des enfants de parents non mariés. L'écart est net, mais ce n'est pas encore une explication. Nous la chercherons dans la partie « Produire une statistique ».
:::
