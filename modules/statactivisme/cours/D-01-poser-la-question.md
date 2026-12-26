---
titre: Poser la question
resume: La démarche complète, puis l'étape 0 - le contexte, les hypothèses et ce que la base peut dire.
partie: Produire une statistique
---

# La démarche
format: slide

::: centre
Une base inconnue, une question qui vous tient à cœur : **par où commencer ?**
:::

La tentation est de se jeter sur la question de recherche. C'est le meilleur moyen de produire des résultats faux : une colonne mal comprise, des valeurs manquantes non repérées, et toute l'analyse s'effondre.

---

## On avance toujours dans le même ordre

::: incremental
- **Étape 0. La question.** Qu'est-ce que je cherche à savoir ? Que dit la loi ? Quelles hypothèses ?
- **Étape 1. Le tableau.** Combien de lignes, de colonnes ? Que représente une ligne ?
- **Étape 2. Chaque variable, une à une.** Que mesure-t-elle ? Est-elle crédible ?
- **Étape 3. Les variables à créer.** De quoi ai-je besoin qui n'existe pas encore ?
- **Étape 4. La question, pour de bon.** Des tableaux, du plus simple au plus fin, puis une conclusion.
:::

---

## Des allers-retours, mais pas de raccourci

Une nouvelle variable vous donnera de nouvelles idées pour votre question de recherche : vous reviendrez en arrière, et c'est normal.

::: centre
Mais **ne grillez pas les étapes**.
:::

---

## Tenir un journal de bord

Dans votre script, notez en commentaire ce que vous apprenez sur chaque variable : sa définition, ses problèmes, votre décision.

```r norun
# ORIGINOM : origine du nom de l'enfant, 5 codes (1 = père, 2 = mère...)
# Problème : 761 NA, ce sont les jugements déclaratifs
# Décision : je retire ces lignes, et je l'écris dans la méthode
```

Il deviendra la partie « données et méthode » de votre rapport, et vos réponses le jour où l'on contestera votre chiffre.

---

## Le plan de cette partie

| Étape | Leçons |
|---|---|
| **0** | Poser la question |
| **1 et 2** | Connaître ses variables |
| **3** | Construire ses indicateurs |
| **4** | Les pourcentages d'un tableau croisé |
| **4** | Comparer des groupes et des années |
| **4** | Croiser avec une variable numérique |
| **4** | Tenir compte d'une troisième variable |
| **4** | Classer les effets et conclure |

# Notre question
format: slide

::: centre
Combien de mères transmettent leur nom de famille à leur enfant ?

Et quand elles le font, **est-ce vraiment un choix ?**
:::

---

## Ce que nous savons déjà

Dans la partie « Lire une base de données », nous avons **compté** les enfants qui portent le nom de leur mère :

- **46 789** portent son seul nom ;
- **142 368** le portent seul ou accolé à celui du père.

Sur le papier, la loi appliquée depuis 2005 met fin à une règle patriarcale. La part d'enfants qui portent le nom de leur mère permet de voir **si les pratiques ont suivi le droit**.

Encore faut-il comprendre ce qu'il y a derrière ce premier chiffre.

# Étape 0 : le contexte
format: slide

## Se renseigner avant d'ouvrir la base

::: incremental
- **La loi** et son histoire
- **Les publications** des instituts statistiques, les travaux de recherche
- **La presse** : comment le sujet est-il présenté ?
- **Vos adversaires politiques** : quels chiffres utilisent-ils déjà ?
:::

---

## Avant 2005 : le nom du père

| Situation | Nom de l'enfant |
|---|---|
| Parents **mariés** | celui du mari |
| Parents **non mariés** | celui du parent qui l'a reconnu en premier, et celui du **père** si les deux l'ont fait en même temps |

Une coutume d'abord, inscrite ensuite dans le Code civil.

---

## Depuis 2005 : un choix, avec une règle par défaut

La loi du **4 mars 2002** s'applique depuis le **1er janvier 2005**. Les parents peuvent donner :

- le nom du père ;
- le nom de la mère ;
- les deux, dans l'ordre de leur choix.

Le choix fait pour le premier enfant vaut pour les suivants.

::: piege
**Sans déclaration, c'est en général le nom du père** qui s'applique.
:::

---

## Les autres textes à connaître

| Date | Ce qui change |
|---|---|
| **4 juillet 2005** | La filiation maternelle est établie par l'acte de naissance. Le père non marié doit **reconnaître** l'enfant. |
| **17 mai 2013** | En cas de **désaccord** signalé, l'enfant porte les deux noms, dans l'ordre alphabétique. |
| **2 août 2021** | PMA ouverte aux couples de femmes et aux femmes seules. Effet quasi nul sur les naissances de 2021. |
| **2 mars 2022** | Un·e adulte peut prendre le nom de son autre parent, ou les deux, par simple déclaration. Hors du champ de nos données. |

---

## Un détail juridique qui change tout

Quand la filiation n'est établie qu'avec **un seul parent**, l'enfant prend le nom de ce parent. Si c'est la mère, il n'y a **aucun choix**.

::: centre
« Porter le nom de sa mère » peut être **une décision des parents**, ou **l'application automatique de la loi**.
:::

# Étape 0 : les hypothèses
format: slide

## Une hypothèse peut être fausse

::: colonnes
**Ne se teste pas avec un tableau**

« Le patriarcat existe. »

|||
**Se teste**

« Le nom de la mère est plus souvent transmis hors mariage. »
:::

::: usage
Pour chaque hypothèse, demandez-vous : **quel résultat me donnerait tort ?** Si aucun ne le peut, reformulez.
:::

---

## Nos hypothèses, et ce qu'il faut pour les tester

| Hypothèse | Variables |
|---|---|
| Le nom de la mère reste rare, plus de 15 ans après la loi | `ORIGINOM` |
| Il est surtout transmis seul quand la filiation du père n'est pas établie | `AMAR`, `ARECP`, `ARECC` |
| Les jeunes mères le transmettent plus | `AGEMERE` |
| La nationalité, l'activité ou le territoire jouent aussi | `INDNATM`, `SITUATMR`, `DEPNAIS` |
| Les pratiques changent avec le temps | une autre source |

## Les écrire avant de calculer : Après avoir vu le résultat, on trouve toujours **une bonne raison d'avoir raison**.

# Étape 0 : que peut dire la base ?
format: slide

## Trois questions dès le départ

::: incremental
1. **La base peut-elle répondre ?** Seule, ou avec d'autres sources ?
2. **Quelle est ma population ?** Qui n'est pas couvert ?
3. **Que mesure-t-on vraiment ?** Quelle est la définition de chaque indicateur ?
:::

---

## Le biais de couverture

Une partie de la population peut être **absente** de la base.

Par exemple, les enquêtes européennes sur les revenus ne couvrent que les ménages ordinaires : ni les prisons, ni les maisons de retraite, ni les personnes sans domicile.

::: centre
Une étude sur la pauvreté ne voit pas les personnes sans domicile
:::

---

## Et pour db_nais ?

Essayez de répondre aux trois questions avant de regarder.

1. **La base peut-elle répondre ?** Seule, ou avec d'autres sources ?
2. **Quelle est ma population ?** Qui n'est pas couvert ?
3. **Que mesure-t-on vraiment ?** Quelle est la définition de chaque indicateur ?

::: note cache Réponse
1. Elle ne décrit que les naissances de **2021**. Pour parler d'évolution, il faudra une autre source.
2. Les naissances vivantes enregistrées en France. C'est un registre, la couverture est très bonne.
3. Elle dit **quel nom** l'enfant a reçu, pas **pourquoi**.
:::

---

## À vous !

Prenez un sujet qui compte pour votre collectif, et écrivez :

::: etape
1. une **question** ;
2. deux **hypothèses** qui peuvent être fausses ;
3. l'**indicateur** qui permettrait de tester chacune.
:::
