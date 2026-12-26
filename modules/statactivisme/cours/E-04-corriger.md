---
titre: Corriger la non-réponse et redresser
resume: Donner plus de poids aux personnes qui manquent, s'appuyer sur des totaux connus, et voir ce que cela change au biais et à la précision.
partie: Collecter des données
---

# Réparer après coup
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

::: centre
Les personnes qui n'ont pas répondu ne répondront plus. **Peut-on faire parler les autres à leur place ?**
:::

---

## L'idée

1 000 mères sont tirées. Les mères mariées répondent plus que les autres.

| | Tirées | Réponses | Taux de réponse | Chaque réponse compte pour |
|---|---|---|---|---|
| **Mariées** | 365 | 256 | 70 % | 1 / 0,7 = **1,43** |
| **Non mariées** | 635 | 254 | 40 % | 1 / 0,4 = **2,50** |

Chaque mère qui a répondu parle aussi pour celles **de son groupe** qui n'ont pas répondu.

---

## Un poids en trois étapes

::: incremental
1. **Le poids de sondage** : l'inverse de la probabilité d'être tiré.
2. **La correction de la non-réponse** : on divise ce poids par le taux de réponse de son groupe.
3. **Le redressement**, ou **calage** : on ajuste les poids pour retrouver des totaux connus par ailleurs.
:::

---

## Deux corrections, deux informations

::: colonnes
### Correction de la non-réponse
Il faut connaître une information sur les personnes tirées, **y compris celles qui n'ont pas répondu**.

Elle vient de la base de sondage : âge, commune, revenu fiscal…

|||
### Redressement
Il faut connaître un **total sur la population**, et la même variable chez les répondants.

Il vient du recensement ou d'un registre : nombre de femmes, nombre de personnes par âge…
:::

---

## Ce qu'un institut public a de plus

::: incremental
- L'INSEE et Statbel tirent dans des registres ou des fichiers fiscaux : ils connaissent l'âge et le quartier des personnes qui **refusent** de répondre.
- Un institut de sondage en ligne connaît ses inscrit·es, mais ne sait rien de celles et ceux qui ne se sont **jamais inscrits**. Pour cette absence-là, il ne peut que redresser.
:::

# Corriger la non-réponse

Reprenons un seul sondage, avec la non-réponse de la leçon précédente : 70 % de réponses chez les mères mariées, 40 % chez les autres.

```r
set.seed(2021)
SONDAGE <- tirer_echantillon(POPULATION, n = 1000,
                             reponse = if_else(MARIAGE, 0.7, 0.4)) |>
  group_by(MARIAGE) |>
  mutate(TAUX_REPONSE  = mean(REPOND),
         POIDS_CORRIGE = POIDS / TAUX_REPONSE) |>
  ungroup()

SONDAGE |>
  filter(REPOND) |>
  group_by(MARIAGE) |>
  summarise(REPONSES = n(),
            POIDS = mean(POIDS),
            TAUX_REPONSE = mean(TAUX_REPONSE),
            POIDS_CORRIGE = mean(POIDS_CORRIGE))
```

Comparons maintenant les deux estimations, sans et avec la correction.

```r
SONDAGE |>
  filter(REPOND) |>
  summarise(SANS_CORRECTION = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS),
            AVEC_CORRECTION = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS_CORRIGE))
```

::: note
**Lecture :** 18,3 % sans correction, 21,6 % avec. Sur ce sondage-là, la correction nous a **éloignés** de la vérité ! Le hasard du tirage s'est ajouté au reste. Faut-il abandonner la correction ?
:::

# Est-ce que ça marche à chaque fois ?

Un seul sondage ne prouve rien. Refaisons le calcul sur 200, en ajoutant simplement `NUMERO` dans le `group_by()`.

```r
set.seed(2021)
SONDAGES <- tirer_echantillon(POPULATION, n = 1000, replication = 200,
                              reponse = if_else(MARIAGE, 0.7, 0.4)) |>
  group_by(NUMERO, MARIAGE) |>
  mutate(POIDS_CORRIGE = POIDS / mean(REPOND)) |>
  ungroup()

SONDAGES |>
  filter(REPOND) |>
  group_by(NUMERO) |>
  summarise(SANS = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS),
            AVEC = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS_CORRIGE)) |>
  summarise(MOYENNE_SANS = mean(SANS), MOYENNE_AVEC = mean(AVEC),
            ECART_TYPE_SANS = sd(SANS), ECART_TYPE_AVEC = sd(AVEC))
```

::: note
**Lecture :** la moyenne passe de 16,6 % à 19,3 % : le biais a disparu. Mais l'écart-type monte de 1,6 à 1,8 : les estimations sont un peu **plus dispersées**.
:::

::: usage
**Pourquoi cette perte de précision ?** Les poids sont devenus inégaux. Une réponse qui compte pour 1 862 naissances déplace plus le résultat qu'une réponse qui compte pour 1 063. Plus les poids sont inégaux, plus le résultat dépend de quelques personnes.
:::

On supprime ici le biais contre une perte de précision.

# L'hypothèse cachée

Ça marche parce que nous avons corrigé avec **la bonne variable** : c'est le mariage qui décidait de la réponse, et nous le savions, puisque nous l'avions inventé.

Changeons le scénario. Cette fois, ce sont les mères qui ont transmis leur nom qui répondent plus, parce que le sujet les intéresse : 70 %, contre 45 % pour les autres.

```r
set.seed(2021)
tirer_echantillon(POPULATION, n = 1000, replication = 200,
                  reponse = if_else(NOM_MERE_TRANSMIS, 0.7, 0.45)) |>
  group_by(NUMERO, MARIAGE) |>
  mutate(POIDS_CORRIGE = POIDS / mean(REPOND)) |>
  filter(REPOND) |>
  group_by(NUMERO) |>
  summarise(SANS = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS),
            AVEC = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS_CORRIGE)) |>
  summarise(MOYENNE_SANS = mean(SANS), MOYENNE_AVEC = mean(AVEC))
```

::: piege
27,1 % sans correction, 26,5 % avec. La vérité est toujours 19,2 %. La correction ne sert presque à rien, et **rien dans les données ne permet de s'en apercevoir**.
:::

::: usage
**La règle :** la correction fonctionne si, **à l'intérieur de chaque groupe**, les personnes qui répondent ressemblent à celles qui ne répondent pas. C'est une hypothèse, pas un résultat. Elle est d'autant plus crédible que l'on dispose de beaucoup d'informations sur les absents.
:::

# Un exemple réel : le taux de chômage

Au premier trimestre 2021, 25 % des logements tirés pour l'enquête Emploi n'ont pas répondu. Les 18-24 ans, par exemple, représentent 10,2 % de la population étudiée, mais 9,0 % des réponses.

| Taux de chômage, métropole | |
|---|---|
| Sur les seules réponses | **7,7 %** |
| Après correction de la non-réponse | **8,1 %** |

::: usage
**Source :** P. Ardilly, L. Castell et P. Sillard, [Il y a sondage et sondage…](https://blog.insee.fr/il-y-a-sondage-et-sondage-2/), blog de l'INSEE, 2022.
:::

# Le redressement : s'appuyer sur un total connu

Même sans non-réponse, le hasard peut donner un échantillon un peu trop jeune ou un peu trop vieux. Or l'état civil nous donne la vraie répartition par âge des mères. Autant s'en servir.

```r
MARGES <- POPULATION |> count(AGEMERE_CAT, name = "VRAI_TOTAL")
MARGES
```

Pour chaque tranche d'âge, on multiplie les poids par le même nombre, choisi pour que leur somme tombe exactement sur `VRAI_TOTAL`.

```r
set.seed(2021)
SONDAGES <- tirer_echantillon(POPULATION, n = 1000, replication = 200) |>
  left_join(MARGES, by = "AGEMERE_CAT") |>
  group_by(NUMERO, AGEMERE_CAT) |>
  mutate(POIDS_CALE = POIDS * VRAI_TOTAL / sum(POIDS)) |>
  ungroup()

SONDAGES |>
  filter(NUMERO == 1) |>
  group_by(AGEMERE_CAT) |>
  summarise(AVANT = sum(POIDS), APRES = sum(POIDS_CALE), VRAI_TOTAL = mean(VRAI_TOTAL))
```

::: usage
**`left_join()`** ajoute à chaque ligne le total de sa tranche d'âge, en cherchant la même valeur de `AGEMERE_CAT` dans `MARGES`.

Avec une seule variable, on parle de **post-stratification**. Avec plusieurs, de **calage sur marges** : l'ordinateur cherche les poids les plus proches du départ qui respectent tous les totaux à la fois. L'INSEE utilise pour cela le package R `icarus` ; le package `survey` propose également la fonction `calibrate()`.
:::

# Le redressement et la précision

Regardons deux indicateurs : l'âge moyen du **père**, et la part de noms transmis. Lequel va profiter du redressement sur l'âge de la mère ?

```r
SONDAGES |>
  group_by(NUMERO) |>
  summarise(PERE_AVANT = mean(AGEPERE),
            PERE_APRES = weighted.mean(AGEPERE, POIDS_CALE),
            NOM_AVANT  = 100 * mean(NOM_MERE_TRANSMIS),
            NOM_APRES  = 100 * weighted.mean(NOM_MERE_TRANSMIS, POIDS_CALE)) |>
  summarise(PERE_AVANT = sd(PERE_AVANT), PERE_APRES = sd(PERE_APRES),
            NOM_AVANT  = sd(NOM_AVANT),  NOM_APRES  = sd(NOM_APRES))
```

::: note
**Lecture :** ce sont des écarts-types sur 200 échantillons. Pour l'âge du père, l'erreur baisse de 30 % : l'âge des deux parents est très lié. Pour le nom transmis, elle ne change presque pas.
:::

::: etape
**Ce que le redressement fait à la précision :**

1. Il l'**améliore** pour les indicateurs très liés aux variables de calage.
2. Il ne change presque **rien** pour les autres.
3. Il la **dégrade** si on cale sur trop de variables, ou si l'échantillon est très déformé : quelques personnes se retrouvent avec des poids énormes.
:::

# Quand une réponse manque dans le questionnaire

Jusqu'ici, la personne ne répondait à rien : c'est la **non-réponse totale**. Il arrive aussi qu'elle saute une question, souvent celle du revenu : c'est la **non-réponse partielle**.

On la corrige en général par **imputation** : on remplace le trou par une valeur plausible, par exemple la réponse d'une personne qui lui ressemble.

::: piege
Une valeur imputée n'est pas une réponse. Dans les micro-données, une colonne signale souvent les valeurs imputées. Si elles sont nombreuses pour votre indicateur, dites-le.
:::

# À vous de corriger

::: usage
**À vous !** Reprenez les 200 sondages de « Est-ce que ça marche à chaque fois ? », où la réponse dépend du mariage. Corrigez la non-réponse avec `AGEMERE_CAT` au lieu de `MARIAGE`. Le biais disparaît-il ?
:::

::: note cache Réponse
Non : la moyenne passe de 16,6 % à 16,7 %. L'âge est lié au mariage, mais il ne le remplace pas. Corriger avec une variable voisine de la bonne ne répare qu'une petite partie du biais.
:::
