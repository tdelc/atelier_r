---
titre: Extrapoler
resume: Tirer un échantillon, lui donner des poids, mesurer l'erreur due au hasard.
partie: Collecter des données
---

# Faire semblant de ne pas savoir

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

Imaginons que l'état civil n'existe pas. Pour savoir combien de mères transmettent leur nom, seul ou accolé, il faudrait leur poser la question. Impossible de les interroger toutes : on en tire quelques-unes au sort.

Nous repartons de `db_orignom`, en gardant les colonnes utiles.

```r
POPULATION <- db_orignom |>
  mutate(OUTRE_MER = DEPNAIS %in% c("971", "972", "973", "974", "976")) |>
  select(DEPNAIS, OUTRE_MER, AGEMERE, AGEMERE_CAT, AGEPERE,
         NATIO_MERE, SEXE, MARIAGE, NOM_MERE_TRANSMIS)

nrow(POPULATION)
100 * mean(POPULATION$NOM_MERE_TRANSMIS)
```

::: note
**La vraie valeur est 19,2 %.** Dans une enquête réelle, personne ne la connaît. Ici, elle va nous servir à vérifier.
:::

Vous n'avez pas à refaire cette préparation : `POPULATION` est déjà chargée dans Découverte, avec son dictionnaire.

# Tirer 1 000 naissances

```r
set.seed(2021)
SONDAGE <- tirer_echantillon(POPULATION, n = 1000)

SONDAGE |> select(NUMERO, POIDS, DEPNAIS, AGEMERE, MARIAGE, NOM_MERE_TRANSMIS)

100 * mean(SONDAGE$NOM_MERE_TRANSMIS)
```

::: usage
**`tirer_echantillon()`** n'existe pas dans R : c'est une fonction écrite pour ce cours. Elle tire `n` lignes au hasard dans une base, et nous verrons qu'elle sait aussi mal faire, exprès. Son code est expliqué en annexe, dans « Écrire une fonction : simuler un sondage ». Pour l'utiliser dans RStudio, copiez-la depuis cette leçon.

**`set.seed()`** fixe le hasard : avec le même nombre, on retrouve le même tirage.
:::

::: note
**Lecture :** 19,6 % dans l'échantillon, 19,2 % dans la population. Avec 1 000 naissances sur 741 291, on n'est pas loin.
:::

# Le poids : combien de naissances je représente

Chaque naissance avait la même chance d'être tirée : 1 000 sur 741 291. Chacune en représente donc 741. C'est son **poids de sondage**.

```r
SONDAGE |>
  summarise(NB_LIGNES     = n(),
            TOTAL_POIDS   = sum(POIDS),
            NOM_TRANSMIS  = sum(POIDS * NOM_MERE_TRANSMIS))

sum(POPULATION$NOM_MERE_TRANSMIS)   # le vrai nombre
```

::: note
**Lecture :** la somme des poids redonne la taille de la population. On estime que 145 293 enfants portent le nom de leur mère. Ils sont en réalité 142 368.
:::

::: usage
**Extrapoler**, c'est additionner des poids au lieu de compter des lignes. Le poids est l'inverse de la probabilité d'être tiré : une chance sur 741, un poids de 741.
:::

# Quand les poids sont différents

Les poids semblent inutiles quand ils sont tous égaux. Ils deviennent indispensables dès que le tirage favorise un groupe, et il y a de bonnes raisons de le faire. Sur 1 000 naissances, on n'en trouverait qu'une cinquantaine en outre-mer, trop peu pour en parler.

Donnons donc aux naissances d'outre-mer **dix fois plus** de chances d'être tirées.

```r
set.seed(2021)
SONDAGE_OM <- tirer_echantillon(POPULATION, n = 1000,
                                tirage = if_else(OUTRE_MER, 1, 0.1))

SONDAGE_OM |>
  group_by(OUTRE_MER) |>
  summarise(NB = n(),
            POIDS = mean(POIDS),
            NOM_TRANSMIS = 100 * mean(NOM_MERE_TRANSMIS))
```

Nous avons maintenant assez de naissances pour décrire l'outre-mer. Mais que devient le chiffre national ?

```r
SONDAGE_OM |>
  summarise(SANS_POIDS = 100 * mean(NOM_MERE_TRANSMIS),
            AVEC_POIDS = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS))
```

::: note
**Lecture :** sans les poids, 26,8 %, très loin des 19,2 %. Avec les poids, 19,1 %. L'outre-mer est surreprésenté dans l'échantillon, et les poids le remettent à sa place.
:::

::: piege
Dans les micro-données d'une enquête, cherchez toujours la **colonne de poids** (souvent `POIDS`, `POND`, `WEIGHT`…). Une moyenne calculée sans elle décrit l'échantillon, pas la population.
:::

# Et si on recommençait ?

Notre échantillon est tombé près de la vérité. Était-ce de la chance ? Tirons-en **200**, tous de 1 000 naissances. La colonne `NUMERO` dit à quel échantillon appartient chaque ligne : il suffit d'un `group_by()`.

```r
set.seed(2021)
REPETITIONS <- tirer_echantillon(POPULATION, n = 1000, replication = 200) |>
  group_by(NUMERO) |>
  summarise(ESTIMATION = 100 * mean(NOM_MERE_TRANSMIS))

# Les accolades réunissent les deux commandes dans un seul graphique
{
  hist(REPETITIONS$ESTIMATION, breaks = 20,
       main = "200 échantillons de 1 000 naissances",
       xlab = "Part estimée (%)", ylab = "Nombre d'échantillons")
  abline(v = 19.2, col = "red", lwd = 3)
}

REPETITIONS |>
  summarise(MOYENNE = mean(ESTIMATION), ECART_TYPE = sd(ESTIMATION),
            MIN = min(ESTIMATION), MAX = max(ESTIMATION))
```

::: note
**Lecture :** les 200 estimations se répartissent autour de la vraie valeur, en rouge. En moyenne, elles tombent juste. Mais prises une à une, elles vont de 16,3 % à 22,3 %.
:::

C'est l'**erreur d'échantillonnage**. Elle est due au seul hasard du tirage, et c'est la seule que l'on sait calculer à l'avance.

# La marge d'erreur

Dans la vraie vie, on n'a qu'un échantillon, pas 200. Mais quand il a été tiré au hasard, une formule donne l'ampleur habituelle de l'erreur.

```r
p <- 0.192
n <- 1000

100 * 1.96 * sqrt(p * (1 - p) / n)
```

::: note
**Lecture :** plus ou moins **2,4 points**. Avec un échantillon qui donne 19,6 %, on écrira « entre 17,2 % et 22,0 % ». C'est l'**intervalle de confiance à 95 %**.
:::

Que veut dire « 95 % » ? Vérifions sur nos 200 échantillons : combien ont un intervalle qui contient la vraie valeur ?

```r
REPETITIONS |>
  mutate(MARGE = 1.96 * sqrt(ESTIMATION * (100 - ESTIMATION) / 1000),
         CONTIENT = abs(ESTIMATION - 19.2) <= MARGE) |>
  count(CONTIENT)
```

::: note
**Lecture :** 187 sur 200, soit 94 %, tout près des 95 % annoncés. Les 13 autres se trompent, sans que rien ne le signale à la personne qui a fait l'enquête.
:::

::: piege
Cette formule suppose un tirage **aléatoire simple** et **sans non-réponse**. Elle ne mesure que le hasard. Les autres erreurs, celles de la prochaine leçon, n'y sont pas.
:::

# Faut-il un plus grand échantillon ?

Avant d'exécuter, pariez : pour diviser l'erreur par deux, faut-il deux fois plus de monde ?

```r
set.seed(2021)
bind_rows(
  tirer_echantillon(POPULATION, n = 250,  replication = 200) |> mutate(TAILLE = 250),
  tirer_echantillon(POPULATION, n = 1000, replication = 200) |> mutate(TAILLE = 1000),
  tirer_echantillon(POPULATION, n = 2000, replication = 200) |> mutate(TAILLE = 2000)
) |>
  group_by(TAILLE, NUMERO) |>
  summarise(ESTIMATION = 100 * mean(NOM_MERE_TRANSMIS)) |>
  group_by(TAILLE) |>
  summarise(MOYENNE = mean(ESTIMATION),
            MARGE   = 1.96 * sd(ESTIMATION))
```

::: note
**Lecture :** la marge passe de 5,0 points avec 250 personnes à 2,2 avec 1 000. Il faut **environ quatre fois** plus de monde pour diviser l'erreur par deux. Au-delà de quelques milliers, chaque point gagné coûte très cher.
:::

::: usage
**À vous !** Et si la population est plus petite ? Tirez 200 échantillons de 1 000 naissances dans le seul département du Nord : `POPULATION |> filter(DEPNAIS == "59")`. La marge est-elle bien plus faible que pour toute la France ?
:::

::: note cache Réponse
```
POPULATION |>
  filter(DEPNAIS == "59") |>
  tirer_echantillon(n = 1000, replication = 25) |>
  group_by(NUMERO) |>
  summarise(ESTIMATION = 100 * mean(NOM_MERE_TRANSMIS)) |>
  summarise(MARGE = 1.96 * sd(ESTIMATION))
```
Non : environ 2 points, presque autant que pour toute la France. Le Nord compte 32 000 naissances, vingt-trois fois moins. Pourtant, ce qui compte est la **taille de l'échantillon**, pas celle de la population (sauf quand on interroge une grande partie de celle-ci). Un sondage régional coûte donc à peu près aussi cher qu'un sondage national.
:::

# Les petits groupes

Un sondage de 1 000 personnes est précis pour l'ensemble, beaucoup moins pour les sous-groupes.

```r
SONDAGE |>
  group_by(AGEMERE_CAT) |>
  summarise(NB = n(), PART = 100 * mean(NOM_MERE_TRANSMIS)) |>
  mutate(MARGE = 1.96 * sqrt(PART * (100 - PART) / NB))
```

::: piege
Chez les mères de 19 ans ou moins, le tableau repose sur 15 naissances, et la marge est de 25 points. C'est pourtant ce que l'on fait quand on commente « le vote des 18-24 ans » dans un sondage de 1 000 personnes : ils sont une centaine, et la marge approche 10 points.
:::

::: usage
**À retenir :** la marge d'erreur annoncée vaut pour l'échantillon entier. Dès qu'on parle d'un sous-groupe, demandez combien de personnes il contient.
:::
