---
titre: Interpréter les résultats
resume: Avant de conclure, lire la définition : ce que mesure vraiment le taux de pauvreté, et ce qu'il ne voit pas.
partie: Lire une statistique
---

# Hommes et femmes : la même situation ?

Repartons du tableau de la leçon précédente, avec la pauvreté par sexe et par année en France.

```r
bdd_poverty <- get_eurostat("ilc_peps01n")

# Le taux de pauvreté en France depuis 2015
bdd_poverty |>
  filter(geo == "FR",
         age == "TOTAL",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  select(TIME_PERIOD,sex,values) |> 
  pivot_wider(names_from = sex, values_from = values) |> 
  select(TIME_PERIOD,F,M,T) |> 
  print(n = 15)
```

Les deux colonnes sont très proches, même s'il y a toujours entre 1 et 3 points de pourcentage de différence. La conclusion semble évidente : **en France, les femmes sont légèrement plus pauvres que les hommes sur les dix dernières années.**

En apparence, oui. Mais cette phrase est fausse, ou plutôt tout cela est plus compliqué et il s'agit d'une forte simplification. Pour le comprendre, il faut revenir à ce que nous aurions dû faire en étape 1 : comprendre comment le chiffre est construit.

# Avant d'interpréter : la définition

Un chiffre n'est jamais "brut". Derrière chaque indicateur, il y a une série de choix : qui compte-t-on, à partir de quelles ressources, par rapport à quel seuil, à partir de quelle source. Ces choix sont souvent raisonnables, parfois discutables. Dans tous les cas, il est essentiel de les connaître pour l'interprétation.

Avant de commenter un résultat, posez-vous quatre questions :

::: etape
1. **Que mesure exactement l'indicateur ?** Son nom complet, pas son surnom médiatique.
2. **Qui est observé ?** Des personnes, des ménages, des entreprises ? Quelle population est couverte, laquelle est exclue ?
3. **D'où viennent les données ?** Une enquête, un registre administratif ? Quelle année de référence ?
4. **Que dit la définition de ce qui m'intéresse ?** Ici : peut-elle montrer une différence entre femmes et hommes ?
:::

Les réponses se trouvent dans les **métadonnées** : chaque tableau d'Eurostat a une page qui décrit sa méthodologie (sur le site d'Eurostat, le lien *Métadonnées*, en haut de la page du tableau).

# Quel indicateur regardons-nous ?

Premier constat : le tableau `ilc_peps01n` n'est **pas** le taux de pauvreté monétaire. C'est le taux de **risque de pauvreté ou d'exclusion sociale** (AROPE, en anglais *at risk of poverty or social exclusion*), l'indicateur de référence de l'Union européenne. Une personne est comptée si elle est dans au moins une de ces trois situations :

| Composante | En bref |
|---|---|
| **Risque de pauvreté monétaire** | le revenu de son ménage est sous le seuil de pauvreté |
| **Privation matérielle et sociale sévère** | elle ne peut pas s'offrir plusieurs éléments jugés nécessaires (chauffer son logement, faire face à une dépense imprévue…) |
| **Très faible intensité de travail** | les adultes de son ménage ont très peu travaillé dans l'année |

::: piege
Dans la leçon précédente, on parlait de « taux de pauvreté » sans préciser s'il s'agissait de pauvreté monétaire ou de pauvreté ou d'exclusion sociale. C'est l'erreur la plus courante, y compris dans la presse : un titre qui ne correspond pas exactement à l'indicateur.
:::

Le taux de pauvreté **monétaire** seul est dans un autre tableau, `ilc_li02`, avec un peu plus d'options à filtrer. On y choisit la méthode de calcul du seuil de pauvreté (`statinfo == "MED_EI"` pour le revenu équivalent médian) et le seuil de risque de pauvreté (`rskpovth == "B_60"` pour un seuil à 60 % de la médiane).

```r
bdd_monetaire <- get_eurostat("ilc_li02")

bdd_monetaire |>
  filter(geo == "FR",
         sex %in% c("M", "F"),
         age == "TOTAL",
         unit == "PC",
         statinfo == "MED_EI",
         rskpovth == "B_60",
         TIME_PERIOD >= as.Date("2015-01-01")) |>
  select(TIME_PERIOD, sex, values) |>
  pivot_wider(names_from = sex, values_from = values)
```

Le constat est le même qu'avec AROPE : l'écart entre femmes et hommes est faible, plus faible même ici. Il n'y aurait donc pratiquement pas de différence de pauvreté monétaire entre hommes et femmes ?

# Le taux de risque de pauvreté monétaire

Pour comprendre si notre indicateur permet de comparer les femmes aux hommes concernant les situations de pauvreté, il faut revenir à la définition de l'indicateur de pauvreté monétaire.

- On part du **revenu disponible du ménage** : salaires, pensions, allocations, revenus du patrimoine, moins les impôts et cotisations.
- On le divise par le nombre d'**unités de consommation** du ménage : 1 pour le premier adulte, 0,5 par personne de 14 ans ou plus, 0,3 par enfant de moins de 14 ans. On obtient le **revenu équivalent**.
- Ce revenu équivalent est attribué à **chaque membre du ménage**.
- Une personne est « à risque de pauvreté » si ce revenu est sous **60 % du revenu équivalent médian** du pays.

# Un exemple : un couple sans enfant

::: colonnes
**Lui** gagne 2 800 € par mois.
|||
**Elle** gagne 600 € par mois.
:::

- Revenu du ménage : 3 400 €. Unités de consommation : 1 + 0,5 = 1,5.
- Revenu équivalent : 3 400 / 1,5 ≈ 2 267 €, **pour lui comme pour elle**.
- Tous deux sont au-dessus du seuil : **ni lui ni elle n'est pauvre**.

::: piege
Au sein d'un ménage, **tous les revenus sont mis en commun et partagés à parts égales.**
:::

Cette hypothèse rend la mesure possible avec les enquêtes disponibles. Mais elle a une conséquence directe : dans un couple hétérosexuel, la femme et l'homme ont **toujours** le même statut. Les écarts entre sexes ne peuvent venir que des personnes qui vivent seules ou sans conjoint : familles monoparentales, personnes âgées seules, etc.

::: note
L'hypothèse n'est pas absurde : beaucoup de couples partagent effectivement une partie de leurs ressources. Le problème est qu'elle est invérifiable dans les données, et qu'elle efface par construction toute inégalité entre conjoints.
:::

# Ce que la définition cache

Revenons à la conclusion de départ. Grâce à la définition, on peut maintenant écrire précisément ce que montre le tableau :

::: note
**Lecture correcte :** la part des femmes qui vivent dans un ménage à faibles revenus est proche de celle des hommes.
:::

Ce n'est pas la même phrase que « les femmes et les hommes connaissent la même situation ». La mesure par ménage rend **invisibles** :

- l'**inégalité de revenus au sein des couples** : dans l'exemple, elle gagne 600 €, et rien dans l'indicateur ne le montre ;
- la **dépendance économique** : elle n'a accès au niveau de vie du ménage que tant qu'elle y vit, et qu'il y a effectivement partage ;
- le **risque en cas de séparation** : le jour où le couple se sépare, elle bascule sous le seuil, alors que l'indicateur la comptait parmi les personnes non pauvres ;
- le **pouvoir de décision** : qui décide des dépenses, qui a accès au compte en banque.

Le chiffre n'est pas faux : il répond à une autre question que celle qu'on lui pose.

# Mesurer autrement : la dépendance financière

Que se passe-t-il si l'on mesure la pauvreté **à partir des revenus propres de chaque personne**, sans supposer de partage dans le ménage ?

C'est ce qu'a fait Statbel, l'office belge de statistique, à partir de l'enquête SILC : chaque adulte est comparé à un seuil fixé à 60 % du revenu individuel médian. L'écart entre femmes et hommes, presque nul avec la mesure par ménage, devient **considérable** : pour 2017, environ 28 % des femmes adultes sont en situation de dépendance financière, contre 13 % des hommes : elles sont hors de la pauvreté tant qu'elles sont en couple.

::: usage
**Statbel (2019)**, T. Delclite et L. Geenens, *Inégalités de revenus entre femmes et hommes et pauvreté individuelle*, Analyse n° 7, disponible sur le site de Statbel (statbel.fgov.be).
:::

La mesure individuelle a, elle aussi, ses limites : elle suppose qu'aucun revenu n'est partagé, ce qui est tout aussi irréaliste que le partage parfait. La « vraie » pauvreté des femmes se situe quelque part entre les deux, et dépend des **rapports de force dans le ménage**, que ni l'une ni l'autre mesure ne voit.

C'est le constat de l'économiste **Irène Berthonnet**, qui a fait le bilan des indicateurs de pauvreté monétaire utilisés dans les recherches féministes : la mesure par ménage donne une représentation faussée de la pauvreté des femmes (et des enfants), la mesure individuelle ne suffit pas non plus, et une juste quantification doit tenir compte de ce qui se passe au sein des ménages.

::: usage
**Irène Berthonnet (2022)**, « Les indicateurs de pauvreté monétaire dans les recherches féministes : bilan, état des lieux et perspectives », *Population*, vol. 77, n° 1, p. 53-84. En accès sur [Cairn](https://shs.cairn.info/revue-population-2022-1-page-53?lang=fr).

Pour une première approche, en audio : [Mesurer la pauvreté des femmes, avec Irène Berthonnet](https://smartlink.ausha.co/sciencespo-presage-genre-etc/mesurer-la-pauvrete-des-femmes) (podcast *Genre, etc.*, Sciences Po – PRESAGE).
:::

# À retenir

::: incremental
- Un indicateur répond à **une question précise**, fixée par sa définition. Avant de le commenter, lisez cette définition (les métadonnées).
- Écrivez la lecture **au plus près de la définition** : « la part des femmes vivant dans un ménage pauvre », pas « la pauvreté des femmes ».
- Vérifiez que le **titre** de vos tableaux et graphiques nomme exactement l'indicateur.
- Une définition est un **choix**, avec ses raisons et ses angles morts. Montrer ce qu'un indicateur officiel ne voit pas, et proposer une autre mesure, est une démarche statactiviste à part entière.
:::

::: note
**Pour aller plus loin :** dans la base `ilc_li02`, comparez le taux de pauvreté monétaire des femmes et des hommes **de 65 ans et plus** (`age == "Y_GE65"`). L'écart est-il le même qu'au total ? Avec la définition en tête, comment l'expliquez-vous ?
:::
