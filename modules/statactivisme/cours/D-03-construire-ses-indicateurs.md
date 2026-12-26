---
titre: Construire ses indicateurs
resume: Étape 3 - créer les variables qui collent à la question, les vérifier, et découvrir que l'une d'elles pose problème.
partie: Produire une statistique
---

# De la question à la variable

Les variables d'une base sont rarement les meilleures pour comprendre un sujet, ou pour le diffuser. Il ne faut pas hésiter à en créer beaucoup, ce n'est jamais perdu.

Reposez-vous la question de recherche. Comment est-elle comprise dans les médias ? Par vos proches ? Par vos adversaires politiques ? Vos variables doivent être aussi proches que possible de ce que les gens entendent.

« Une mère transmet son nom à son enfant » peut vouloir dire :

- qu'elle le transmet **seul** ;
- qu'elle le transmet **en premier**, seul ou suivi de celui du père ;
- qu'elle le transmet **d'une manière ou d'une autre**.

::: usage
**Trois définitions, trois indicateurs.** Aucun n'est « le bon » : durant les calculs, autant les montrer tous, et dire lequel on commente ensuite.
:::

# factor() : une variable catégorielle avec des libellés

```r
db_orignom <- db_nais |>
  filter(!is.na(ORIGINOM)) |>
  mutate(NOM = factor(ORIGINOM,
                      levels = c(1, 2, 3, 4, 5),
                      labels = c("Père", "Mère", "Père-Mère", "Mère-Père", "Autre")))

nrow(db_nais) - nrow(db_orignom)   # 761 lignes retirées

db_orignom |> count(ORIGINOM, NOM)
```

::: usage
**`factor()`** transforme une colonne en variable **catégorielle** :

- `levels` : les valeurs de départ, dans l'ordre voulu ;
- `labels` : le libellé de chacune, **dans le même ordre**.

Avec `case_when()`, on obtient du texte, que R range par ordre alphabétique. Un facteur garde l'ordre que vous avez choisi. Et si vous demandez la moyenne d'un facteur, R renvoie `NA` avec un avertissement, ce qui évite une belle erreur.
:::

# Les trois indicateurs

```r
db_orignom <- db_orignom |>
  mutate(
    NOM_MERE_SEUL     = ORIGINOM == 2,
    NOM_MERE_PREMIER  = ORIGINOM %in% c(2, 4),
    NOM_MERE_TRANSMIS = ORIGINOM %in% c(2, 3, 4)
  )
```

Et on vérifie. Dans la partie « Lire une base de données », on regardait quelques lignes au hasard. Quand la variable de départ a peu de modalités, on peut faire mieux : compter **toutes** les combinaisons entre l'ancienne et les nouvelles.

```r
db_orignom |>
  count(NOM, NOM_MERE_SEUL, NOM_MERE_PREMIER, NOM_MERE_TRANSMIS)
```

::: note
Cinq lignes, une par origine du nom : chaque modalité est toujours classée de la même façon. Une sixième ligne signalerait une erreur de code.
:::

# Mariage et filiation

```r
db_orignom <- db_orignom |>
  mutate(
    MARIAGE      = AMAR != "0000",
    RECONNU_PERE = ARECP != "0000" | ARECC != "0000",
    FILIATION = case_when(
      MARIAGE      ~ "1_Parents mariés",
      RECONNU_PERE ~ "2_Reconnu par le père",
      .default     = "3_Sans reconnaissance enregistrée"
    )
  )

# Vérification
db_orignom |> count(MARIAGE, RECONNU_PERE, FILIATION)
```

::: note
**Lecture :** aucun enfant de parents mariés n'a de reconnaissance, ce qui est logique : le mari est présumé être le père. On obtient trois groupes : 270 679 naissances de parents mariés, 348 796 reconnues par le père, et **121 816 sans reconnaissance du père enregistrée**.
:::

::: usage
Le chiffre au début de chaque libellé (`"1_"`, `"2_"`) est une astuce rapide pour forcer l'ordre d'affichage sans passer par `factor()`.
:::

# Une vérification qui dérange

D'après la loi, un enfant dont le père n'a pas établi sa filiation porte le nom de sa mère. Vérifions-le sur le troisième groupe.

Avant d'exécuter : quel résultat attendez-vous ?

```r
db_orignom |>
  filter(FILIATION == "3_Sans reconnaissance enregistrée") |>
  count(NOM)
```

::: piege
**Surprise :** 63 000 de ces enfants portent le **nom du père seul**, plus de la moitié du groupe. Leur père est donc connu. « Sans reconnaissance enregistrée » ne veut pas dire « sans père », ni même « non reconnu ».
:::

# Chercher d'où vient le problème

Quand un résultat est bizarre, on regarde s'il l'est partout. Calculons, hors mariage, la part de naissances sans reconnaissance enregistrée dans deux départements de la même région, l'Occitanie : le Gard (`30`) et les Pyrénées-Orientales (`66`), puis dans toute la France.

```r
db_orignom |>
  filter(!MARIAGE, DEPNAIS %in% c("30", "66")) |>
  group_by(DEPNAIS) |>
  summarise(NB = n(),
            SANS_RECONNAISSANCE = mean(!RECONNU_PERE))

SANS_RECO <- db_orignom |>
  filter(!MARIAGE) |>
  group_by(DEPNAIS) |>
  summarise(NB = n(),
            SANS_RECONNAISSANCE = mean(!RECONNU_PERE)) |>
  arrange(desc(SANS_RECONNAISSANCE))

print(SANS_RECO, n = 101)
```

::: note
**Lecture :** 8 % dans le Gard, 60 % dans les Pyrénées-Orientales. Sur toute la France, la part va de 2 % à 80 %. Les pères ne peuvent pas être aussi différents d'un département à l'autre : ces écarts viennent sans doute en bonne partie de la façon dont la reconnaissance est **enregistrée et transmise**.
:::

::: piege
Une base administrative reflète aussi **les pratiques de ceux qui la remplissent**. Un tableau « où les pères reconnaissent-ils le moins leurs enfants ? » serait facile à produire avec cette variable, et il serait trompeur.
:::

# Comment fait l'INSEE ?

Quand une variable pose problème, regardez comment les producteurs des données s'en servent. Dans son étude sur les noms de famille, l'INSEE considère qu'un enfant est reconnu par ses deux parents si le bulletin mentionne **au moins un** de ces éléments : une date de reconnaissance, le mariage des parents, une déclaration conjointe de choix du nom, ou le fait que l'enfant porte le nom du père.

```r
db_orignom <- db_orignom |>
  mutate(DEUX_PARENTS = MARIAGE | RECONNU_PERE | ORIGINOM %in% c(1, 3, 4))

db_orignom |> count(FILIATION, DEUX_PARENTS)

mean(db_orignom$DEUX_PARENTS)
```

::: note
**Lecture :** avec cette règle, 94,2 % des enfants nés en 2021 ont une filiation établie avec leurs deux parents. Il reste 43 094 enfants, au lieu de 121 816. L'INSEE trouve un ordre de grandeur proche pour 2025 : 93,4 %.
:::

::: piege
**Attention au raisonnement circulaire.** Cette règle utilise le **nom** de l'enfant pour décider si le père est connu. On ne peut donc pas s'en servir ensuite pour expliquer le nom : la réponse est déjà dans la définition. Elle sert ici à décrire la population. Pour expliquer, nous garderons `MARIAGE` et `FILIATION`.
:::

::: usage
**Source :** S. El Atifi, [En 2025, 15 % des nouveau-nés portent les noms de leurs deux parents](https://www.insee.fr/fr/statistiques/9022610), *Insee Première* n° 2119, juillet 2026.
:::

# Les variables explicatives

Il reste à préparer les variables qui pourraient expliquer la transmission du nom.

```r
db_orignom <- db_orignom |>
  mutate(
    AGEMERE_CAT = cut(AGEMERE,
                      breaks = c(0, 19, 24, 29, 34, 39, 50),
                      labels = c("19 ans ou moins", "20-24", "25-29",
                                 "30-34", "35-39", "40 ans ou plus")),
    NATIO_MERE = if_else(INDNATM == 1, "Française", "Étrangère"),
    SIT_MERE = case_when(
      SITUATMR == "S"  ~ "Salariée",
      SITUATMR == "NS" ~ "Non salariée",
      SITUATMR == "ND" ~ "Non déclarée",
      is.na(SITUATMR)  ~ "Sans activité"
    )
  )

# Vérifications
db_orignom |>
  group_by(AGEMERE_CAT) |>
  summarise(NB = n(), MIN = min(AGEMERE), MAX = max(AGEMERE))
db_orignom |> count(INDNATM, NATIO_MERE)
db_orignom |> count(SITUATMR, SIT_MERE)
```

::: note
Pour vérifier un `cut()`, le minimum et le maximum de chaque tranche suffisent : on voit tout de suite si une borne est du mauvais côté.
:::

La base `db_orignom` est prête. Les leçons suivantes repartent toutes d'elle. Vous n'avez pas à refaire ces calculs : `db_orignom` est déjà chargée dans Découverte, avec son dictionnaire.

::: usage
**À vous !** Créez une variable `ECART_AGE` qui distingue trois cas : la mère est plus âgée que le père, ils ont le même âge, le père est plus âgé. Vérifiez-la avec la méthode de votre choix. Quel problème vont poser les âges bornés à 46 ans ?
:::

::: note cache Réponse
Un `case_when()` avec `AGEMERE > AGEPERE`, `AGEMERE == AGEPERE` et `AGEMERE < AGEPERE` suffit. Pour vérifier : `select(AGEMERE, AGEPERE, ECART_AGE) |> sample_n(10)`. Un père de 60 ans et une mère de 46 ans seront classés « même âge », puisque les deux valent 46 dans la base.
:::
