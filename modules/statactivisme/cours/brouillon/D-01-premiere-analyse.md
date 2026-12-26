---
titre: Première analyse
resume: Première analyse - combien de mères transmettent leur nom de famille ?
partie: Produire une statistique
---

# La démarche : par où commencer ?

Face à une base de données inconnue, la tentation est de se jeter sur la question de recherche. C'est le meilleur moyen de produire des résultats faux : une colonne mal comprise, des valeurs manquantes non repérées, et toute l'analyse s'effondre.

**On avance toujours dans le même ordre.**

::: etape
**Étape 0 — La question de recherche.** Qu'est-ce que je cherche à savoir ? Que dit la loi ? Quelles hypothèses puis-je tester avec cette base ?

**Étape 1 — Le tableau dans son ensemble.** Combien de lignes, de colonnes ? Que représente une ligne ? Où sont les valeurs manquantes ?

**Étape 2 — Chaque variable, une à une.** Que mesure cette colonne ? Quel est son type ? Ses valeurs sont-elles crédibles ? M'est-elle utile ?

**Étape 3 — Les variables supplémentaires.** De quoi ai-je besoin qui n'existe pas encore dans la base ? Je les crée, et je les vérifie.

**Étape 4 — La question de recherche, pour de bon.** Je produis les tableaux qui répondent à la question, du plus simple au plus fin, puis je conclus.
:::

Bien sûr, il y aura des allers-retours dans vos étapes, car l'analyse d'une nouvelle variable créée vous donnera de nouvelles idées pour votre question de recherche. Mais ne grillez pas les étapes.

::: note
**Tenez un journal de bord.** Dans votre script, écrivez en commentaire ce que vous apprenez sur chaque variable : sa définition, ses problèmes, votre décision (je la garde / je la corrige / je l'abandonne). C'est ce journal qui deviendra la partie « données et méthode » de votre rapport.
:::

# La première analyse

Pour cette première analyse, on ne va pas chercher à expliquer le phénomène, juste le dénombrer pour commencer à le comprendre. L'analyse plus complète viendra après un volet complet sur les techniques de croisement de variables et de corrélation.

On se limite donc à cette question :

> **Combien de mères transmettent leur nom de famille à leur enfant ?**

Depuis 2005 en France, les parents peuvent choisir le nom de leur enfant : celui du père, celui de la mère, ou les deux. Sur le papier, c'est la fin d'une règle patriarcale. Un chiffre permet de voir si les pratiques ont suivi le droit : la part d'enfants qui portent le nom de leur mère.

Ce sera l'objectif de l'analyse ici : comprendre ce qu'a changé la loi, et comment cela s'est traduit dans les chiffres des naissances. Et, surtout, comprendre ce qu'il y a derrière les premiers résultats. 

# Étape 0 : ce que dit la loi

| Date | Texte | Ce qui change |
|---|---|---|
| Avant 2005 | Coutume, puis Code civil | L'enfant de parents mariés prend le nom du **mari**. L'enfant « naturel » prend le nom du parent qui l'a reconnu en premier, celui du **père** si les deux reconnaissances sont simultanées. |
| 4 mars 2002 | Loi relative au nom de famille (en vigueur au **1er janvier 2005**) | Les parents peuvent choisir : nom du père, de la mère, ou les deux accolés dans l'ordre de leur choix. Ce choix n'est possible que pour le premier enfant. **Sans déclaration, c'est le nom du père** qui s'applique. |
| 4 juillet 2005 | Ordonnance sur la filiation (en vigueur en 2006) | Fin de la distinction enfant « légitime » / « naturel ». La filiation **maternelle** est établie par l'acte de naissance ; le père non marié, lui, doit **reconnaître** l'enfant. |
| 17 mai 2013 | Loi ouvrant le mariage aux couples de même sexe | En cas de **désaccord** signalé à l'officier d'état civil, l'enfant porte les deux noms, dans l'ordre alphabétique. Sans déclaration, toujours le nom du père. |
| 2 août 2021 | Loi de bioéthique | PMA ouverte aux couples de femmes et aux femmes seules. Effet quasi nul sur les naissances de 2021. |
| 2 mars 2022 | Loi relative au choix du nom (en vigueur le 1er juillet 2022) | Chacun peut prendre le nom de l'autre parent comme nom d'usage, et changer de nom une fois dans sa vie par simple déclaration. Hors du champ de nos données. |

::: piege
**Un détail juridique qui change tout.** Quand la filiation n'est établie qu'à l'égard d'un seul parent, l'enfant prend **le nom de ce parent**. Un enfant dont la filiation paternelle n'est pas établie porte donc obligatoirement le nom de sa mère : **il n'y a aucun choix**. Le « nom de la mère » mélange ainsi deux situations très différentes : un choix des parents, ou l'absence de filiation paternelle.
:::

# Étape 0 : Aperçu de la base

::: note
**Trois questions à se poser dès le départ :**

1. **La base peut-elle y répondre ?** `db_nais` décrit les naissances de **2021**. Pour parler d'évolution, il faudra **importer d'autres années** et les empiler (dernière partie).
2. **Quelle est ma population ?** Les naissances vivantes de 2021 dont l'origine du nom est connue.
3. **Que mesure-t-on vraiment ?** La base dit **qui a transmis son nom**, pas **pourquoi**. Le « choix » ne s'observe pas : on ne peut que l'approcher par les situations où il est possible.
:::

# Étape 1 : la taille et l'aperçu

```r
dim(db_nais)
glimpse(db_nais)
```

::: note
**Unité statistique :** une ligne = **une naissance**. 742 052 naissances, 32 variables. Pas d'identifiant : on ne peut pas suivre une famille, ni savoir si deux naissances ont la même mère.
:::

# Étape 2 : la variable clé, ORIGINOM

```r
table(db_nais$ORIGINOM, useNA = "ifany")
```

::: note
**Lecture des codes :** 1 = père, 2 = mère, 3 = père-mère, 4 = mère-père, 5 = autre. Sur 741 291 naissances au nom connu, **46 789** enfants portent le seul nom de leur mère.

`ORIGINOM` est stockée comme un **nombre**, mais c'est une **catégorie** : la moyenne de `ORIGINOM` n'a aucun sens. **Décision :** on la recode en libellés, et on crée des indicateurs VRAI / FAUX.
:::

::: piege
**Lire les `NA` avec le dictionnaire des variables :**

- `ORIGINOM` : 761 `NA`, les **jugements déclaratifs** de naissance (naissance enregistrée par un tribunal) : l'origine du nom n'est pas connue ;

Notre variable centrale a donc 761 valeurs manquantes, toutes expliquées. **Décision :** on retirera ces lignes, et on le notera.
:::

# Étape 3 : retirer les jugements, recoder le nom

```r
db_orignom <- db_nais |>
  filter(!is.na(ORIGINOM)) |>
  mutate(
    NOM = case_when(
      ORIGINOM == 1 ~ "1_Père",
      ORIGINOM == 2 ~ "2_Mère",
      ORIGINOM == 3 ~ "3_Père-Mère",
      ORIGINOM == 4 ~ "4_Mère-Père",
      ORIGINOM == 5 ~ "5_Autre"
    ),
    NOM_MERE_SEUL     = ORIGINOM == 2,
    NOM_MERE_PREMIER  = ORIGINOM %in% c(2, 4),
    NOM_MERE_TRANSMIS = ORIGINOM %in% c(2, 3, 4)
  )

nrow(db_nais) - nrow(db_orignom)   # 761 lignes retirées
```

::: usage
**Trois indicateurs, trois définitions.** « Transmettre son nom » peut vouloir dire le donner **seul**, le donner **en premier**, ou le donner **d'une manière ou d'une autre**. Aucun n'est « le bon » : durant les calculs, autant les montrer tous, et dire lequel on commente ensuite. Choisir sa définition, c'est déjà choisir son résultat.
:::

Avant de calculer le comptage de la variable `ORIGINOM` et des autres indicateurs, posez-vous la question : selon vous, quelle est la modalité la plus fréquente ? Sans doute `"1_Père"`. Mais qu'en est-il des autres modalités ? Il est toujours utile de se poser la question avant de voir le résultat, pour confronter vos préjugés aux résultats de la base de données.

# Étape 4 : le chiffre de départ

```r
db_orignom |>
  count(NOM) |> 
  arrange(desc(n))
```

L'ordre des attributions du nom de famille est donc :
::: etape
- Le nom du père seul avec 598 031 naissances
- L'association père-mère avec 74 594 naissances
- Le nom de la mère seul avec 46 789 naissances
- L'association mère-père avec 20 985 naissances
:::

```r
db_orignom |>
  summarise(NB_NAISSANCES     = n(),
            NOM_MERE_SEUL     = mean(NOM_MERE_SEUL),
            NOM_MERE_PREMIER  = mean(NOM_MERE_PREMIER),
            NOM_MERE_TRANSMIS = mean(NOM_MERE_TRANSMIS))
```

::: note
**Lecture :** en 2021, **6,3 %** des enfants portent le seul nom de leur mère, **9,1 %** le portent seul ou en premier, **19,2 %** le portent d'une manière ou d'une autre. Autrement dit, plus de huit enfants sur dix portent encore le seul nom du père, seize ans après la loi.
:::

# Étape 4 : mariage, reconnaissance, filiation

Un nombre seul ne veut pas dire grand-chose. On peut ajouter quelques variables pour savoir si les parents sont marié·es et si le père a reconnu l'enfant.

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

# Vérification : un enfant de parents mariés n'a pas besoin d'être reconnu
db_orignom |> count(MARIAGE, RECONNU_PERE)
db_orignom |> count(FILIATION)
```

::: note
**Lecture :** aucun enfant de parents mariés n'a de reconnaissance, comme l'annonce le dictionnaire. On obtient trois groupes : 270 679 naissances de parents mariés, 348 796 reconnues par le père, et **121 816 sans reconnaissance du père enregistrée** dans le fichier (26 % des naissances hors mariage).
:::


# Étape 4 : un premier croisement

```r
db_orignom |>
  count(NOM,FILIATION) |>
  pivot_wider(names_from = 'FILIATION', values_from = 'n')
```

::: note
**Lecture :** un tableau de comptage n'est pas facile à lire directement. Il faudrait transformer les effectifs en pourcentages, ce qui est le sujet d'une leçon spécifique. Nous allons nous en passer ici, grâce à l'avantage des variables VRAI / FAUX : la moyenne d'une telle variable est la proportion de VRAI.
:::

# Étape 4 : le facteur décisif, la filiation

```r
db_orignom |>
  group_by(FILIATION) |>
  summarise(NB = n(),
            NOM_MERE_SEUL    = mean(NOM_MERE_SEUL),
            NOM_MERE_PREMIER = mean(NOM_MERE_PREMIER))
```

::: note
**Lecture :** ce tableau permet la comparaison des filiations : 

- Parents mariés : **0,4 %** des enfants portent le seul nom de la mère ;
- Non mariés, reconnu par le père : **0,9 %** ;
- Non mariés, sans reconnaissance du père enregistrée : **34,9 %**.

L'écart n'est pas de quelques points : il est de **un à quarante**. Le chiffre général de 6,3 % ne mesure donc pas une conquête de l'égalité : neuf enfants sur dix qui portent le seul nom de leur mère sont dans ce troisième groupe.
:::

::: piege
**« Sans reconnaissance enregistrée » ne veut pas dire « sans père ».** Dans ce groupe, 52 % des enfants portent le nom du père seul, et 13 % les deux noms : leur père est donc bien connu. Le fichier ne dit pas pourquoi sa reconnaissance n'y figure pas. On peut dire que le nom de la mère seul se transmet surtout **hors mariage et sans reconnaissance du père enregistrée**, mais pas compter les pères absents.
:::
