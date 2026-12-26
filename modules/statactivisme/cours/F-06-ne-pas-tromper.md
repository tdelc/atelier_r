---
titre: Ne pas manipuler
resume: Les façons les plus courantes de faire mentir un graphique, pour les repérer chez les autres et les éviter chez soi.
partie: Mettre en forme une statistique
---

# Un chiffre juste, un graphique faux

Un graphique peut tromper sans contenir un seul chiffre faux. Nous allons en fabriquer quelques-uns, exprès, pour apprendre à les reconnaître.

On reprend le `STYLE` et la série de l'INSEE.

```r
STYLE <- theme_minimal(base_size = 13) +
  theme(plot.title            = element_text(face = "bold"),
        plot.title.position   = "plot",
        plot.caption          = element_text(hjust = 0, colour = "grey40"),
        plot.caption.position = "plot",
        panel.grid.minor      = element_blank(),
        legend.position       = "none")

NOM_ANNEES <- tibble(
  ANNEE  = 2014:2025,
  PERE   = c(83.0, 82.9, 82.6, 82.4, 82.0, 81.4, 81.0, 80.6, 79.4, 78.8, 78.5, 77.9),
  MERE   = c( 6.5,  6.3,  6.3,  6.2,  6.2,  6.6,  6.9,  6.3,  6.6,  6.8,  6.7,  6.8),
  DOUBLE = c(10.2, 10.6, 10.9, 11.2, 11.5, 11.8, 11.9, 12.9, 13.6, 14.2, 14.6, 15.1)
)
```

# L'axe coupé

Avant de lire la suite : que raconte ce graphique ?

```r
DEUX_ANNEES <- NOM_ANNEES |>
  filter(ANNEE %in% c(2014, 2025)) |>
  mutate(ANNEE = as.character(ANNEE))

ggplot(DEUX_ANNEES, aes(x = ANNEE, y = PERE)) +
  geom_col(fill = "#6a3d9a", width = 0.6) +
  coord_cartesian(ylim = c(77, 84)) +
  labs(title = "Le nom du père s'effondre",
       subtitle = "Enfants portant le seul nom de leur père (en %)", x = NULL, y = NULL) +
  STYLE
```

```r
ggplot(DEUX_ANNEES, aes(x = ANNEE, y = PERE)) +
  geom_col(fill = "#6a3d9a", width = 0.6) +
  labs(title = "Le nom du père recule un peu",
       subtitle = "Enfants portant le seul nom de leur père (en %)", x = NULL, y = NULL) +
  STYLE
```

::: piege
Les données sont les mêmes : 83,0 % puis 77,9 %. Dans le premier graphique, l'axe commence à 77, et la seconde barre paraît **six fois plus petite**. Une barre se lit par sa longueur : **son axe doit partir de zéro, toujours.**
:::

# Et pour une courbe ?

Une courbe se lit par sa **pente**. Un axe qui ne part pas de zéro est accepté, et parfois nécessaire : une température ou une espérance de vie n'ont aucune raison de commencer à zéro. Mais la pente dépend du cadre choisi.

```r
ggplot(NOM_ANNEES, aes(x = ANNEE, y = DOUBLE)) +
  geom_line(linewidth = 1.2, colour = "#6a3d9a") +
  scale_y_continuous(limits = c(10, 15.5)) +
  labs(title = "Le double nom explose", x = NULL, y = NULL) +
  STYLE

ggplot(NOM_ANNEES, aes(x = ANNEE, y = DOUBLE)) +
  geom_line(linewidth = 1.2, colour = "#6a3d9a") +
  scale_y_continuous(limits = c(0, 100)) +
  labs(title = "Le double nom reste marginal", x = NULL, y = NULL) +
  STYLE
```

::: note
Les deux sont trompeurs. Le premier transforme 5 points en envolée. Le second écrase une hausse de moitié en onze ans. Un axe de 0 à 20, comme dans la leçon précédente, laisse voir la hausse **et** son niveau.
:::

::: usage
**Pour tester votre cadre :** écrivez l'évolution en une phrase avec les deux chiffres (« de 10 % à 15 % en onze ans »), puis regardez le graphique. Donne-t-il la même impression ?
:::

# Le point de départ bien choisi

Le seul nom de la mère augmente-t-il ou diminue-t-il ? Avec la même série, on peut dire les deux.

```r
NOM_ANNEES |>
  filter(ANNEE %in% c(2017, 2020, 2025)) |>
  select(ANNEE, MERE)
```

« **En hausse** depuis 2017 » : de 6,2 % à 6,8 %. « **En baisse** depuis 2020 » : de 6,9 % à 6,8 %. Voici toute la série :

```r
ggplot(NOM_ANNEES, aes(x = ANNEE, y = MERE)) +
  geom_line(linewidth = 1.2, colour = "#6a3d9a") +
  scale_y_continuous(limits = c(0, 10)) +
  labs(title = "Le seul nom de la mère : stable depuis 2014",
       subtitle = "Part des nouveau-nés (en %)", x = NULL, y = NULL) +
  STYLE
```

::: piege
Méfiez-vous des graphiques qui commencent à une année bizarre : 2017 plutôt que 2015, mars plutôt que janvier. Demandez à voir les années d'avant. Et pour les vôtres, montrez toute la série disponible, ou expliquez pourquoi vous la coupez.
:::

# Le nombre à la place de la part

```r
db_orignom |>
  filter(NOM_MERE_SEUL) |>
  count(NATIO_MERE) |>
  ggplot(aes(x = NATIO_MERE, y = n)) +
  geom_col(fill = "#6a3d9a", width = 0.6) +
  labs(title = "Les mères françaises donnent bien plus souvent leur seul nom",
       subtitle = "Nombre d'enfants portant le seul nom de leur mère, 2021", x = NULL, y = NULL) +
  STYLE
```

::: usage
**À vous !** Le graphique est exact, le titre est faux. Pourquoi ? Refaites le graphique avec le bon calcul.
:::

::: note cache Réponse
Il compte des enfants, alors que « plus souvent » annonce une **part**. Quatre naissances sur cinq ont une mère française : elles sont forcément plus nombreuses.

```
db_orignom |>
  group_by(NATIO_MERE) |>
  summarise(PCT = 100 * mean(NOM_MERE_SEUL)) |>
  ggplot(aes(x = NATIO_MERE, y = PCT)) +
  geom_col(fill = "#6a3d9a", width = 0.6)
```

La conclusion s'inverse : 6,1 % chez les mères françaises, 7,5 % chez les mères étrangères.
:::

# Le titre qui en dit trop

Souvent, le graphique est correct et c'est le titre qui va un peu trop loin. Quelques titres pour nos données :

| Titre | Le problème |
|---|---|
| « Les femmes renoncent à transmettre leur nom » | une **intention**, que la base ne mesure pas |
| « La loi de 2002 a échoué » | une **cause** et un jugement, à défendre dans le texte |
| « 16 % des enfants n'ont pas de père » | une **mauvaise lecture** : la reconnaissance n'est pas enregistrée, le père peut être connu |
| « 86 % des enfants portent le nom de leur père » | il manque la **population** et le mot « seul » |

::: usage
Ce sont des choix à assumer. Personnellement, je vais avoir tendance à écrire cela dans le texte qui accompagne l'image. Le titre du graphique, lui, doit pouvoir être vérifié en regardant le graphique.
:::

# Les autres pièges à connaître

::: etape
- **Le double axe** : deux courbes, une échelle à gauche, une autre à droite. En réglant les échelles, on fait se croiser ce qu'on veut. Faites deux graphiques.
- **Le cumul** : une courbe de total cumulé monte toujours, même quand le phénomène ralentit.
- **Les surfaces** : un disque deux fois plus large paraît quatre fois plus gros.
- **Les catégories disparues** : le total ne fait pas 100 %, et rien ne le signale.
- **La définition cachée** : le graphique dit « chômage » ou « pauvreté », sans dire lequel.
:::

# Répondre à un graphique trompeur

Le graphique d'un adversaire circule, et vous voyez le problème. Dire « c'est faux » ne suffit pas, surtout si les chiffres sont exacts.

::: etape
1. **Retrouver la source** et vérifier les chiffres. S'ils sont justes, dites-le.
2. **Nommer le procédé** : « l'axe commence à 77 % », « le graphique démarre en 2017 ».
3. **Refaire le graphique** avec les mêmes données, correctement.
4. **Publier les deux côte à côte**, en barrant l'original d'une mention visible.
:::

::: piege
Si vous repartagez l'image trompeuse telle quelle, vous l'aidez à circuler. Barrez-la, ou commencez par montrer votre version.
:::

# Votre liste de contrôle

::: etape
Avant de publier, et pour chaque graphique que vous croisez :

1. L'axe des barres part-il de **zéro** ?
2. La période est-elle **complète** ?
3. Est-ce un **nombre** ou une **part** ? Qu'est-ce qui fait 100 % ?
4. L'indicateur et la **population** sont-ils nommés ?
5. Le **titre** se vérifie-t-il sur l'image ?
6. La **source** permet-elle de retrouver les données ?
:::

::: usage
**À vous !** Trouvez cette semaine un graphique dans la presse ou sur un réseau social, et passez-le au crible des six questions. Les vôtres aussi.
:::
