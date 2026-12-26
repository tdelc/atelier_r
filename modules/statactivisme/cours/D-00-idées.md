---
titre: Première analyse
resume: TEST
partie: Produire une statistique
---

# Quelle lecon ?

## La démarche : par où commencer ?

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



# Étape 0

## le contexte

Se renseigner à l'avance sur tous les éléments autour de la question de recherche, mais aussi sur l'aperçu de la ou des bases de données (ici je parlerais souvent en théorie de LA base de données, mais c'est réthorique, il peut en avoir plusieurs)

## Aperçu de la base

::: note
**Trois questions à se poser dès le départ :**

1. **La base peut-elle y répondre ?** Seule ou faudra-t-il prévoir d'autres bases en complément
2. **Quelle est ma population ?** Notamment y'a-t-il un biais de couverture ? Une partie de la population non couverte par la base (par exemple : ménage collectif pour les enquêtes Eurostat)
3. **Que mesure-t-on vraiment ?** Cherchez les définitions de chaque indicateur
:::

# Étape 1 : la taille et l'aperçu

```r norun
dim(db_nais)
glimpse(db_nais)
```

::: note
**Unité statistique :** une ligne = ? Il est essentiel de comprendre ce qu'est une observation avant de continuer.
:::

# Étape 2

## Aperçu de toute les variables

glimpse

Important ici : notez quelles sont les variables catégorielle, numérique, textuelle. Réexpliquez ici la différence.

## Sur chaque variable

Pour chaque variable, il faut passer du temps individuellement. Deux manière très simple selon le type de variable

Numérique : hist + summary
Catégorielle : table

Il faut aussi, durant cette phase, penser à des variantes de chacune de ces variables. Par exemple, des variables VRAI/FAUX (mariage ?), ou des variables de catégorisation (age). Les variables de base dans la base ne sont pas les meilleures pour la compréhension et la diffusion du sujet. Ne pas hésitez à en créer beaucoup, ce n'est pas perdu.

Et, à chaque fois que vous créer une variable, vérifier son résultat : soit avec un tirage aléatoire dans la base, soit avec un calcul plus précis (group_by avec l'ancienne et la nouvelle définition par exemple)

Et un autre point intéressant, qui commence à faire un peu d'analyse sans la faire : regarder le lien entre deux variables :
deux quanti : plot()
deux quali : table (avec prop.table)

## Sur la variable clé

Faites un focus sur votre ou vos variablse la/les plus importantes de votre base de données. Vous devez les connaître par coeur : la nomenclature, le nombre de missing, les min, max, mediane, moyenne, chaque modalité.

```r
table(db_nais$ORIGINOM, useNA = "ifany")
```

::: piege
Si une variable est catégorielle, il peut être utile de, tout de suite, la renommer en variable textuelle ou , comme nous le verrons ici, en variable catégorielle (facteur). Cela évite l'erreur d'une moyenne qui n'aurait aucun sens.
:::

::: piege
**Lire les `NA` avec le dictionnaire des variables :**
:::



# Étape 3 : ajoutez les variables importantes

Ici, reposez vous la question de recherche. Comment celle-ci est-elle comprise dans les médias ? Par vos proches ? Par vos adversaires politiques. Vous devez maîtriser les variables que vous créer, et en concevoir des aussi proches que possible du sujet d'intérêt.

::: usage
Pour l'exemple : **Trois indicateurs, trois définitions.** « Transmettre son nom » peut vouloir dire le donner **seul**, le donner **en premier**, ou le donner **d'une manière ou d'une autre**. Aucun n'est « le bon » : durant les calculs, autant les montrer tous, et dire lequel on commente ensuite. Choisir sa définition, c'est déjà choisir son résultat.
:::

# Étape 4 

## le chiffre de départ

Une analyse part d'un premier chiffre, celui qui au final servira peut être d'introduction. Ou alors celui qui vous sert, pour vous, pour vous lancer. Celui qui va convaincre votre collectif de se mobiliser. Ici, pas besoin de grand calcul, de multiples sous population. Si l'idée et son calcul, tant mieux. Si non, tant pis.

## Son explication par d'autres variables

(Claude, j'aurais besoin de ton aide pour être sûr de ne rien oublier ici)

### Explication par comparaison entre sous population

Ici, l'idée c'est de calculer le même indicateur selon plusieurs sous groupe, on parle de breakdown souvent en statistique publique. Comme la définition de la variable d'intérêt (disons l'indicateur) est la même, comme les données proviennent de la même source, il est facile de comparer des moyennes, des médianes, etc..

Je ne montre pas dans ce cours comment prouver qu'une différence est significative ou non. De toute manière, cela nécessite beaucoup d'hypothèses rarement réunies, et il s'agit souvent d'un argument d'autorité peu pertinent.

Exemple : les intervalles de confiance des sondages d'opinions politique, pour assurer qu'ils ont raisons de parler de différence entre candidats. Sauf que les hypothèses de base ne sont pas respectées.


### Explication par comparaison entre année

On pourrait croire que c'est la même chose que par sous population. Mais ici, la collecte des données n'est pas la même, et d'autres phénomènes peuvent exister. Néanmoins, techniquement parlant, c'est la même chose.

### Explication par corrélation avec une autre variable continue

(Claude, ici, en fait, pour cette section, il faudrait trouver sur Internet, ou faire, un schéma selon si la variable d'intérêt et continue ou catégorielle, ainsi que les variables explicatives. Je ne veux pas faire trop schématique mais je crois que c'est utile ici)

Si notre indicateur est continue et qu'une autre, potentiellement explicative, l'est également, commencez par simplement en faire un graphique de nuage de point. (si trop de données, échantillon). Cela peut déjà vous faire comprendre qu'un phénomène est en jeu.

Si rien n'apparaît directement, il peut être intéressant de jouer sur les échelles des abscisses et/ou des ordonnées. Je ne parle pas ici de manipuler les axes, juste de changer en log par exemple pour les déformer, faisant parfois apparaître des dynamiques cachés par le repère orthonormal (qui laisse supposer une relation linéaire entre les variables).

### Explication par catégorisation par une autre variable continue

Si la variable explicative est continue, vous pouvez aussi la discrétiser (par exemple des catégories d'âge), et ainsi calculer une moyenne de votre indicateur par tranche d'âge.

Cela revient à la comparaison d'avant.

... (Claude, à toi de voir, j'en ai sans doute raté)

## Classer les effets

C'est difficile d'expliquer cela sans faire d'économétrie, mais tout les effets n'ont pas le même niveau d'importance. Il faut essayer de comprendre quelles sont les différences les plus flagrantes, et quelles sont celles les plus anecdotiques.

Pour cela, sans forcément faire de la statistiques inférentielles, vous pouvez faire un échantillon de votre base, et refaire le calcul, un effet fort restera présent, un effet faible disparaîtra, sera même inversé.

## Méfier vous des corrélations trompeuses

Ici, deux trucs : corrélation falacieuse : fausse, juste dans l'échantillon par coup de pas de bol.
Et les corrélations à cause d'une troisième source commune. (l'exemple des tueurs en série et du chocolat)

## Soyez curieux·se

Le fait de rebondir sur les anomalies, les surprises, de creuser les éléments contradictoire.

Le but, c'est qu'à la fin, vous soyez à l'aise avec tout le contenu, ce qui marche pour vous, ce qui marche moins. D'où le fait des notes, pour justement avoir des réponses à fournir.

Plus vous ferez ce travail en amont, plus vous serez à l'aise pour défendre votre sujet ensuite, lors qu'il sera attaqué.