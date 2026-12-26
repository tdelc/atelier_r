---
titre: Un visuel qui se suffit
resume: Pourquoi mettre en forme, ce qu'un tableau ou un graphique doit contenir pour circuler sans vous, et pour quel usage militant.
partie: Mettre en forme une statistique
---

# Montrer ce qu'on a trouvé
format: slide

::: centre
L'analyse est finie, la conclusion est rédigée.

**Qui va la lire ?**
:::

---

## Les mêmes chiffres, deux graphiques

::: colonnes
### Pour soi
![Diagramme en barres brut, sans titre ni unité, avec des noms de colonnes en guise d'axes](images/nom_avant.png)
|||
### Pour les autres
![Le même diagramme, avec un titre, des pourcentages, une couleur qui guide la lecture et une source](images/nom_apres.png)
:::

Les données n'ont pas changé. Le second graphique, lui, peut être compris par quelqu'un qui n'a pas suivi ce cours.

---

## Des graphiques qui ont servi une lutte

::: incremental
- **Florence Nightingale, 1858.** Son diagramme montre que les soldats britanniques meurent surtout de maladies évitables, bien plus que de leurs blessures. Il vise des responsables politiques et militaires, pour obtenir une réforme sanitaire des hôpitaux.
- **W. E. B. Du Bois, 1900.** Avec une équipe de l'université d'Atlanta, il présente à l'Exposition universelle de Paris une soixantaine de graphiques dessinés à la main sur la vie des Noirs américains, contre les préjugés racistes de l'époque.
:::

::: usage
**Pour les voir :** [Nightingale](https://www.mcgill.ca/oss/article/how-florence-nightingale-used-data-visualization-save-lives) (université McGill) et [Du Bois](https://www.smithsonianmag.com/history/first-time-together-and-color-book-displays-web-du-bois-visionary-infographics-180970826/) (Smithsonian), en anglais.
:::

# Un visuel voyage sans vous
format: slide

## Ce qui arrive à un graphique publié

::: incremental
- Quelqu'un en fait une **capture d'écran**.
- Il est **repartagé** sans votre texte, parfois des mois plus tard.
- Il est lu en **quelques secondes**, sur un téléphone.
- Il arrive chez des gens qui **ne sont pas d'accord** avec vous.
:::

::: centre
Tout ce qui n'est pas **dans l'image** finira par disparaître.
:::

---

## Ce que l'image doit contenir

| Élément | La question à laquelle il répond |
|---|---|
| **Titre** | Qu'est-ce que je dois retenir ? |
| **Sous-titre** | Quel indicateur, dans quelle unité, où et quand ? |
| **Libellés en français** | De quoi parle-t-on, sans code ni nom de colonne ? |
| **Champ** | De qui parle-t-on, et qui n'est pas compté ? |
| **Source** | D'où viennent les données, et qui a fait le calcul ? |
| **Note de lecture** | Comment lire un chiffre, si ce n'est pas évident ? |
| **Signature** | Qui publie, et où trouver la méthode ? |

---

## Bien citer sa source

Les données de l'INSEE sont réutilisables librement, à condition de citer la source et de ne pas en déformer le sens.

::: colonnes
**Un chiffre publié par l'INSEE**

« Source : Insee, état civil, *Insee Première* n° 2119, juillet 2026. »

|||
**Un chiffre que vous avez calculé**

« Source : Insee, état civil 2021. Calculs : *nom du collectif*. »
:::

La seconde formule dit que l'INSEE a produit les données, et que **vous** répondez du calcul.

# Tableau ou graphique ?
format: slide

## Ils ne servent pas à la même chose

| Un tableau, quand… | Un graphique, quand… |
|---|---|
| on cherche **une valeur précise** | on veut montrer **une forme**, un écart, une évolution |
| il y a plusieurs indicateurs, dans des unités différentes | il y a un seul indicateur, et beaucoup de valeurs |
| le public va s'en servir pour argumenter | le public va le voir passer |

::: centre
Et pour un seul chiffre ? **Une phrase**, écrite en grand.
:::

---

## Un visuel, un message

Notre analyse a produit une dizaine de résultats. Un graphique qui les montre tous n'en montre aucun.

::: etape
Avant d'ouvrir R, terminez cette phrase : **« Je veux que l'on retienne que… »**
:::

---

## Pour qui, sur quel support ?

| Support | Ce qui marche | À prévoir |
|---|---|---|
| **Réseaux sociaux** | un graphique, un message, de gros caractères | un format vertical, un texte alternatif |
| **Tract, affiche** | un chiffre, ou un graphique très simple | une lecture possible en noir et blanc |
| **Réunion publique** | un graphique dévoilé puis commenté | une lecture depuis le fond de la salle |
| **Rendez-vous avec un·e élu·e** | un tableau court, avec le chiffre du territoire | un rapport papier, à laisser sur place |
| **Rapport, dossier de presse** | des tableaux complets | les données en pièce jointe |

# S'engager sans manipuler
format: slide

## Choisir n'est pas manipuler

::: colonnes
**Soyez libre de**

- choisir le résultat que vous montrez
- mettre une barre en couleur et les autres en gris
- écrire votre message dans le titre
- prendre position

|||
**Évitez de**

- couper un axe pour grossir un écart
- choisir l'année de départ qui vous arrange
- taire une limite que vous connaissez
- écrire plus que ce que dit le chiffre
:::

---

## Un test simple

::: centre
Seriez-vous à l'aise si une personne qui défend le contraire refaisait votre graphique **avec les mêmes données** ?
:::

Un visuel engagé et juste est difficile à attaquer. Un visuel truqué, une fois démonté, décrédibilise tout le reste de votre travail.

---

## Le plan de cette partie

| Leçon | Ce que l'on produit |
|---|---|
| **Un tableau à diffuser** | le tableau de synthèse de notre analyse |
| **Un premier graphique** | un diagramme en barres, couche par couche |
| **Un graphique qui dit quelque chose** | le même, prêt à publier |
| **Choisir la bonne forme** | une évolution, une courbe par âge, une répartition |
| **Ne pas tromper** | les pièges, chez les autres et chez soi |
| **Faire une carte** | le double nom par département |
| **Publier** | l'image finale et tout ce qui l'accompagne |

---

## Notre matière première

Nous mettons en forme l'analyse de la partie précédente. Trois messages :

::: incremental
1. Quand les parents ont le choix, **86 %** des enfants portent le seul nom du père.
2. Ce qui progresse, c'est le **double nom** : de 10 % à 15 % des naissances entre 2014 et 2025.
3. Porter le **seul nom de sa mère** est rarement le résultat d'un choix.
:::

---

## À vous !

Reprenez la conclusion de votre propre analyse et écrivez :

::: etape
1. **un** message, en une phrase ;
2. le **public** visé et le **support** ;
3. la **forme** : une phrase, un tableau ou un graphique.
:::
