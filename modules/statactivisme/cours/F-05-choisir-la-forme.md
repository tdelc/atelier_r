---
titre: Choisir la bonne forme
resume: Une courbe pour une évolution, des barres à 100 % pour une répartition, des petits graphiques pour comparer des groupes.
partie: Mettre en forme une statistique
---

# La forme dépend du message

| Je veux montrer… | Forme | Fonction |
|---|---|---|
| un **écart** entre des groupes | des barres | `geom_col()` |
| une **évolution** dans le temps | une courbe | `geom_line()` |
| une **répartition** (les parts d'un tout) | des barres à 100 % | `geom_col()` avec `fill = ` |
| le **lien** entre deux variables numériques | un nuage de points | `geom_point()` |
| une **distribution** | un histogramme | `geom_histogram()` |
| une différence **entre territoires** | une carte, ou des barres | `geom_polygon()` |

Il en existe beaucoup d'autres, à découvrir avec leur code sur [r-graph-gallery.com](https://r-graph-gallery.com/). Dans le doute, prenez la forme la plus simple : tout le monde sait lire des barres et une courbe.

Pour toute la leçon, on reprend le `STYLE` de la leçon précédente.

```r
STYLE <- theme_minimal(base_size = 13) +
  theme(plot.title            = element_text(face = "bold"),
        plot.title.position   = "plot",
        plot.caption          = element_text(hjust = 0, colour = "grey40"),
        plot.caption.position = "plot",
        panel.grid.minor      = element_blank(),
        legend.position       = "none")
```

# Une évolution : la courbe

Notre deuxième message : **c'est le double nom qui progresse**. Dans la partie précédente, nous avions recopié quatre années publiées par l'INSEE. Pour une courbe, prenons toute la série.

```r
NOM_ANNEES <- tibble(
  ANNEE     = 2014:2025,
  PERE      = c(83.0, 82.9, 82.6, 82.4, 82.0, 81.4, 81.0, 80.6, 79.4, 78.8, 78.5, 77.9),
  MERE      = c( 6.5,  6.3,  6.3,  6.2,  6.2,  6.6,  6.9,  6.3,  6.6,  6.8,  6.7,  6.8),
  PERE_MERE = c( 8.0,  8.3,  8.5,  8.7,  9.0,  9.2,  9.3, 10.1, 10.6, 10.9, 11.2, 11.4),
  MERE_PERE = c( 2.2,  2.3,  2.4,  2.5,  2.5,  2.6,  2.6,  2.8,  3.0,  3.3,  3.4,  3.7)
) |>
  mutate(DOUBLE = PERE_MERE + MERE_PERE)

NOM_ANNEES |> select(ANNEE, PERE, DOUBLE, MERE)
```

# pivot_longer() : l'inverse de pivot_wider()

Ce tableau est facile à lire, mais ggplot2 a besoin d'une ligne par point : une colonne pour l'année, une pour la valeur, une pour savoir de quelle courbe il s'agit. Il faut donc repasser en format **long**.

```r
COURBES <- NOM_ANNEES |>
  select(ANNEE, DOUBLE, MERE) |>
  pivot_longer(cols = c(DOUBLE, MERE), names_to = "NOM", values_to = "PCT")

COURBES
```

::: usage
**`pivot_longer()`** fait passer des colonnes en lignes :

- `cols` : les colonnes à empiler ;
- `names_to` : la colonne qui reçoit leur nom ;
- `values_to` : la colonne qui reçoit leurs valeurs.

**À retenir :** format large pour un **tableau**, format long pour un **graphique**.
:::

# Tracer les deux courbes

```r
ggplot(COURBES, aes(x = ANNEE, y = PCT, colour = NOM)) +
  geom_line(linewidth = 1.2) +
  STYLE
```

Pour une ligne ou un point, la couleur s'appelle `colour`. Pour l'intérieur d'une barre, c'est `fill`.

Il manque l'essentiel : on ne sait pas quelle courbe est laquelle, et l'axe ne commence pas à zéro.

# Écrire au bout des courbes

Une légende oblige à faire des allers-retours. On écrit plutôt le nom de chaque courbe au bout, à côté du dernier point.

```r
FIN <- COURBES |>
  filter(ANNEE == 2025) |>
  mutate(LIBELLE = c("Les deux noms\n15,1 %", "Seul nom\nde la mère\n6,8 %"))

ggplot(COURBES, aes(x = ANNEE, y = PCT, colour = NOM)) +
  geom_line(linewidth = 1.2) +
  geom_point(data = FIN, size = 3) +
  geom_text(data = FIN, aes(label = LIBELLE), hjust = 0, nudge_x = 0.3, lineheight = 0.9) +
  scale_colour_manual(values = c("DOUBLE" = "#6a3d9a", "MERE" = "grey50")) +
  scale_x_continuous(breaks = c(2014, 2017, 2021, 2025), limits = c(2014, 2028.5)) +
  scale_y_continuous(limits = c(0, 20)) +
  labs(title    = "Le double nom progresse, le seul nom de la mère stagne",
       subtitle = "Part des enfants nés en France, selon le nom porté (en %)",
       caption  = "Lecture : en 2025, 15,1 % des nouveau-nés portent les noms de leurs deux parents,\ncontre 10,2 % en 2014.\nSource : Insee, état civil, Insee Première n° 2119, juillet 2026.",
       x = NULL, y = NULL) +
  STYLE
```

::: usage
- **`data = FIN`** : une couche peut avoir ses propres données. Ici, on n'écrit que sur la dernière année.
- **`hjust = 0`** aligne le texte à gauche, et `nudge_x` le décale un peu du point.
- **`limits`** laisse de la place à droite pour le texte, et fait partir l'axe vertical de zéro.
- **`breaks`** choisit les années affichées.
:::

::: note
La courbe du seul nom du père n'est pas là : à 80 %, elle écraserait les deux autres. C'est un choix. Il faut l'assumer, et ne pas laisser croire que le double nom est devenu la norme. On peut ajouter au sous-titre : « le seul nom du père reste majoritaire, à 78 % ».
:::

# Une courbe par âge

Une courbe convient aussi quand l'axe horizontal est une variable numérique ordonnée. Revoici le U de la partie précédente, avec un repère horizontal.

```r
PAR_AGE <- db_orignom |>
  group_by(AGEMERE) |>
  summarise(PCT = 100 * mean(NOM_MERE_SEUL))

ggplot(PAR_AGE, aes(x = AGEMERE, y = PCT)) +
  geom_hline(yintercept = 6.3, linetype = "dashed", colour = "grey50") +
  geom_line(linewidth = 1.2, colour = "#6a3d9a") +
  annotate("text", x = 33, y = 9, label = "Moyenne : 6,3 %", colour = "grey40") +
  scale_y_continuous(limits = c(0, 45)) +
  labs(title    = "Le seul nom de la mère, surtout chez les très jeunes mères",
       subtitle = "Part des enfants nés en 2021 qui portent le seul nom de leur mère (en %)",
       caption  = "17 = 17 ans ou moins ; 46 = 46 ans ou plus. Cet écart passe surtout par la filiation avec le père.\nSource : Insee, état civil 2021. Calculs : nom du collectif.",
       x = "Âge de la mère", y = NULL) +
  STYLE
```

::: usage
- **`geom_hline()`** trace une ligne horizontale, `geom_vline()` une ligne verticale (une loi, une date, un seuil).
- **`annotate("text", x, y, label)`** écrit un texte à l'endroit de votre choix.
:::

::: piege
Publié sans explication, ce graphique devient « les jeunes mères rejettent les pères ». Nous savons que l'âge agit surtout à travers la filiation. Si cette phrase ne tient pas sur l'image, choisissez un autre graphique.
:::

# Une répartition : les barres à 100 %

Le tableau de la leçon « Un tableau à diffuser », en version graphique. Le calcul est celui des pourcentages **en ligne** : compter, grouper, diviser.

```r
REPARTITION <- db_orignom |>
  filter(NOM != "Autre") |>
  mutate(NOM_3 = case_when(
           NOM == "Père" ~ "Seul nom du père",
           NOM == "Mère" ~ "Seul nom de la mère",
           .default      = "Les deux noms"),
         NOM_3 = factor(NOM_3, levels = c("Seul nom de la mère", "Les deux noms",
                                          "Seul nom du père")),
         FILIATION = str_sub(FILIATION, 3)) |>
  count(FILIATION, NOM_3) |>
  group_by(FILIATION) |>
  mutate(PCT = 100 * n / sum(n)) |>
  ungroup()

ggplot(REPARTITION, aes(x = PCT, y = fct_rev(FILIATION), fill = NOM_3)) +
  geom_col(colour = "white") +
  geom_text(aes(label = if_else(PCT > 8, paste(round(PCT), "%"), "")),
            position = position_stack(vjust = 0.5)) +
  scale_fill_manual(values = c("Seul nom du père"    = "grey80",
                               "Les deux noms"       = "#a98bd0",
                               "Seul nom de la mère" = "#e08214")) +
  labs(title    = "Le seul nom de la mère se transmet surtout\nquand aucune reconnaissance du père n'est enregistrée",
       subtitle = "Nom des enfants nés en 2021, selon la situation des parents",
       caption  = "Source : Insee, état civil 2021. Calculs : nom du collectif.",
       x = NULL, y = NULL, fill = NULL) +
  guides(fill = guide_legend(reverse = TRUE)) +
  STYLE +
  theme(legend.position = "top",
        legend.location = "plot",
        panel.grid      = element_blank(),
        axis.text.x     = element_blank())
```

::: usage
- Avec `fill = NOM_3`, les barres d'une même ligne s'**empilent**. Comme les pourcentages sont calculés par ligne, chacune arrive à 100.
- **`position_stack(vjust = 0.5)`** place chaque étiquette au milieu de son morceau.
- **`fct_rev()`** inverse l'ordre : l'axe vertical se remplit de bas en haut.
- Le `if_else()` n'écrit que les valeurs au-dessus de 8 %, les autres ne tiendraient pas.
:::

# Et le camembert ?

Un camembert demande de comparer des angles, ce que nous faisons mal. Avec deux ou trois parts très différentes, il reste lisible. Au-delà, ou pour comparer plusieurs groupes, les barres sont plus sûres.

::: usage
Même prudence avec les effets 3D, les bulles et les pictogrammes de tailles différentes : ils attirent l'œil, et rendent les écarts impossibles à estimer.
:::

# Un petit graphique par groupe : facet_wrap()

Quand trois ou quatre courbes se croisent, on ne distingue plus rien. `facet_wrap()` répète le même graphique pour chaque groupe, avec les mêmes axes.

```r
AGE_NATIO <- db_orignom |>
  filter(!MARIAGE) |>
  mutate(NATIO_MERE = paste("Mère", str_to_lower(NATIO_MERE))) |>
  group_by(NATIO_MERE, AGEMERE_CAT) |>
  summarise(PCT = 100 * mean(NOM_MERE_TRANSMIS))

ggplot(AGE_NATIO, aes(x = PCT, y = fct_rev(AGEMERE_CAT))) +
  geom_col(fill = "#6a3d9a") +
  facet_wrap(~ NATIO_MERE) +
  labs(title    = "Hors mariage, la transmission du nom de la mère selon son âge",
       subtitle = "Enfants qui portent le nom de leur mère, seul ou accolé (en %)",
       caption  = "Champ : naissances de 2021, parents non mariés.\nSource : Insee, état civil 2021. Calculs : nom du collectif.",
       x = NULL, y = NULL) +
  STYLE
```

::: usage
**À vous !** Ce graphique a un titre descriptif : il ne dit pas ce qu'il faut retenir. Observez-le et proposez-en un meilleur.
:::

::: note cache Réponse
Par exemple : « Hors mariage, les mères les plus jeunes et les plus âgées transmettent le plus leur nom ». La forme en U existe dans les deux groupes. On voit aussi que l'écart entre Françaises et étrangères se concentre chez les plus jeunes (49 % contre 35 % à 19 ans ou moins), alors qu'il est faible entre 25 et 39 ans. C'est un autre message, donc un autre titre.
:::
