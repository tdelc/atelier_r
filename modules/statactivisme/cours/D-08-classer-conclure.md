---
titre: Classer les effets et conclure
resume: Distinguer l'essentiel de l'anecdotique, creuser les surprises, rédiger une conclusion et préparer sa défense.
partie: Produire une statistique
---

# Tous les effets ne se valent pas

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

Au fil des leçons, nous avons trouvé beaucoup d'écarts. Mettons-les côte à côte, pour un même indicateur : la part de mères qui transmettent leur nom, seul ou accolé.

| Comparaison | Part la plus faible | Part la plus forte | Écart |
|---|---|---|---|
| Métropole / outre-mer (naissance) | 18,0 % | 39,7 % | **21,7 points** |
| Parents mariés / non mariés | 6,7 % | 26,4 % | **19,7 points** |
| Situation professionnelle de la mère | 17,8 % | 23,3 % | 5,5 points |
| Mère française / étrangère | 15,6 % | 20,0 % | 4,4 points |
| Fille / garçon | 19,1 % | 19,4 % | 0,3 point |

::: etape
**Pour classer un effet, regardez trois choses :**

1. **La taille de l'écart**, en points.
2. **La taille des groupes.** L'outre-mer a le plus grand écart, mais compte 5 % des naissances. Le mariage partage toute la population, 37 % d'un côté et 63 % de l'autre : il pèse bien plus dans le chiffre national.
3. **La solidité.** L'écart résiste-t-il quand on contrôle une autre variable ? Celui entre Françaises et étrangères disparaît à mariage égal.
:::

# Tester la solidité avec un échantillon

Un moyen simple de savoir si un écart est fort : tirer un petit échantillon de la base et refaire le calcul.

```r
PETIT <- db_orignom |> sample_n(1000)

PETIT |>
  group_by(MARIAGE) |>
  summarise(NB = n(), PART = 100 * mean(NOM_MERE_TRANSMIS))

PETIT |>
  group_by(SEXE) |>
  summarise(NB = n(), PART = 100 * mean(NOM_MERE_TRANSMIS))
```

::: usage
**À vous !** Relancez ce code plusieurs fois. L'écart entre mariés et non mariés est-il toujours dans le même sens ? Et l'écart entre garçons (1) et filles (2) ?
:::

# Soyez curieux·se

Creusez ce qui surprend, ce qui se contredit, ce qui ne colle pas. Dans notre premier classement par département, l'outre-mer arrive en tête. Mais juste derrière ?

```r
db_orignom |>
  group_by(DEPNAIS) |>
  summarise(NB = n(),
            NOM_MERE_SEUL = mean(NOM_MERE_SEUL)) |>
  arrange(desc(NOM_MERE_SEUL))
```

Les Ardennes (`08`) sont à 15 % et la Sarthe (`72`) à 13 %, au moins deux fois la moyenne nationale. Pourquoi elles ?

```r
db_orignom |>
  filter(DEPNAIS %in% c("08", "72")) |>
  count(DEPNAIS, FILIATION, NOM) |>
  pivot_wider(names_from = NOM, values_from = n, values_fill = 0)
```

::: note
Je n'ai ici la réponse : Particularité locale, ou particularité d'enregistrement ? On peut avancer : comparer avec les départements voisins, regarder d'autres années, appeler une maternité ou écrire à l'INSEE.
:::

Le but est qu'à la fin vous soyez à l'aise avec tout le contenu : ce qui marche pour vous, et ce qui marche moins. Plus ce travail est fait en amont, plus vous serez solide quand votre sujet sera attaqué.

# Conclure en trois temps

::: etape
1. **Les faits** : les chiffres, avec leur unité, leur population et leur année.
2. **L'interprétation** : ce qu'ils signifient ensemble, et ce qu'ils ne disent pas.
3. **Les limites** : ce qui pourrait fragiliser le résultat.
:::

Essayez d'abord de rédiger la vôtre, en cinq ou six lignes.

::: note cache Une conclusion possible
**Les faits.** En 2021, 6,3 % des enfants nés en France portent le seul nom de leur mère, et 19,2 % le portent seul ou accolé à celui du père. Pour 91 % des enfants au seul nom de la mère, les parents ne sont pas mariés et aucune reconnaissance du père n'est enregistrée. Quand les parents sont mariés ou que le père a reconnu l'enfant, 86 % des enfants portent le seul nom du père, et 0,7 % le seul nom de la mère. Depuis 2014, le seul nom de la mère n'a presque pas bougé ; c'est le double nom qui progresse, de 10 % à 15 % des naissances en 2025.

**L'interprétation.** Porter le seul nom de sa mère est rarement le signe d'un choix des parents : c'est le plus souvent le nom que la loi donne quand la filiation avec le père n'est pas établie. Quand le choix existe, la règle ancienne domine toujours, surtout dans le mariage. La loi a ouvert une possibilité, et les pratiques changent lentement, par le double nom.

**Les limites.** La reconnaissance est mal enregistrée dans une partie des départements. La base ne dit ni qui a décidé, ni s'il y a eu discussion. Elle décrit la situation autour de la naissance : une reconnaissance ou un nom peuvent changer ensuite.
:::

# Préparer sa défense

Relisez votre journal de bord en vous mettant à la place de quelqu'un qui veut démolir votre travail.

| On vous dira… | Vous pouvez répondre… |
|---|---|
| « Vous prenez la définition qui vous arrange. » | Nous en montrons trois, de 6 % à 19 %. La conclusion tient avec les trois. |
| « C'est une question de culture, regardez les étrangères. » | À mariage égal, l'écart disparaît. |
| « Vos données sont mauvaises. » | Une variable l'est en partie, nous l'écrivons. Sans elle, l'écart entre parents mariés et non mariés est toujours là. |
| « Les couples choisissent librement le nom du père. » | Peut-être. La base ne mesure pas le choix. Mais sans déclaration, c'est en général ce nom qui s'applique. |
| « Corrélation n'est pas causalité. » | Oui. Nous décrivons des écarts, et nous disons lesquels résistent. |

::: usage
**Avant de publier**, demandez-vous aussi qui votre chiffre peut blesser ou exposer. Un classement des départements d'outre-mer ou des mères étrangères, sorti de son contexte, peut servir à l'inverse de ce que vous défendez. Mettez l'explication dans la même phrase que le chiffre, pas trois pages plus loin.
:::

# À vous de mener une analyse

::: etape
Choisissez une question sur `db_nais`, et refaites tout le chemin :

1. Une question, deux hypothèses qui peuvent être fausses.
2. Les variables utiles, avec une fiche de synthèse.
3. Au moins deux définitions de votre indicateur.
4. Le chiffre de départ, puis trois comparaisons.
5. Un contrôle par une troisième variable.
6. Une conclusion en trois temps, et deux objections avec leur réponse.
:::

::: usage
**Quelques pistes :** l'écart d'âge entre les parents, les naissances de parents non mariés selon la taille de la ville, les naissances multiples selon l'âge de la mère, les parents sans activité.
:::
