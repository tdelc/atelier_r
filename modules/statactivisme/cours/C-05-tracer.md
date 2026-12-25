---
titre: Tracer des graphiques
resume: Introduire la notion des graphiques
partie: Lire une statistique
---

# Mettre en valeur les résultats

A partir d'un tableau de synthèse, il est très utile de produire des graphiques pour appuyer le propos. Plus encore que le tableau, le graphique permet d'insister sur un point précis de l'argumentaire avec le choix des couleurs, du titre, des annotations.

À l'heure des réseaux sociaux, un graphique doit être, le plus possible, compréhensible sans le texte dont il provient. Ainsi, il doit contenir la source, un titre explicite, une note de lecture le cas échéant pour garantir que l'interprétation ne sera pas faussée une fois partagé.

Cette leçon n'a pas pour objectif de vous présenter tous les types de graphiques possibles. Ce sera le sujet d'un cours à part entière. Ici, on va juste regarder nos données, et utiliser deux graphiques pour introduire le sujet et vous montrer les possibilités de R en matière de représentation graphique.

On repart de la base de données sur les indicateurs de pauvreté d'Eurostat.

```r
bdd_poverty <- get_eurostat("ilc_peps01n")
head(bdd_poverty)
```

# Tracer les évolutions

Nous avons la valeur d'un indicateur sur plusieurs années, avec le découpage en plusieurs sous groupe selon l'âge. Le plus simple ici est de tracer une série temporelle avec une ligne par sous groupe. On peut aussi diviser le graphique en deux, pour avoir les hommes d'un côté et les femmes de l'autre

```r
bdd_poverty |>
  filter(geo == "FR",
         sex %in% c("M", "F"),
         age %in% c("Y_LT16","Y16-24","Y25-49","Y50-64","Y_GE65","TOTAL"),
         unit == "PC",
         TIME_PERIOD >= as.Date("2015-01-01")) |> 
  ggplot() +
  aes(x = TIME_PERIOD, y = values, col = age) +
  geom_line(linewidth = 1) +
  scale_y_continuous(limits = c(0,50)) +
  theme_minimal() +
  facet_wrap(~ sex) +
  labs(x = "Année", y = "Taux de pauvreté",
       title = "Évolution du taux de pauvreté monétaire",
       subtitle = "Découpage par catégorie d'âge et sexe",
       caption = "Source : Eurostat")
```

::: note
Nous partons du tableau "long", c'est-à-dire avant le `pivot_wider()`. Les différentes couches du package ggplot2 s'ajoutent avec le symbole `+` et seront abordées lors de la leçon dédiée aux représentations graphiques.
:::

# Faire une carte

Eurostat fournit des résultats pour toute l'Union européenne. Il est donc possible de réaliser de belle carte avec des couleurs selon la valeur d'un indicateur. Ici, je reprends le code accompagnant [la présentation du package giscoR](https://cran.r-project.org/web/packages/giscoR/vignettes/giscoR.html) en l'adaptant juste à notre indicateur de pauvreté des femmes.

Ici, l'objectif est juste de vous montrer qu'avec "quelques" lignes de code, il est possible d'obtenir, et de personnaliser une carte pour vos rapports ou réseaux sociaux. Nous détaillerons ces notions plus tard.

```r
nuts0 <- gisco_get_nuts(
  year = "2021", epsg = "3035", resolution = "10",
  nuts_level = "0"
)
# Get country borders.
borders <- gisco_get_countries(epsg = "3035", year = "2020", resolution = "3")

eu_bord <- borders |>
  filter(CNTR_ID %in% nuts0$CNTR_CODE)

# Retrieve disposable income data from Eurostat.
pps <- bdd_poverty |>
  filter(sex %in% c("M", "F"),
         age == "TOTAL",
         unit == "PC",
         TIME_PERIOD  == as.Date("2025-01-01"))
  
nuts0_sf <- nuts0 |>
  left_join(pps, by = "geo", relationship = "one-to-many") |>
  filter(!is.na(values)) |>
  mutate(categ = cut(values, c(0, 5, 10, 15, 20, 30, 40, Inf),
                     labels = c("< 5", "5-10", "10-15", "15-20", "20-30", "30-40", "> 40")))

labs <- levels(nuts0_sf$categ)

# Create the plot.
ggplot(nuts0_sf) +
  # Add background geometry.
  geom_sf(data = borders, fill = "#e1e1e1", color = NA) +
  geom_sf(aes(fill = categ), color = "grey20", linewidth = .1) +
  geom_sf(data = eu_bord, fill = NA, color = "black", linewidth = .15) +
  # Center on Europe with EPSG 3035.
  coord_sf(xlim = c(2377294, 6500000), ylim = c(1413597, 5228510)) +
  # Configure legends and color.
  scale_fill_manual(
    values = hcl.colors(length(labs), "Geyser", rev = FALSE),
    # Label missing values.
    labels = function(x) {
      ifelse(is.na(x), "No data", x)
    },
    na.value = "#e1e1e1"
  ) +
  facet_wrap(~ sex) +
  guides(fill = guide_legend(nrow = 1)) +
  theme_void() +
  theme(
    text = element_text(colour = "grey0"),
    panel.background = element_rect(fill = "#97dbf2"),
    panel.border = element_rect(fill = NA, color = "grey10"),
    plot.title = element_text(hjust = 0.5, vjust = -1, size = 12),
    plot.subtitle = element_text(
      hjust = 0.5, vjust = -2, face = "bold",
      margin = margin(b = 10, t = 5), size = 12
    ),
    plot.caption = element_text(
      size = 8, hjust = 0, margin =
        margin(b = 4, t = 8)
    ),
    legend.text = element_text(size = 7),
    legend.title = element_text(size = 7),
    legend.position = "bottom",
    legend.direction = "horizontal",
    legend.text.position = "bottom",
    legend.title.position = "top",
    legend.key.height = rel(0.5),
    legend.key.width = unit(0.1, "npc")
  ) +
  # Add labels.
  labs(
    title = "Taux de pauvreté en Europe en 2025",
    subtitle = "Comparaison Hommes/Femmes",
    fill = "%",
    caption = paste0(
      "Source: Eurostat, ", gisco_attributions()
    )
  )
```



