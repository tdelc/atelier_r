---
titre: Explorer une variable
resume: Les fonctions de R base pour regarder une colonne - summary(), hist(), table(), mean(), quantile().
partie: Lire une base de données
---

# Les fonctions de R base

Chaque variable peut (et doit) être analysée séparément en premier lieu, pour vérifier sa définition, si elle a bien été renseignée et s'il y a des incohérences. Cette leçon présente quelques fonctions simples à utiliser directement sur les colonnes.

Ces fonctions existent sans charger de paquet. La plupart travaillent sur **une colonne** (un vecteur), qu'on désigne avec `$`, et non sur un tableau entier : on ne les enchaîne pas avec les verbes du tidyverse, que nous verrons à partir de la leçon suivante.

| Je veux… | Fonction |
|---|---|
| un résumé d'une variable numérique | `summary(BDD$COL)` |
| voir sa distribution | `hist(BDD$COL)` |
| compter les modalités d'une variable catégorielle | `table(BDD$COL)` |
| un indicateur précis | `mean()`, `median()`, `quantile()`… |

::: note
Pour chaque résultat obtenu avec ces fonctions, demandez-vous toujours "est-ce que mon résultat est crédible ?". À partir de vos propres connaissances ou d'une recherche sur Internet, vous devez confronter ce que vous avez obtenu pour confirmer que votre code est exact, et ensuite avancer dans l'analyse.
:::

# summary() : résumé d'une variable numérique

```r
summary(db_nais$AGEMERE)
```

::: usage
`summary()` affiche en une commande le minimum, les quartiles, la médiane, la moyenne et le maximum. Pratique pour **vérifier** une variable qu'on vient de créer.
:::

Néanmoins, lorsqu'on regarde les actualités sur l'âge des mères en France, on lit souvent un chiffre plus bas : 28,5 ans en 2015, d'après l'INSEE (https://www.insee.fr/fr/statistiques/2668280). Pourquoi la moyenne est-elle ici d'un peu plus de 31 ans ?

::: note cache Réponse
Ici, on ne parle pas de l'âge de la mère lors de la première naissance, mais de l'âge des mères pour toutes les naissances de 2021. Ce sont deux indicateurs totalement différents.
:::

::: piege
`summary()` porte sur **toute** la colonne : impossible de filtrer avant. Pour la médiane de l'âge des mères en Loire-Atlantique, il faut passer par les verbes `filter()` puis `summarise()`, présentés dans les leçons suivantes.
:::

# hist() : la distribution

```r
hist(db_nais$AGEMERE)
```

La distribution de l'âge de la mère a une forme *en cloche* : peu de naissances avant 20 ou 25 ans, une croissance jusqu'à un pic à 31 ans, puis une décroissance jusqu'à 46 ans.

::: usage
**À vous !** Modifiez ce code dans Découverte et tracez la distribution de l'âge des pères. Que remarquez-vous ?
:::

# hist() et summary() pour détecter les anomalies

```r
summary(db_nais$AGEPERE)
hist(db_nais$AGEPERE)
```

Remarquez le **pic à droite**, sur la dernière barre : il y aurait autant de pères de 46 ans que de pères de 35 ans ? C'est un effet de codage. D'après la documentation de l'INSEE, la valeur 46 signifie « **46 ans ou plus** » (et 17 signifie « 17 ans ou moins »). Tous les pères de 46, 50 ou 60 ans sont regroupés dans la dernière barre. Un histogramme fait apparaître en un coup d'œil ce genre de particularité, qu'une moyenne cacherait.

![Dictionnaire des données, variable d'âge](images/bdd_nais_dico_age.png "Dictionnaire des données, variable d'âge"){width=80%}

::: note
**Conséquence :** la moyenne de l'âge des pères à la naissance de leur enfant n'est pas calculable ici, elle serait forcément sous-estimée. La médiane, par contre, est tout à fait juste.
:::

::: piege
Retournez voir maintenant la distribution de l'âge des mères. Vous devriez remarquer un autre âge borné : il y a malheureusement des mères de moins de 17 ans, cachées ici par les données.
:::

Les choix effectués par les fournisseurs de bases de données invisibilisent parfois certains phénomènes, par choix ou par ignorance. L'idée ici est peut-être d'anonymiser les cas les plus rares, mais cela masque une très grande disparité d'âge entre pères et mères.



# hist() avec des réglages

```r
hist(db_nais$AGEMERE,
     breaks = 30,
     main = "Âge des mères à la naissance (2021)",
     xlab = "Âge de la mère",
     ylab = "Nombre de naissances",
     col = "lightblue")
```

::: usage
`breaks` règle le nombre de barres, `main` le titre, `xlab` / `ylab` les titres des axes, `col` la couleur.
:::

Ici, le graphique est tout de même assez peu présentable. Une leçon complète sera dédiée aux représentations graphiques, avec de meilleurs résultats.

# table() : compter les modalités

```r
table(db_nais$SEXE)
table(db_nais$NBENF)
```

::: usage
`table()` compte le nombre d'occurrences de chaque modalité. Équivalent tidyverse : `BDD |> count(COLONNE)`.
:::

::: note cache Est-ce que ces résultats sont crédibles ?
Le nombre de naissances de garçons (`SEXE == 1`) est proche de celui des filles (`SEXE == 2`). Pour le nombre d'enfants issus de l'accouchement, il y a relativement peu de jumeaux·lles ou de triplé·es. Les résultats sont crédibles.  
:::

# Ne pas oublier les valeurs manquantes

```r
table(db_nais$SITUATMR)
table(db_nais$SITUATMR, useNA = "ifany")
```

::: piege
Sans `useNA = "ifany"`, `table()` ignore les `NA` **en silence** : la première version « oublie » plus de 120 000 mères. Ici, d'après la documentation, `NA` signifie « **sans activité ou retraitée** » : ce n'est pas une donnée manquante, c'est une modalité à part entière !
:::

# mean(), median(), quantile() sur une colonne

```r
mean(db_nais$AGEMERE)
median(db_nais$AGEMERE)
quantile(db_nais$AGEMERE, 0.75)
quantile(db_nais$AGEMERE, c(0.1, 0.9))
```

::: usage
**Arguments utiles :**

- `na.rm = TRUE` pour ignorer les valeurs manquantes ;
- pour `quantile()`, la probabilité voulue : 0.25 (Q1), 0.5 (médiane), 0.75 (Q3), 0.9 (9e décile)…
- `c()` rassemble plusieurs valeurs dans un vecteur.
:::