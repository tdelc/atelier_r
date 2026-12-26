---
titre: Connaître ses variables
resume: Étapes 1 et 2 - le tableau dans son ensemble, puis chaque colonne avec summary(), hist() et table().
partie: Produire une statistique
---

# Étape 1 : la taille et l'aperçu

```r
dim(db_nais)
glimpse(db_nais)
```

::: note
**Unité statistique :** une ligne = **une naissance**. Il est essentiel de comprendre ce qu'est une observation avant de continuer. Ici, 742 052 naissances et 32 variables. Il n'y a pas d'identifiant : on ne peut pas suivre une famille, ni savoir si deux naissances ont la même mère.
:::

# Étape 1 : où sont les valeurs manquantes ?

`is.na()` teste chaque case du tableau, `colSums()` fait la somme par colonne : on obtient le nombre de `NA` de chaque variable.

```r
colSums(is.na(db_nais))
```

::: piege
**Lisez les `NA` avec le dictionnaire des variables.** Ils n'ont pas tous le même sens :

- `ORIGINOM` : 761 `NA`, les naissances enregistrées par un tribunal (**jugements déclaratifs**). L'information manque vraiment ;
- `SITUATMR` : 121 412 `NA`, les mères **sans activité ou retraitées**. C'est une modalité à part entière ;
- `DMARNAIS` : 471 267 `NA`, les parents **non mariés**. La question ne se pose pas.
:::

# Étape 2 : quel type de variable ?

Avant d'utiliser une fonction, il faut savoir à quel type de variable on a affaire.

| Type | On peut… | Exemple | Pour la découvrir |
|---|---|---|---|
| **Numérique** | calculer une moyenne | `AGEMERE` | `summary()`, `hist()` |
| **Catégorielle** | compter chaque modalité | `ORIGINOM`, `SITUATMR`, `DEPNAIS` | `table()` |
| **Textuelle** | lire, chercher un mot | un commentaire libre, une adresse (aucune ici) | `head()` |

::: piege
**Le type affiché par R ne suffit pas.** Avec `glimpse()`, `ORIGINOM` est un nombre (`<dbl>`), mais 1, 2, 3 sont des **codes** : c'est une variable catégorielle. R acceptera de calculer `mean(db_nais$ORIGINOM)`, et le résultat n'aura aucun sens.
:::

::: usage
**À vous !** `SEXE`, `NBENF`, `AMAR`, `TUDOM` : numérique ou catégorielle ? Aidez-vous du Dictionnaire.
:::

::: note cache Réponse
`SEXE` est catégorielle, codée en nombre. `NBENF` compte des enfants, elle est donc numérique, mais elle s'arrête à « 3 ou plus » : on la traitera plutôt en catégories. `AMAR` est une année écrite en texte, avec le code `"0000"` pour les parents non mariés. `TUDOM` est catégorielle, même si ses codes sont à peu près rangés de la plus petite à la plus grande ville.
:::

# Variable numérique : summary() et hist()

Ces fonctions travaillent sur **une colonne**, désignée avec `$`.

```r
summary(db_nais$AGEMERE)
hist(db_nais$AGEMERE)
```

`summary()` donne le minimum, les quartiles, la médiane, la moyenne et le maximum. `hist()` montre la distribution : ici une forme *en cloche*, avec peu de naissances avant 20 ans, un pic vers 31 ans, puis une décroissance.

::: note
Pour chaque résultat, demandez-vous : **est-ce crédible ?** On lit souvent un chiffre plus bas dans la presse, 28,5 ans en 2015 [d'après l'INSEE](https://www.insee.fr/fr/statistiques/2668280). Pourquoi trouve-t-on ici un peu plus de 31 ans ?
:::

::: note cache Réponse
Le chiffre de 28,5 ans est l'âge des mères à leur **première** naissance. Ici, on calcule l'âge pour **toutes** les naissances de 2021. Ce sont deux indicateurs différents.
:::

::: usage
Avant de continuer, modifiez ce code dans Découverte et tracez la distribution de l'âge des pères. Qu'observez-vous et pourquoi ?
:::
# hist() pour détecter les anomalies

```r
summary(db_nais$AGEPERE)
hist(db_nais$AGEPERE)
```

Remarquez le **pic à droite**. Il y aurait beaucoup plus de pères de 46 ans que de pères de 45 ans ? C'est un effet de codage. D'après la documentation de l'INSEE, la valeur 46 signifie « **46 ans ou plus** » (et 17 signifie « 17 ans ou moins »).

::: piege
**Conséquence :** la moyenne de l'âge des pères est sous-estimée, puisque tous les pères de 50 ou 60 ans comptent pour 46. La médiane, elle, reste juste. Même remarque pour les mères de moins de 17 ans, cachées dans la première valeur.
:::

Les choix des fournisseurs de données rendent parfois certains phénomènes invisibles. L'idée est sans doute ici de protéger l'anonymat des cas les plus rares, mais cela masque une partie des grands écarts d'âge entre pères et mères.

# Variable catégorielle : table()

```r
table(db_nais$SITUATMR)
table(db_nais$SITUATMR, useNA = "ifany")
```

::: piege
Sans `useNA = "ifany"`, `table()` ignore les `NA` **en silence** : la première version « oublie » plus de 120 000 mères sans activité.
:::

::: usage
`table()` est l'équivalent en R de base de `count()`. Elle est plus courte à écrire pour un simple coup d'œil ; `count()` renvoie un tableau, que l'on peut continuer à traiter avec les verbes.
:::

# Étape 2 : regarder deux variables ensemble

Avant même d'analyser, croiser deux variables aide à les comprendre et à repérer des incohérences.

Deux variables catégorielles, avec `table()` :

```r
# Nationalité de la mère (en ligne) et du père (en colonne)
table(db_nais$INDNATM, db_nais$INDNATP)
```

Deux variables numériques, avec `plot()`. Un point par naissance donnerait une tache noire de 742 052 points, on tire donc un échantillon :

```r
set.seed(2021)   # pour que tout le monde obtienne le même tirage
ECHANTILLON <- db_nais |> sample_n(2000)

plot(ECHANTILLON$AGEMERE, ECHANTILLON$AGEPERE,
     xlab = "Âge de la mère", ylab = "Âge du père")
```

::: note
**Lecture :** plus la mère est âgée, plus le père l'est aussi, ce qui est attendu. Les points alignés tout en haut sont les pères de « 46 ans ou plus » : on retrouve le codage vu dans l'histogramme.
:::

# Étape 2 : la variable clé

Certaines variables portent toute votre analyse. Celles-là, vous devez les connaître par cœur : la nomenclature, le nombre de valeurs manquantes, chaque modalité et, pour une variable numérique, le minimum, le maximum, la médiane et la moyenne.

```r
table(db_nais$ORIGINOM, useNA = "ifany")
```

::: note
**Journal de bord :** 1 = père, 2 = mère, 3 = père-mère, 4 = mère-père, 5 = autre. 761 `NA`, tous expliqués. **Décision :** on retirera ces lignes, on transformera les codes en libellés, et on créera des indicateurs VRAI / FAUX.
:::

Les deux autres variables clés décrivent la filiation avec le père :

```r
db_nais |> count(AMAR == "0000")
table(db_nais$ARECP)
table(db_nais$ARECC)
```

::: note
**Journal de bord :**

- `AMAR`, année du mariage : `"0000"` = parents non mariés ;
- `ARECP`, année de la reconnaissance par le père seul, et `ARECC`, année de la reconnaissance conjointe : `"0000"` = sans objet.

La reconnaissance peut avoir lieu avant la naissance, d'où les années 2020.
:::

# Terminer par une fiche de synthèse

| Variable | Contenu | Type | À savoir | Décision |
|---|---|---|---|---|
| `ORIGINOM` | Origine du nom | Catégorielle (1 à 5) | 761 `NA` = jugements | Retirer les `NA`, libellés et indicateurs |
| `AMAR` | Année du mariage | Texte | `"0000"` = non mariés | Créer `MARIAGE` (VRAI / FAUX) |
| `ARECP`, `ARECC` | Reconnaissance par le père, conjointe | Texte | `"0000"` = sans objet | Créer `RECONNU_PERE` |
| `AGEMERE` | Âge de la mère | Numérique | Borné à 17 et 46 | Tranches d'âge |
| `INDNATM` | Nationalité de la mère | Catégorielle (1, 2) | Complète | Libellés |
| `SITUATMR` | Situation professionnelle de la mère | Catégorielle | `NA` = sans activité | Libellés |
| `DEPNAIS` | Département de naissance | Catégorielle | Lieu de la maternité, pas du domicile | Variable de groupe |

::: usage
**À vous !** Ajoutez une ligne à cette fiche pour `SITUATPR`, la situation professionnelle du père. Que remarquez-vous avec `table(db_nais$SITUATPR, useNA = "ifany")` ?
:::

::: note cache Réponse
La situation est non déclarée (`ND`) pour plus de 168 000 pères, presque une naissance sur quatre. Avant de s'en servir, il faudrait comprendre pourquoi elle manque aussi souvent. Nous y reviendrons dans la leçon sur les explications trompeuses.
:::
