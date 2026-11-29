---
titre: Interpréter les résultats
resume: Avant de conclure, lire la définition : ce que mesure vraiment le taux de pauvreté, et ce qu'il ne voit pas.
partie: Lire une statistique
---

# Hommes et femmes : la même situation ?

Revenons au graphique de la leçon précédente, en ne gardant que le total, tous âges confondus. Une ligne pour les femmes, une ligne pour les hommes.

```r
bdd_poverty <- get_eurostat("ilc_peps01n")

bdd_poverty |>
  filter(geo == "FR",
         sex %in% c("M", "F"),
         age == "TOTAL",
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |>
  ggplot() +
  aes(x = TIME_PERIOD, y = values, col = sex) +
  geom_line(linewidth = 1) +
  scale_y_continuous(limits = c(0, 50)) +
  theme_minimal() +
  labs(x = "Année", y = "En %", col = "Sexe",
       title = "Risque de pauvreté ou d'exclusion sociale, selon le sexe",
       subtitle = "France, tous âges",
       caption = "Source : Eurostat (ilc_peps01n)")
```

Les deux courbes sont très proches. La conclusion semble évidente : **les femmes et les hommes connaissent à peu près la même situation face à la pauvreté.**

En apparence, oui. Mais cette phrase est fausse, ou plutôt : le graphique ne permet pas de l'écrire. Pour le comprendre, il faut savoir **comment le chiffre est construit**.

# Avant d'interpréter : la définition

Un chiffre n'est jamais « brut ». Derrière chaque indicateur, il y a une série de choix : qui compte-t-on, à partir de quelles ressources, par rapport à quel seuil, à partir de quelle source. Ces choix sont souvent raisonnables, parfois discutables, toujours **décisifs pour l'interprétation**.

Avant de commenter un résultat, posez-vous quatre questions :

::: etape
1. **Que mesure exactement l'indicateur ?** Son nom complet, pas son surnom médiatique.
2. **Qui est observé ?** Des personnes, des ménages, des entreprises ? Quelle population est couverte, laquelle est exclue ?
3. **D'où viennent les données ?** Une enquête, un registre administratif ? Quelle année de référence ?
4. **Que dit la définition de ce qui m'intéresse ?** Ici : peut-elle montrer une différence entre femmes et hommes ?
:::

Les réponses se trouvent dans les **métadonnées** : chaque tableau d'Eurostat a une page qui décrit sa méthodologie (sur le site d'Eurostat, l'icône « i » à côté du tableau, ou le lien *Metadata*).

::: note
C'est précisément là que le statactivisme commence : celui ou celle qui maîtrise la définition peut montrer ce qu'un chiffre cache, et éviter de se faire piéger par un chiffre bien choisi.
:::

# Quel indicateur regardons-nous ?

Premier constat : le tableau `ilc_peps01n` n'est **pas** le taux de pauvreté monétaire. C'est le taux de **risque de pauvreté ou d'exclusion sociale** (AROPE, en anglais *at risk of poverty or social exclusion*), l'indicateur de référence de l'Union européenne. Une personne est comptée si elle est dans au moins une de ces trois situations :

| Composante | En bref |
|---|---|
| **Risque de pauvreté monétaire** | le revenu de son ménage est sous le seuil de pauvreté |
| **Privation matérielle et sociale sévère** | elle ne peut pas s'offrir plusieurs éléments jugés nécessaires (chauffer son logement, faire face à une dépense imprévue…) |
| **Très faible intensité de travail** | les adultes de son ménage ont très peu travaillé dans l'année |

Le taux de pauvreté **monétaire** seul est dans un autre tableau, `ilc_li02`. On y choisit le seuil de pauvreté : le seuil officiel est fixé à 60 % du revenu médian (`LI_R_MD60`).

```r
bdd_monetaire <- get_eurostat("ilc_li02")

bdd_monetaire |>
  filter(geo == "FR",
         sex %in% c("M", "F"),
         age == "TOTAL",
         unit == "PC",
         indic_il == "LI_R_MD60",
         TIME_PERIOD >= as.Date("2015-01-01")) |>
  select(TIME_PERIOD, sex, values) |>
  pivot_wider(names_from = sex, values_from = values)
```

Même constat qu'avec AROPE : l'écart entre femmes et hommes est faible. Et pour cause : les trois composantes reposent sur la même idée.

::: piege
Dans la leçon précédente, le graphique s'intitulait « taux de pauvreté monétaire » alors qu'il représentait AROPE. C'est l'erreur la plus courante, y compris dans la presse : un titre qui ne correspond pas exactement à l'indicateur. Sur un réseau social, le titre est souvent tout ce qui reste.
:::

# Le taux de risque de pauvreté monétaire
format: slide

## Une définition en quatre temps

::: incremental
- On part du **revenu disponible du ménage** : salaires, pensions, allocations, revenus du patrimoine, moins les impôts et cotisations.
- On le divise par le nombre d'**unités de consommation** du ménage : 1 pour le premier adulte, 0,5 par personne de 14 ans ou plus, 0,3 par enfant de moins de 14 ans. On obtient le **revenu équivalent**.
- Ce revenu équivalent est attribué à **chaque membre du ménage**.
- Une personne est « à risque de pauvreté » si ce revenu est sous **60 % du revenu équivalent médian** du pays.
:::

---

## Un exemple : un couple sans enfant

::: colonnes
**Lui** gagne 2 800 € par mois.
|||
**Elle** gagne 600 € par mois.
:::

::: incremental
- Revenu du ménage : 3 400 €. Unités de consommation : 1 + 0,5 = 1,5.
- Revenu équivalent : 3 400 / 1,5 ≈ 2 267 €, **pour lui comme pour elle**.
- Tous deux sont au-dessus du seuil : **ni lui ni elle n'est pauvre**.
:::

---

## Ce que la définition suppose

::: centre
Au sein d'un ménage, **tous les revenus sont mis en commun et partagés à parts égales.**
:::

Cette hypothèse rend la mesure possible avec les enquêtes disponibles. Mais elle a une conséquence directe : dans un couple, la femme et l'homme ont **toujours** le même statut. Les écarts entre sexes ne peuvent venir que des personnes qui vivent seules ou sans conjoint : familles monoparentales, personnes âgées seules, etc.

::: notes
Insister sur le fait que l'hypothèse n'est pas absurde : beaucoup de couples partagent effectivement une partie de leurs ressources. Le problème est qu'elle est invérifiable dans les données, et qu'elle efface par construction toute inégalité entre conjoints.
:::

# Ce que la définition cache

Revenons à la conclusion de départ. Grâce à la définition, on peut maintenant écrire précisément ce que montre le graphique :

::: note
**Lecture correcte :** la part des femmes qui vivent dans un ménage à faibles revenus (ou en privation, ou à faible intensité de travail) est proche de celle des hommes.
:::

Ce n'est pas la même phrase que « les femmes et les hommes connaissent la même situation ». La mesure par ménage rend **invisibles** :

- l'**inégalité de revenus au sein des couples** : dans l'exemple, elle gagne 600 €, et rien dans l'indicateur ne le montre ;
- la **dépendance économique** : elle n'a accès au niveau de vie du ménage que tant qu'elle y vit, et qu'il y a effectivement partage ;
- le **risque en cas de séparation** : le jour où le couple se sépare, elle bascule sous le seuil, alors que l'indicateur la comptait parmi les personnes non pauvres ;
- le **pouvoir de décision** : qui décide des dépenses, qui a accès au compte en banque.

Le chiffre n'est pas faux : il répond à une autre question que celle qu'on lui pose. **Maîtriser la définition, c'est savoir à quelle question un chiffre répond.**

# Mesurer autrement : la pauvreté individuelle

Que se passe-t-il si l'on mesure la pauvreté **à partir des revenus propres de chaque personne**, sans supposer de partage dans le ménage ?

C'est ce qu'a fait Statbel, l'office belge de statistique, à partir de l'enquête SILC : chaque adulte est comparé à un seuil fixé à 60 % du revenu individuel médian. L'écart entre femmes et hommes, presque nul avec la mesure par ménage, devient **considérable** : pour 2017, environ 28 % des femmes adultes sont en situation de pauvreté individuelle, contre 13 % des hommes. Dans les couples, l'écart est encore plus marqué.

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
