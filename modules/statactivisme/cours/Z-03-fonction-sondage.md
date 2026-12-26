---
titre: Écrire une fonction - simuler un sondage
resume: Ce qu'est une fonction, comment en écrire une, et le code de tirer_echantillon() expliqué ligne par ligne.
partie: Annexe
---

# Pourquoi écrire une fonction ?

Vous utilisez des fonctions depuis le début : `mean()`, `filter()`, `count()`. Quelqu'un les a écrites. Vous pouvez aussi écrire les vôtres, dès que vous recopiez deux ou trois fois le même code en changeant un seul détail.

Prenons la marge d'erreur. Pour trois pourcentages différents, on écrirait :

```r
1.96 * sqrt(19 * (100 - 19) / 1000)
1.96 * sqrt(50 * (100 - 50) / 1000)
1.96 * sqrt(5  * (100 - 5)  / 1000)
```

C'est long, et une faute de frappe passe inaperçue. Avec une fonction, on écrit la formule **une seule fois**.

# Une première fonction

```r
marge <- function(part, n) {
  1.96 * sqrt(part * (100 - part) / n)
}

marge(19, 1000)
marge(50, 1000)
```

::: usage
**L'écriture :**

- `marge` : le nom de la fonction, choisi par vous ;
- `part` et `n` : ses **arguments**, ce qu'on lui donne ;
- entre `{` et `}` : le code à exécuter ;
- la **dernière ligne** : ce que la fonction renvoie.
:::

Tant qu'on ne l'appelle pas, une fonction ne calcule rien. `part` et `n` n'existent que pendant son exécution.

# Une valeur par défaut

La plupart des sondages comptent 1 000 personnes. On peut l'écrire dans la fonction, et ne le préciser que si c'est différent.

```r
marge <- function(part, n = 1000) {
  1.96 * sqrt(part * (100 - part) / n)
}

marge(50)
marge(50, n = 4000)
```

::: usage
**À vous !** Écrivez une fonction `poids()` qui donne le poids de sondage à partir de la taille de la population et de celle de l'échantillon, 1 000 par défaut. Testez-la avec 741 291 naissances.
:::

::: note cache Réponse
```
poids <- function(population, n = 1000) {
  population / n
}

poids(741291)   # 741,291
```
:::

# Ce que doit faire notre fonction

`tirer_echantillon()` imite la vie d'un sondage. À chaque étape, on peut introduire un défaut.

| Étape | Argument | Par défaut |
|---|---|---|
| La population | `base` | à donner |
| La taille de l'échantillon | `n` | à donner |
| Le nombre d'échantillons à tirer | `replication` | 1 |
| Qui est dans la liste ? | `couverture` | tout le monde |
| Qui a plus de chances d'être tiré, **par choix** ? | `tirage` | la même chance pour tous |
| Qui a plus de chances d'entrer, **sans qu'on le sache** ? | `volontariat` | la même chance pour tous |
| Qui répond ? | `reponse` | tout le monde |

`tirage` et `volontariat` agissent de la même façon sur l'échantillon. La différence est dans le poids : il tient compte du premier, et ignore le second, comme dans la réalité.

# Faire répondre 40 % des gens : lancer un dé

Comment dire à R « cette personne répond avec 40 % de chances » ? On lance pour elle un dé à 1 000 faces, avec `sample()`. Si le résultat est inférieur ou égal à 400, elle répond.

```r
set.seed(2021)
tibble(PERSONNE = 1:10) |>
  mutate(DE     = sample(1000, n(), replace = TRUE),
         REPOND = DE <= 1000 * 0.4)
```

::: usage
`sample(1000, n(), replace = TRUE)` tire un nombre entre 1 et 1 000 pour chaque ligne. `replace = TRUE` permet à deux personnes d'obtenir le même.
:::

Avec dix personnes, on obtient rarement quatre réponses exactement. Avec des milliers, on s'approche de 40 %.

# La fonction complète

```r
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

::: etape
1. `filter({{ couverture }})` : on retire les personnes absentes de la liste.
2. `POIDS` : l'inverse de la probabilité d'être tiré. Si tout le monde a la même chance, c'est la taille de la liste divisée par `n`.
3. Le deuxième `filter()` : chaque ligne lance son dé. Elle reste plus ou moins souvent, selon `tirage` et `volontariat`.
4. `slice_sample()` : parmi celles qui restent, on tire `n` lignes par échantillon.
5. `NUMERO` : les `n` premières lignes forment l'échantillon 1, les `n` suivantes l'échantillon 2…
6. `REPOND` : un dernier dé, pour la non-réponse.
:::

::: usage
**Les doubles accolades `{{ }}`** servent à passer une **colonne** à une fonction. On peut alors écrire `reponse = if_else(MARIAGE, 0.7, 0.4)`, et R cherche `MARIAGE` dans la base, comme dans un `mutate()`. Sans elles, il chercherait un objet appelé `MARIAGE`, et ne le trouverait pas.
:::

# Vérifier la fonction

Une fonction se vérifie comme une variable : avec un cas dont on connaît la réponse. Préparons la population des leçons sur les sondages.

```r
POPULATION <- db_orignom |>
  mutate(OUTRE_MER = DEPNAIS %in% c("971", "972", "973", "974", "976")) |>
  select(DEPNAIS, OUTRE_MER, AGEMERE, AGEMERE_CAT, AGEPERE,
         NATIO_MERE, SEXE, MARIAGE, NOM_MERE_TRANSMIS)

set.seed(2021)
tirer_echantillon(POPULATION, n = 1000, replication = 200,
                  tirage  = if_else(OUTRE_MER, 1, 0.1),
                  reponse = if_else(MARIAGE, 0.7, 0.4)) |>
  group_by(NUMERO, OUTRE_MER, MARIAGE) |>
  summarise(NB = n(), POIDS = sum(POIDS), REPOND = mean(REPOND)) |>
  group_by(OUTRE_MER, MARIAGE) |>
  summarise(NB = mean(NB), POIDS = mean(POIDS), REPOND = mean(REPOND))

POPULATION |> count(OUTRE_MER, MARIAGE)
```

::: note
**Lecture :** les taux de réponse sont bien proches de 70 % et 40 %. Et la somme des poids retombe à peu près sur les vrais effectifs, alors que l'outre-mer est très surreprésenté dans l'échantillon.
:::

# Ses limites

::: piege
- **Les échantillons n'ont aucune naissance en commun.** Avec `replication = 200` et `n = 1000`, on tire 200 000 naissances différentes d'un coup : c'est beaucoup plus rapide que 200 tirages séparés, et les résultats sont les mêmes. Mais `n * replication` ne peut pas dépasser le nombre de lignes disponibles.
- **Avec un `volontariat` faible, il reste peu de monde.** Si 4 % des mères sont volontaires, le panel en compte 30 000 : au-delà de 30 échantillons de 1 000, le dernier sera incomplet.
- **Les probabilités vont de 0 à 1**, au millième près. `tirage = 10` ne multiplie pas les chances par dix : écrivez 1 pour le groupe favorisé, et 0,1 pour les autres.
- **C'est un tirage simple**, une naissance à la fois. Les vraies enquêtes tirent souvent des communes, puis des logements.
:::

# À vous d'écrire

::: usage
**À vous !** Écrivez une fonction `estimer()` qui reçoit un ou plusieurs échantillons et renvoie, pour chacun, le nombre de réponses, l'estimation pondérée de la part de noms transmis, et sa marge d'erreur. Réutilisez `marge()`.
:::

::: note cache Réponse
```
estimer <- function(sondage) {
  sondage |>
    filter(REPOND) |>
    group_by(NUMERO) |>
    summarise(REPONSES   = n(),
              ESTIMATION = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS)) |>
    mutate(MARGE = marge(ESTIMATION, REPONSES))
}

tirer_echantillon(POPULATION, n = 1000, replication = 5) |> estimer()
```

Cette marge n'est valable que si les poids sont tous égaux. Pour aller plus loin, remplacez `NOM_MERE_TRANSMIS` par un argument `indicateur`, avec les doubles accolades.
:::
