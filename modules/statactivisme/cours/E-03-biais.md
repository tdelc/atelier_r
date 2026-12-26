---
titre: Les biais
resume: Couverture, sélection, non-réponse, mesure - les erreurs que la taille de l'échantillon ne corrige pas.
partie: Collecter des données
---

# Hasard et biais
format: slide

```r setup
POPULATION <- db_orignom |>
  mutate(OUTRE_MER = DEPNAIS %in% c("971", "972", "973", "974", "976")) |>
  select(DEPNAIS, OUTRE_MER, AGEMERE, AGEMERE_CAT, AGEPERE,
         NATIO_MERE, SEXE, MARIAGE, NOM_MERE_TRANSMIS)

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

## Deux façons de se tromper

![Quatre cibles : avec ou sans biais, très dispersées ou peu dispersées](images/biais_variance.svg "Chaque point est un sondage, le centre est la vraie valeur"){width=96%}

---

## Ce qui les distingue

::: colonnes
### L'erreur due au hasard
Elle change à chaque tirage, dans un sens ou dans l'autre.

Elle **diminue** quand l'échantillon grandit.

On sait la calculer : c'est la marge d'erreur.

|||
### Le biais
Il pousse toujours du **même côté**.

Il **ne diminue pas** quand l'échantillon grandit.

Rien dans les données ne le signale.
:::

---

## Quatre sources de biais

::: incremental
- **La couverture** : des personnes ne sont pas dans la liste. Un sondage en ligne ne touche pas celles et ceux qui n'ont pas Internet.
- **La sélection** : des personnes ont plus de chances que d'autres d'être choisies, sans que l'on sache de combien.
- **La non-réponse** : des personnes choisies ne répondent pas.
- **La mesure** : la question oriente la réponse, ou la réponse n'est pas sincère.
:::

---

## Quand y a-t-il un biais ?

Une absence n'est pas toujours un problème.

::: centre
Il y a un biais quand les absent·es sont **différent·es** des présent·es, sur **ce que l'on mesure**.
:::

Si les gauchers répondaient moins aux enquêtes, le taux de pauvreté n'en serait sans doute pas changé. Si les pauvres répondent moins, si.

# La sous-couverture

Beaucoup d'enquêtes portent sur la « France métropolitaine ». C'est moins cher, et cela tient en trois mots dans une note de bas de page. Faisons de même : l'argument `couverture` dit quelles lignes sont dans la liste.

```r
set.seed(2021)
tirer_echantillon(POPULATION, n = 1000, replication = 200,
                  couverture = !OUTRE_MER) |>
  group_by(NUMERO) |>
  summarise(ESTIMATION = 100 * mean(NOM_MERE_TRANSMIS)) |>
  summarise(MOYENNE = mean(ESTIMATION),
            MIN = min(ESTIMATION), MAX = max(ESTIMATION))
```

::: note
**Lecture :** en moyenne 18,0 %, au lieu de 19,2 % pour toute la France. L'écart paraît faible, parce que l'outre-mer ne compte que 5 % des naissances.
:::

::: piege
Le problème n'est pas seulement le chiffre national. En outre-mer, 39,7 % des enfants portent le nom de leur mère, et cette enquête **ne le verra jamais**. Une sous-couverture peut peser peu dans la moyenne et effacer complètement un groupe.
:::

# La non-réponse

Supposons maintenant une base de sondage parfaite, mais des mères qui ne répondent pas toutes. Notre hypothèse, inventée pour l'exemple : **70 %** des mères mariées répondent, et **40 %** des autres.

Quel effet attendez-vous sur la part de noms transmis ? Souvenez-vous de l'écart entre parents mariés et non mariés.

```r
set.seed(2021)
SONDAGES <- tirer_echantillon(POPULATION, n = 1000, replication = 200,
                              reponse = if_else(MARIAGE, 0.7, 0.4))

# Qui répond ?
SONDAGES |>
  group_by(MARIAGE) |>
  summarise(NB = n(), TAUX_REPONSE = 100 * mean(REPOND))

# Qui trouve-t-on parmi les réponses ?
SONDAGES |>
  group_by(REPOND) |>
  summarise(PART_MARIEES = 100 * mean(MARIAGE))
```

::: note
**Lecture :** les mères mariées sont 37 % dans la population, mais 50 % parmi les réponses.
:::

```r
REPETITIONS <- SONDAGES |>
  filter(REPOND) |>
  group_by(NUMERO) |>
  summarise(NB = n(), ESTIMATION = 100 * mean(NOM_MERE_TRANSMIS))

# Les accolades réunissent les deux commandes dans un seul graphique
{
  hist(REPETITIONS$ESTIMATION, breaks = 20,
       main = "200 sondages avec non-réponse",
       xlab = "Part estimée (%)", ylab = "Nombre d'échantillons")
  abline(v = 19.2, col = "red", lwd = 3)
}

REPETITIONS |> summarise(MOYENNE = mean(ESTIMATION), REPONSES = mean(NB))
```

::: note
**Lecture :** la moyenne des 200 sondages est de 16,6 %. Presque tous sont à gauche de la vraie valeur. Un échantillon tiré parfaitement au hasard, et un résultat faux, presque toujours dans le même sens.
:::

# Plus grand, et toujours faux

Et si on interrogeait beaucoup plus de monde ?

```r
set.seed(2021)
bind_rows(
  tirer_echantillon(POPULATION, n = 500,  replication = 100,
                    reponse = if_else(MARIAGE, 0.7, 0.4)) |> mutate(TAILLE = 500),
  tirer_echantillon(POPULATION, n = 2000, replication = 100,
                    reponse = if_else(MARIAGE, 0.7, 0.4)) |> mutate(TAILLE = 2000),
  tirer_echantillon(POPULATION, n = 7000, replication = 100,
                    reponse = if_else(MARIAGE, 0.7, 0.4)) |> mutate(TAILLE = 7000)
) |>
  filter(REPOND) |>
  group_by(TAILLE, NUMERO) |>
  summarise(ESTIMATION = 100 * mean(NOM_MERE_TRANSMIS)) |>
  mutate(MARGE = 1.96 * sqrt(ESTIMATION * (100 - ESTIMATION) / (TAILLE * 0.51)),
         CONTIENT = abs(ESTIMATION - 19.2) <= MARGE) |>
  group_by(TAILLE) |>
  summarise(MOYENNE = mean(ESTIMATION), MARGE = mean(MARGE),
            CONTIENT_LA_VERITE = 100 * mean(CONTIENT))
```

::: note
**Lecture :** la moyenne ne se rapproche pas de la vérité : 16 à 16,5 % à chaque fois. La marge d'erreur, elle, se réduit. Avec 500 personnes tirées, l'intervalle contient encore la vérité 77 fois sur 100. Avec 7 000, **jamais**.
:::

::: centre
Un grand échantillon biaisé donne une réponse fausse, avec plus d'assurance.
:::

# Un cas réel : les vaccins aux États-Unis

Au printemps 2021, trois enquêtes mesurent la part d'adultes ayant reçu au moins une dose de vaccin contre le Covid. En mai, le vrai chiffre, connu ensuite par les autorités de santé, est d'environ 60 %.

| Enquête | Réponses | Erreur |
|---|---|---|
| Delphi-Facebook, auprès des utilisateurs et utilisatrices du réseau | 250 000 par **semaine** | **+17 points** |
| Census Household Pulse, par courriel et SMS | 75 000 toutes les deux semaines | **+14 points** |
| Axios-Ipsos, panel recruté au hasard | **1 000** par semaine | proche du vrai chiffre |

Les deux plus grandes avaient très peu de réponses par rapport au nombre de personnes contactées : 1 % environ pour Facebook, 6 à 8 % pour la deuxième.

::: usage
**Sources :** V. Bradley et al., [Unrepresentative big surveys significantly overestimated US vaccine uptake](https://www.nature.com/articles/s41586-021-04198-4), *Nature*, 2021. L'exemple est repris en français par P. Ardilly, [Peut-on se fier aux sondages empiriques ?](https://www.insee.fr/fr/information/7722109), *Courrier des statistiques*, INSEE, 2023.
:::

# Le biais de mesure

Le dernier biais ne se simule pas avec notre base : il vient du questionnaire.

::: colonnes
**Question A**

« Êtes-vous favorable à ce que les parents puissent choisir librement le nom de leur enfant ? »

|||
**Question B**

« Êtes-vous favorable à la remise en cause de la transmission du nom du père ? »
:::

La loi est la même, les réponses ne le seront pas. L'ordre des questions, les réponses proposées, la présence d'une enquêtrice ou d'un proche dans la pièce jouent aussi.

::: usage
**À vous !** Réécrivez cette question pour qu'elle soit aussi neutre que possible. Puis demandez-vous : une personne qui n'a jamais réfléchi au sujet peut-elle répondre « je ne sais pas » ?
:::

::: note cache Une proposition
« Depuis 2005, les parents peuvent donner à leur enfant le nom du père, celui de la mère, ou les deux. Pensez-vous que c'est une bonne chose, une mauvaise chose, ou vous n'avez pas d'avis ? »

La question décrit la loi, propose les deux côtés dans la même phrase, et laisse la possibilité de ne pas avoir d'avis. Aucune question n'est parfaitement neutre : publiez toujours son **texte exact** avec le résultat.
:::

# À vous de biaiser

::: etape
Reprenez le code de la non-réponse, et changez l'hypothèse :

1. Les mères mariées et non mariées répondent toutes à 50 %. Y a-t-il encore un biais ?
2. Seules les mères ayant eu un garçon répondent. Y a-t-il encore un biais ?
2. Seules les mères de 25 ans ou plus répondent : `reponse = if_else(AGEMERE >= 25, 0.6, 0.2)`. Dans quel sens va le biais ?
:::

::: note cache Réponse
1. Non. On perd la moitié des réponses, donc de la précision, mais la moyenne reste autour de 19,2 %. **Un faible taux de réponse ne prouve pas qu'il y a un biais**, et un taux élevé ne garantit pas qu'il n'y en a pas.
1. Non, toujours pas. On perd la moitié des réponses, et on pourrait croire de manière biaisée, mais la moyenne reste autour de 19,2 %. **Un biais n'existe pas en soi, mais selon l'indicateur que vous cherchez à mesurer.** Ici, il n'y a pas de lien entre sexe de l'enfant et transmission du nom de famille, donc aucun biais.
2. Les plus jeunes mères transmettent plus souvent leur nom, et elles répondent trois fois moins : la part est **sous-estimée**, à 18,6 %. Le biais reste faible, environ un demi-point, parce que les mères de moins de 25 ans ne représentent que 11 % des naissances.
:::
