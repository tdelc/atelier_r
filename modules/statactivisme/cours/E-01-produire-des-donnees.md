---
titre: D'où viennent les données ?
resume: Registre, recensement, sondage, comptage militant - comment les données sont collectées, et ce que chaque méthode laisse de côté.
partie: Collecter des données
---

# D'où viennent les données ?
format: slide

::: centre
Jusqu'ici, les données étaient déjà là. **Qui les a collectées, et comment ?**
:::

---

## Quatre façons de collecter

| Origine | Principe | Exemple |
|---|---|---|
| **Registre, fichier administratif** | on réutilise des données collectées pour gérer autre chose | les naissances (état civil) |
| **Recensement** | on vise toute la population | le recensement de la population |
| **Enquête par sondage** | on interroge un échantillon, puis on extrapole | la pauvreté (EU-SILC) |
| **Comptage militant** | on rassemble des cas, un par un | les féminicides |

---

## Ce que chaque origine laisse de côté

::: incremental
- **Registre** : ne voit que ce que l'administration enregistre. Un registre des plaintes compte des plaintes, pas des violences.
- **Recensement** : peu de questions, lourd et coûteux.
- **Sondage** : marge d'erreur, petits groupes mal mesurés, personnes jamais interrogées. EU-SILC ne couvre que les ménages privés : ni les prisons, ni les maisons de repos, ni la rue.
- **Comptage militant** : ne voit que les cas connus. C'est un **minimum**.
:::

---

## Les mots trompent : le « recensement »

::: colonnes
**En France**

Dans les communes de 10 000 habitants ou plus, on interroge chaque année un **échantillon** de 8 % des logements. Le recensement y est donc un sondage.

|||
**En Belgique**

Depuis 2011, plus personne ne reçoit de questionnaire. Le recensement est calculé à partir des **registres**.
:::

::: usage
Ne vous fiez pas au nom de l'opération. Cherchez comment les données ont été collectées, dans la rubrique « méthodologie » ou « source ».
:::

---

## Compter ce que personne ne compte

Quand aucun registre n'existe, des collectifs font le travail eux-mêmes : les féminicides à partir de la presse, les morts de la rue à partir des signalements des associations.

::: incremental
- Une **définition** écrite avant de commencer : qui compte-t-on, et qui ne compte-t-on pas ?
- Une **source** notée pour chaque cas.
- Une phrase honnête : « **au moins** 120 cas », et non « 120 cas ».
:::

# Le sondage, étape par étape
format: slide

## De la population au chiffre

![Population, base de sondage, échantillon, répondants : à chaque étape, des personnes disparaissent](images/du_terrain_au_chiffre.svg){width=96%}

---

## Quatre mots à ne pas confondre

::: incremental
- **La population** : les personnes dont on veut parler. Exemple : les mères qui ont eu un enfant en 2021.
- **La base de sondage** : la liste dans laquelle on tire. Un registre, un fichier d'adresses, des numéros de téléphone…
- **L'échantillon** : les personnes tirées dans cette liste.
- **Les répondantes et les répondants** : celles et ceux qui ont vraiment répondu.
:::

::: centre
Le chiffre publié vient des **répondants**. La phrase publiée parle de la **population**.
:::

---

## Deux grandes familles de sondages

::: colonnes
### Aléatoire
Les personnes sont tirées au sort dans une liste.

Chacune a une **probabilité connue** d'être choisie.

C'est ce que font l'INSEE et Statbel pour leurs enquêtes auprès des ménages.

|||
### Empirique
Les personnes sont choisies autrement : quotas, volontaires, panels en ligne.

La probabilité d'être choisie est **inconnue**.

C'est ce que font la plupart des sondages d'opinion.
:::

::: centre
Un même mot, « sondage », pour deux méthodes très différentes.
:::

---

## Les tirages aléatoires

| Tirage | Principe | Effet |
|---|---|---|
| **Simple** | tout le monde a la même chance | le plus facile à comprendre |
| **Stratifié** | on découpe la population en groupes, et on tire dans chacun | plus précis, et les petits groupes sont assurés d'être là |
| **À plusieurs degrés** | on tire des communes, puis des ménages dans ces communes | moins cher sur le terrain, souvent moins précis |

Dans tous les cas, on sait calculer la chance qu'avait chaque personne d'être tirée.

---

## Les autres méthodes

| Méthode | Principe | Le problème |
|---|---|---|
| **Quotas** | on remplit des cases : tant de femmes, tant d'ouvriers… | dans chaque case, qui a accepté de répondre ? |
| **Access panel** | on interroge des personnes inscrites sur un site de sondages, souvent récompensées | qui s'inscrit sur ce genre de site ? |
| **Volontaires** | un lien circule, répond qui veut | répondent surtout les personnes concernées ou en colère |

Un sondage d'opinion classique combine les deux premières : des quotas dans un access panel.

---

## Le plan de cette partie

| Leçon | Question |
|---|---|
| **Créer sa propre base** | Comment collecter soi-même, en protégeant les personnes ? |
| **Extrapoler** | Comment 1 000 personnes peuvent-elles parler pour 740 000 ? |
| **Les biais** | Pourquoi un grand échantillon peut-il se tromper ? |
| **Corriger** | Que peut-on réparer, et à quel prix ? |
| **Il y a sondage et sondage** | Que vaut un sondage en ligne ? |

::: note
**Notre terrain d'essai :** la base des naissances de 2021. Nous connaissons la vraie réponse, puisque nous avons presque toutes les naissances. Nous allons donc pouvoir **faire semblant** de sonder, et regarder de combien on se trompe.
:::

# À vous de jouer

Pour chaque chiffre, quelle est l'origine la plus probable des données ? Et qui manque ?

1. Le nombre de personnes au chômage inscrites à France Travail.
2. Le taux de chômage publié par l'INSEE.
3. « 63 % des Français favorables à… », en une d'un journal.
4. Le nombre de personnes mortes à la rue cette année.

::: note cache Voir les réponses
1. Un **fichier administratif**. Il manque les personnes sans emploi qui ne sont pas ou plus inscrites.
2. Un **sondage aléatoire**, l'enquête Emploi. Elle ne couvre que les logements ordinaires : ni les personnes en foyer, en prison ou à la rue.
3. Le plus souvent un **sondage empirique**, par quotas dans un access panel. Il manque les personnes qui ne s'inscrivent pas à ces panels, sans que l'on sache bien qui elles sont.
4. Un **comptage militant**, tenu par des associations. Il manque les décès que personne ne leur a signalés.
:::
