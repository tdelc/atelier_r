---
titre: Comparer des groupes et des années
resume: Étape 4 - le chiffre de départ, puis sa comparaison entre sous-populations et dans le temps.
partie: Produire une statistique
---

# Étape 4 : le chiffre de départ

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

Une analyse part d'un premier chiffre. Il servira peut-être d'introduction à votre texte, ou il sera celui qui convaincra votre collectif de se mobiliser. Pas besoin ici de grand calcul ni de multiples sous-populations.

Avant d'exécuter ce code, pensez à dire à voix haute votre préjugé : quelle part des enfants porte le nom de leur mère ? Cela vous aidera dans l'analyse.

```r
db_orignom |>
  summarise(NB_NAISSANCES     = n(),
            NOM_MERE_SEUL     = mean(NOM_MERE_SEUL),
            NOM_MERE_PREMIER  = mean(NOM_MERE_PREMIER),
            NOM_MERE_TRANSMIS = mean(NOM_MERE_TRANSMIS))
```

::: note
**Lecture :** en 2021, **6,3 %** des enfants portent le seul nom de leur mère, **9,1 %** le portent seul ou en premier, **19,2 %** le portent d'une manière ou d'une autre. Quatre enfants sur cinq portent le seul nom du père, seize ans après l'entrée en vigueur de la loi.
:::

Ce chiffre ne dit rien des raisons. Pour avancer, il faut le **comparer**.

# Quel croisement pour quelles variables ?

Nous avons d'un côté l'**indicateur**, ce que l'on veut expliquer, et de l'autre une **variable explicative**, celle qui pourrait jouer un rôle. La méthode dépend du type de chacune.

![Quatre façons de croiser un indicateur et une variable explicative, selon leur type](images/croiser_variables.svg){width=92%}

::: note
Notre indicateur, « la mère transmet son nom », est un VRAI / FAUX, donc catégoriel. Cette leçon commence par la case en haut à gauche, la suivante passe aux trois autres.
:::

# Comparer des sous-populations

L'idée est de calculer le même indicateur dans plusieurs sous-groupes. En statistique publique, on parle souvent de *breakdown*, ou de ventilation. La définition est la même, la source aussi : la comparaison est directe.

```r
db_orignom |>
  group_by(FILIATION) |>
  summarise(NB = n(),
            NOM_MERE_SEUL     = mean(NOM_MERE_SEUL),
            NOM_MERE_PREMIER  = mean(NOM_MERE_PREMIER),
            NOM_MERE_TRANSMIS = mean(NOM_MERE_TRANSMIS))
```

::: note
**Lecture :** le seul nom de la mère est porté par **0,4 %** des enfants de parents mariés, **0,9 %** des enfants reconnus par leur père, et **34,9 %** des enfants sans reconnaissance enregistrée.
:::

::: piege
**« Sans reconnaissance enregistrée » ne veut pas dire « sans père ».** Dans ce groupe, 52 % des enfants portent le nom du père seul, et 13 % les deux noms. On peut écrire que le seul nom de la mère se transmet surtout hors mariage et sans reconnaissance du père enregistrée, mais pas compter les pères absents.
:::

# Retourner la question

Nous venons de calculer un pourcentage en ligne. Calculons celui en colonne : **parmi** les enfants qui portent le seul nom de leur mère, quelle est la situation des parents ?

```r
db_orignom |>
  filter(NOM_MERE_SEUL) |>
  count(FILIATION) |>
  mutate(PCT = 100 * n / sum(n))
```

::: note
**Lecture :** pour **91 %** d'entre eux, les parents ne sont pas mariés et aucune reconnaissance du père n'est enregistrée. Dans cette situation, si le père n'a pas établi sa filiation, la loi impose le nom de la mère. Le chiffre de 6,3 % ne mesure donc pas une conquête de l'égalité.
:::

# Là où le choix existe

Regardons maintenant les enfants dont la filiation est établie avec le père, par le mariage ou la reconnaissance. Là, les parents pouvaient choisir.

```r
db_orignom |>
  filter(FILIATION != "3_Sans reconnaissance enregistrée") |>
  summarise(NB = n(),
            NOM_PERE_SEUL     = mean(NOM == "Père"),
            NOM_MERE_SEUL     = mean(NOM_MERE_SEUL),
            NOM_MERE_PREMIER  = mean(NOM_MERE_PREMIER),
            NOM_MERE_TRANSMIS = mean(NOM_MERE_TRANSMIS))
```

::: note
**Lecture :** sur 619 475 naissances, le seul nom de la mère tombe à **0,7 %**, et **86 %** des enfants portent le seul nom du père. Quand la mère transmet son nom, c'est presque toujours accolé à celui du père, et le plus souvent en second.
:::

Changer la population a complètement changé l'histoire. C'est pour cela qu'il faut toujours écrire de qui l'on parle.

# Bien lire une comparaison

::: etape
1. **Regardez les effectifs**, la colonne `NB`. Une part calculée sur 40 personnes bouge beaucoup pour un ou deux cas.
2. **Donnez les deux niveaux**, pas seulement l'écart.
3. **Gardez la même définition** pour tous les groupes.
4. **Demandez-vous qui est dans chaque groupe.** Deux groupes diffèrent rarement sur une seule chose.
:::

::: piege
**« Cette différence est-elle significative ? »** Vous rencontrerez cette question. Un test de significativité sert à savoir si un écart observé dans un **échantillon** peut venir du hasard du tirage. Ici, nous avons presque toutes les naissances de 2021 : il n'y a pas de tirage.

Avec une enquête, la question se pose vraiment. Mais la réponse suppose un échantillon tiré au hasard, ce qui est rarement le cas des sondages d'opinion politiques en ligne. Les marges d'erreur qu'ils affichent tiennent alors surtout de l'argument d'autorité. Et un écart « significatif » peut être minuscule et sans intérêt.
:::

# Comparer des années

Techniquement, c'est la même chose : l'année devient la variable de groupe. Mais la collecte n'est pas la même d'une année à l'autre, et la population change aussi.

`db_nais` ne contient que 2021. Voici les chiffres publiés par l'INSEE, recopiés à la main dans un petit tableau avec `tibble()` :

```r
NOM_ANNEES <- tibble(
  ANNEE     = c(2014, 2017, 2021, 2025),
  PERE      = c(83.0, 82.4, 80.6, 77.9),
  MERE      = c( 6.5,  6.2,  6.3,  6.8),
  PERE_MERE = c( 8.0,  8.7, 10.1, 11.4),
  MERE_PERE = c( 2.2,  2.5,  2.8,  3.7)
)

NOM_ANNEES |>
  mutate(DOUBLE_NOM = PERE_MERE + MERE_PERE)
```

::: note
**Lecture :** entre 2014 et 2025, le seul nom du père recule de 5 points. Ce n'est pas le seul nom de la mère qui progresse, il reste entre 6 et 7 %. C'est le **double nom** : de 10 % à 15 % des naissances.
:::

::: usage
**Source :** S. El Atifi, [En 2025, 15 % des nouveau-nés portent les noms de leurs deux parents](https://www.insee.fr/fr/statistiques/9022610), *Insee Première* n° 2119, juillet 2026, figure 1.
:::

# Les pièges d'une comparaison dans le temps

::: etape
1. **La mesure a-t-elle changé ?** Le bulletin de naissance a été rénové en 2023, et les couples de femmes y sont mieux pris en compte. C'est la même question que les ruptures de série d'Eurostat.
2. **La population a-t-elle changé ?** Si les naissances hors mariage deviennent plus fréquentes, le nom de la mère progresse, même si aucun couple ne change d'avis.
3. **Le point de départ est-il choisi ?** En comparant 2017 à 2025, le seul nom de la mère « augmente ». En comparant 2020 (6,9 %) à 2025 (6,8 %), il « baisse ». Regardez toute la série.
4. **Part ou nombre ?** Le nombre de naissances diminue : une part peut augmenter sans que le nombre d'enfants concernés suive.
:::

::: usage
**À vous !** Comparez les trois indicateurs selon la situation professionnelle de la mère (`SIT_MERE`). Les trois définitions racontent-elles la même chose ?
:::

::: note cache Réponse
Les mères sans activité transmettent leur nom **seul** beaucoup plus souvent (13,2 %) que les salariées (3,8 %) et les non salariées (3,2 %). Pour le nom transmis **d'une manière ou d'une autre**, l'écart est plus faible : 23,3 %, 17,8 % et 19,1 %. Les mères sans activité transmettent en fait moins souvent un double nom.
:::
