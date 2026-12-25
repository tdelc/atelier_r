---
titre: Où aller chercher l'information
resume: Qui produit les statistiques officielles, quels types de données existent, et où les trouver.
partie: Lire une statistique
---

# Introduction
format: slide

::: centre
Avant de créer votre propre enquête, demandez-vous **ce qui existe déjà**.
:::

Les instituts de statistique publique, les ONG et de nombreuses associations diffusent des indicateurs et des données que vous pouvez réutiliser.

---

## Réutiliser, c'est aussi dépendre

En utilisant les données ou les indicateurs d'un·e autre, vous êtes limité·e :

::: incremental
- à ce qu'il ou elle **veut bien vous transmettre** ;
- à ses **définitions** : qui est compté, et comment ;
- à la **qualité** et aux **limites** de sa collecte.
:::

Nous allons surtout voir ici des sources fiables : des instituts qui n'ont pas d'intérêt direct à vous tromper dans leur diffusion de chiffres.

---

## Le plan de cette leçon

1. **Qui** produit les statistiques officielles ? Eurostat, l'INSEE, Statbel
2. **Quelles données** sont disponibles ? Micro-données, données agrégées, indicateurs
3. **Où** chercher, concrètement ?

# Qui produit les statistiques officielles ?
format: slide

## Le système statistique européen (SSE)

Un **réseau**, et non une administration unique. Il réunit :

::: incremental
- **Eurostat**, l'office statistique de l'Union européenne, qui est un service de la Commission européenne ;
- les **instituts nationaux de statistique** : l'INSEE en France, Statbel en Belgique… ;
- d'**autres autorités nationales** : par exemple des services statistiques de ministères ;
- les pays de l'**AELE** (Islande, Norvège, Suisse, Liechtenstein) y sont associés.
:::

---

## Qui fait quoi ?

![Circuit d'une statistique européenne](images/sse.svg){width=88%}

---

## Un exemple : le taux de pauvreté

::: incremental
1. Un cadre **européen** commun fixe les variables et les définitions : c'est l'enquête **EU-SILC**.
2. Chaque pays réalise **sa propre enquête** : SILC pour Statbel, SRCV pour l'INSEE.
3. **Eurostat** rassemble et publie les résultats, comparables d'un pays à l'autre.
:::

| Risque de pauvreté ou d'exclusion sociale, 2025 | |
|---|---|
| Belgique | 16,5 % |
| France | 20,8 % |
| Union européenne (27 pays) | 20,9 % |

Source : Eurostat, `ilc_peps01n`, mise à jour du 8 décembre 2026.

---

## En France : l'INSEE et les ministères

L'**INSEE** coordonne le **service statistique public**, qui comprend aussi **16 services statistiques ministériels**, dont :

| Service | Domaine |
|---|---|
| **Drees** | santé et solidarités |
| **Dares** | travail |
| **Depp** | éducation |
| **SSMSI** | sécurité intérieure |
| **Sdes** | logement, énergie, transport, environnement |

Une **Autorité de la statistique publique**, créée en 2008, veille à leur indépendance professionnelle.

---

## En Belgique : Statbel et les régions

**Statbel** est la direction générale Statistique du SPF Économie : l'office **fédéral**. Il produit une centaine de statistiques, qui répondent principalement à des obligations européennes ou liées aux comptes nationaux.

::: colonnes
**Au niveau fédéral**

- Statbel
- la Banque nationale de Belgique
- le Bureau fédéral du Plan

|||
**Dans les régions**

- l'**IWEPS** en Wallonie
- l'**IBSA** à Bruxelles
- **Statistiek Vlaanderen** en Flandre
:::

L'**Institut interfédéral de statistique** (IIS) organise leur collaboration.

---

## Et ailleurs ?

::: incremental
- **Au niveau international** : l'OCDE, l'ONU et ses agences (OIT, OMS…), la Banque mondiale
- **Des organismes publics spécialisés** : en Belgique, l'Institut pour l'égalité des femmes et des hommes
- **Des associations, des ONG, des syndicats, des centres de recherche** : souvent les seuls à compter ce que l'État ne compte pas
:::

---

## Indépendants, mais pas hors du monde

::: colonnes
**Ce qui est protégé**

- le choix des méthodes
- la date et le contenu des publications
- le secret statistique

|||
**Ce qui reste un choix politique**

- les sujets mesurés, ou non
- les définitions et les catégories
- le budget
:::

::: centre
Un chiffre officiel peut être **juste** et laisser votre sujet **dans l'ombre**.
:::

# Quelles données sont disponibles ?
format: slide

## La question à toujours se poser

::: centre
**Que représente une ligne de mon tableau ?**
:::

Une personne ? Une commune ? Un pays pour une année ? La réponse vous dit à quel type de données vous avez affaire, et donc **ce que vous pouvez en faire**.

---

## 1. La base de micro-données

Une ligne = **une unité observée** : une personne, un ménage, une entreprise, une naissance.

```r
db_nais |>
  select(DEPNAIS, MNAIS, SEXE, AGEMERE, NBENF) |>
  head(4)
```

C'est la base de la partie 1 : 742 052 lignes, une par naissance. **C'est à vous de calculer** les statistiques, avec les croisements que vous voulez.

---

## 2. Les données agrégées

Une ligne = **un groupe**, avec un effectif : les individus ont disparu.

```r
nais_dep <- db_nais |>
  group_by(DEPNAIS) |>
  summarise(NAISSANCES = n(),
            HORS_MARIAGE = sum(AMAR == "0000"))
head(nais_dep, 4)
```

On peut encore **additionner** des départements, mais plus croiser avec l'âge de la mère.

---

## 3. La base d'indicateurs

Une ligne = **un résultat déjà calculé**, pour un lieu, une date, une population et une unité.

```r
indicateurs <- nais_dep |>
  mutate(INDICATEUR = "Part hors mariage", UNITE = "%", ANNEE = 2021,
         VALEUR = round(100 * HORS_MARIAGE / NAISSANCES, 1)) |>
  select(INDICATEUR, DEPNAIS, ANNEE, UNITE, VALEUR)
head(indicateurs, 4)
```

C'est la forme des tableaux d'**Eurostat** : on ne calcule plus, on **choisit** la bonne ligne.

---

## Le piège : la moyenne des indicateurs

Quelle est la part des naissances hors mariage en France ?

```r
tibble(
  CORRECT = 100 * mean(db_nais$AMAR == "0000"),  # micro-données
  FAUX    = mean(indicateurs$VALEUR)             # moyenne des départements
)
```

::: piege cache Pourquoi cet écart ?
La moyenne des indicateurs donne le même poids à la Lozère et à Paris. Une moyenne de pourcentages n'est pas le pourcentage de l'ensemble : cherchez plutôt la ligne « Total » dans la base d'indicateurs.
:::

---

## On ne revient jamais en arrière

::: centre
Micro-données → données agrégées → indicateurs
:::

| | Micro-données | Données agrégées | Indicateurs |
|---|---|---|---|
| **Une ligne** | une unité | un groupe | un résultat |
| **Votre travail** | tout calculer | additionner, calculer des parts | filtrer, mettre en forme |
| **Votre liberté** | grande | moyenne | faible |
| **Risque d'erreur** | élevé | moyen | mal lire la définition |

---

## Et aussi…

- **Le tableau mis en forme** (Excel, PDF) : fait pour être lu, pas pour être traité. Titres fusionnés, notes et totaux compliquent l'import.
- **La publication** : une analyse rédigée, avec des chiffres choisis et commentés.
- **Les métadonnées** : le mode d'emploi. Définitions, champ, source, dictionnaire des variables.

::: piege
Des données sans métadonnées ne sont pas utilisables : vous ne savez pas ce que vous lisez.
:::

---

## D'où viennent les données ?

| Origine | Principe | Exemple |
|---|---|---|
| **Enquête par sondage** | on interroge un échantillon, puis on extrapole | la pauvreté (EU-SILC) |
| **Recensement** | on vise toute la population | le recensement de la population |
| **Registre, fichier administratif** | on réutilise des données collectées pour gérer autre chose | les naissances (état civil) |

---

## Ce que chaque origine laisse de côté

::: incremental
- **Sondage** : marge d'erreur, petits groupes mal mesurés, personnes jamais interrogées. EU-SILC ne couvre que les ménages privés : ni les prisons, ni les maisons de repos, ni la rue.
- **Recensement** : peu de questions, lourd et coûteux.
- **Registre** : ne voit que ce que l'administration enregistre. Un registre des plaintes compte des plaintes, pas des violences.
:::

---

## Qui a accès aux micro-données ?

| Accès | Pour qui ? | Exemples |
|---|---|---|
| **Libre** | tout le monde | les fichiers détail de l'INSEE |
| **Sur demande** | la recherche | Quetelet-Progedo en France, données pseudonymisées de Statbel, fichiers scientifiques d'Eurostat |
| **Sécurisé** | la recherche, sur projet et sous conditions strictes | le CASD en France, le « Safe Centre » d'Eurostat |

Plus les données sont détaillées, plus l'accès est restreint : il ne faut pas pouvoir **reconnaître une personne**.

# Où chercher ?
format: slide

## INSEE : insee.fr

::: colonnes
- Rubrique **Statistiques et études**
- Le filtre **Catégories > Données** écarte les publications
- La collection **Fichier détail** réunit des micro-données en accès libre
- Le **dictionnaire des variables** accompagne le fichier

|||
![Page de l'INSEE](images/insee_fichier_detail.png "Le fichier détail des naissances 2021, insee.fr")
:::

---

## Statbel : statbel.fgov.be

::: colonnes
- **Thèmes** : les chiffres commentés, avec les tableaux
- **Open data** : des fichiers à télécharger, souvent agrégés mais très détaillés
- **be.STAT** : pour composer soi-même son tableau

|||
![Page open data de Statbel](images/statbel_opendata.png "La page open data, statbel.fgov.be")
:::

---

## Eurostat : ec.europa.eu/eurostat

::: colonnes
- **Data Browser** : toute la base d'indicateurs
- Chaque tableau a un **code** (`ilc_peps01n`) : notez-le, il servira dans R
- Les **métadonnées** sont en haut de la page

|||
![Data Browser d'Eurostat](images/eurostat_databrowser.png "Le tableau ilc_peps01n dans le Data Browser")
:::

::: note
**Lire les signes :** `:` donnée non disponible, `(b)` rupture de série, `(e)` valeur estimée.
:::

---

## Les portails de données ouvertes

::: incremental
- En France : **data.gouv.fr**, la plateforme des données de l'État et des collectivités
- En Belgique : **data.gov.be**
- En Europe : **data.europa.eu**
:::

::: piege
Un portail **héberge**, il ne garantit pas : regardez toujours **qui** a produit le fichier, **quand**, et avec quelle documentation.
:::

---

## Récupérer une statistique

::: colonnes
### À la main

Télécharger un fichier (Excel, CSV…) depuis le site.

Suffisant pour un chiffre, une fois.

|||
### Avec R

Récupérer le tableau directement par son code.

Utile pour un **rapport régulier**, pour être sûr·e d'avoir la **dernière version** et pour garder une trace de la démarche.
:::

Les deux leçons suivantes montrent ces deux façons de faire : importer un fichier, puis passer par le package `eurostat`.

# Avant d'utiliser un chiffre

::: etape
1. **Qui** l'a produit, et avec quel intérêt ?
2. **Que représente une ligne** : une unité, un groupe, un indicateur ?
3. **D'où** viennent les données : sondage, recensement, registre ?
4. **Quelle définition** : que compte-t-on, sur quelle population ?
5. **Quand** : quelle année est mesurée, et quand le chiffre a-t-il été mis à jour ?
:::

Notez les réponses à côté de votre chiffre, avec le **lien** et le **code du tableau**. Vous pourrez ainsi citer votre source, et répondre si l'on conteste votre chiffre.

# À vous de jouer

De quel type de données s'agit-il ? Demandez-vous à chaque fois ce que représente une ligne.

1. Un fichier avec une ligne par commune belge, sexe et âge, et une colonne « population ».
2. Un fichier avec une ligne par accident de la route, avec la date et le lieu.
3. Un fichier avec une ligne par pays et par année, et une colonne « taux de chômage ».

::: note cache Voir les réponses
1. Des **données agrégées** : une ligne est un groupe, avec son effectif. On peut additionner les âges ou les communes.
2. Des **micro-données** : une ligne est un événement observé. On peut compter, croiser, regrouper librement.
3. Une **base d'indicateurs** : le taux est déjà calculé. On filtre, et on ne fait pas la moyenne des pays.
:::

Puis choisissez un sujet qui vous tient à cœur, et cherchez-le sur le site de l'INSEE, de Statbel ou d'Eurostat : qu'est-ce qui existe, sous quelle forme, et qu'est-ce qui **manque** ?
