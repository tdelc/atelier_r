---
base: meteo
---

# Explorer une variable au choix
groupe: Explorer et filtrer

Les trois commandes de base pour découvrir une variable : un aperçu, un résumé, une distribution. Le code ci-dessous regarde la température maximale.

```r
head(BDD_METEO$tmax)
summary(BDD_METEO$tmax)
hist(BDD_METEO$tmax)
```

## À essayer

- Remplacez `tmax` par `rhum` (humidité), `wspd` (vent), `pres` (pression).
- Pour `prcp`, comparez la moyenne et la médiane : pourquoi sont-elles si différentes ?
- Essayez `hist(BDD_METEO$tmin, breaks = 50, col = "lightblue")`.
- Pour une variable catégorielle comme `cldc`, utilisez `table(BDD_METEO$cldc, useNA = "ifany")`.

# Filtrer une population
groupe: Explorer et filtrer

Les jours de forte chaleur dans une ville.

```r
BDD_METEO |>
  filter(name == "Lyon / Bron" & tmax > 35) |>
  select(name, date, tmin, tmax)
```

## À essayer

- Changez la ville : `"Strasbourg"`, `"Nantes"`, `"Bastia"`… (le nom doit être écrit exactement comme dans la base).
- Cherchez les jours de gel (`tmin < 0`) à Nice.
- Ajoutez une condition sur la date : `date >= as.Date("2022-01-01")`.
- Ajoutez `|> count()` à la fin pour compter au lieu d'afficher.

# Comparer les villes
groupe: Comparer des groupes

Un indicateur par ville, du plus grand au plus petit.

```r
BDD_METEO |>
  group_by(name) |>
  summarise(TEMP_MOY = mean(temp, na.rm = TRUE),
            NB_JOURS_GEL = sum(tmin < 0, na.rm = TRUE)) |>
  arrange(desc(TEMP_MOY))
```

## À essayer

- Retirez `na.rm = TRUE` : que se passe-t-il pour certaines villes ? Pourquoi celles-là ?
- Ajoutez un indicateur de vent : `VENT_MOY = mean(wspd, na.rm = TRUE)`.
- Classez les villes selon la part des jours de pluie : `mean(prcp > 0, na.rm = TRUE)`.
- Ajoutez un `filter(year(date) == 2025)` au début.

# L'évolution année par année
groupe: Comparer des groupes

Extraire l'année de la date, puis calculer un indicateur par année.

```r
BDD_METEO |>
  filter(name == "Paris-Orly") |>
  group_by(annee = year(date)) |>
  summarise(TEMP_MOY = mean(temp, na.rm = TRUE),
            NB_JOURS_30 = sum(tmax > 30, na.rm = TRUE)) |>
  print(n = 20)
```

## À essayer

- Changez de ville, ou de seuil (`tmax > 25`, `tmax > 35`).
- Remplacez `year(date)` par `month(date)` : vous obtenez le climat moyen par mois.
- Pourquoi la dernière année (2026) est-elle si chaude ? Indice : regardez `max(BDD_METEO$date)`.

# Des classes de température
groupe: Catégories et tableaux croisés

Découper la température maximale en classes, puis compter. Les bornes sont un **choix** : modifiez-les.

```r
BDD_METEO |>
  filter(name == "Montpellier") |>
  mutate(classe = cut(tmax,
                      breaks = c(-20, 10, 20, 30, 50),
                      labels = c("Froid", "Doux", "Chaud", "Très chaud"))) |>
  count(classe)
```

## À essayer

- Ajoutez une classe « Canicule » au-delà de 35 °C (une borne **et** une étiquette).
- Comparez avec une ville du nord.
- Remplacez `count(classe)` par `group_by(classe) |> summarise(PLUIE = mean(prcp > 0, na.rm = TRUE))`.

# Construire un tableau croisé
groupe: Catégories et tableaux croisés

Un indicateur par ville et par saison, avec une colonne par saison.

```r
BDD_METEO |>
  mutate(saison = case_when(
    month(date) %in% c(12, 1, 2)  ~ "1_Hiver",
    month(date) %in% c(3, 4, 5)   ~ "2_Printemps",
    month(date) %in% c(6, 7, 8)   ~ "3_Eté",
    month(date) %in% c(9, 10, 11) ~ "4_Automne"
  )) |>
  group_by(name, saison) |>
  summarise(TEMP_MOY = mean(temp, na.rm = TRUE)) |>
  pivot_wider(names_from = saison, values_from = TEMP_MOY)
```

## À essayer

- Remplacez la température par la part des jours de pluie.
- Faites l'inverse : une colonne par ville (`names_from = name`) — est-ce plus lisible ?
- Ajoutez `|> arrange(desc(`3_Eté`))` (avec les accents graves) pour classer les villes selon l'été.

# Un premier graphique
groupe: Graphiques et cartes

Un graphique ggplot2 : on calcule d'abord un tableau, puis on le dessine.

```r
TEMP_ANNEE <- BDD_METEO |>
  filter(name %in% c("Lille", "Nice"), year(date) < 2026) |>
  group_by(name, annee = year(date)) |>
  summarise(TEMP_MOY = mean(temp, na.rm = TRUE))

ggplot(TEMP_ANNEE, aes(x = annee, y = TEMP_MOY, colour = name)) +
  geom_line(linewidth = 1) +
  labs(title = "Température moyenne annuelle", x = NULL, y = "°C", colour = NULL) +
  theme_minimal()
```

## À essayer

- Ajoutez d'autres villes dans le `filter()`.
- Ajoutez `geom_point()` ou `geom_smooth(method = "lm", se = FALSE)`.
- Remplacez la température par le nombre de jours à plus de 30 °C.
- Changez le thème : `theme_classic()`, `theme_bw()`.

# Votre propre question
groupe: À vous de jouer

Un squelette à compléter. Choisissez une population (`filter`), des groupes (`group_by`) et un indicateur (`summarise`).

```r
BDD_METEO |>
  filter(name %in% c("Rennes", "Strasbourg")) |>
  group_by(name, mois = month(date)) |>
  summarise(TMAX_MOY = mean(tmax, na.rm = TRUE),
            PART_PLUIE = mean(prcp > 0, na.rm = TRUE)) |>
  print(n = 30)
```

## À essayer

- Écrivez d'abord votre question **en français**, puis traduisez-la avec le dictionnaire de la leçon « Traduire une phrase en R ».
- Ouvrez le **Dictionnaire** (en haut de l'écran) pour trouver d'autres variables.
- Pensez à `na.rm = TRUE` et à vérifier chaque variable créée.

# Pourcentages : en ligne ou en colonne ?
groupe: Catégories et tableaux croisés

Le même tableau croisé, en pourcentage **en ligne** : pour chaque ville, la répartition de ses jours de gel selon le mois. Changez la variable du `group_by()` et observez comment la lecture change.

```r
BDD_METEO |>
  filter(tmin < 0) |>
  mutate(mois = month(date)) |>
  count(name, mois) |>
  group_by(name) |>
  mutate(PCT = round(100 * n / sum(n), 1)) |>
  ungroup() |>
  select(-n) |>
  pivot_wider(names_from = mois, values_from = PCT, values_fill = 0, names_prefix = "M")
```

## À essayer

- Lisez une ligne : « parmi les jours de gel de Lille, quelle part en janvier ? ».
- Remplacez `group_by(name)` par `group_by(mois)` : « parmi les jours de gel de janvier, quelle part à Lille ? ».
- Supprimez le `group_by()` : le pourcentage du total.
- Remplacez `tmin < 0` par `tmax > 30` pour étudier les jours chauds.

# Une carte des stations
groupe: Graphiques et cartes

Un indicateur par station, placé sur le fond de carte `CARTE_DEP`. Changez l'indicateur !

```r
STATIONS <- BDD_METEO |>
  filter(year(date) < 2026) |>
  group_by(name, latitude, longitude) |>
  summarise(INDICATEUR = mean(prcp > 0, na.rm = TRUE)) |>
  ungroup()

ggplot() +
  geom_polygon(data = CARTE_DEP, aes(x = long, y = lat, group = groupe),
               fill = "grey95", colour = "grey70", linewidth = 0.2) +
  geom_point(data = STATIONS, aes(x = longitude, y = latitude, colour = INDICATEUR), size = 6) +
  geom_text(data = STATIONS, aes(x = longitude, y = latitude, label = name), size = 3, vjust = -1.4) +
  scale_colour_distiller(palette = "Blues", direction = 1, labels = percent) +
  coord_quickmap() +
  labs(title = "Part des jours de pluie", colour = NULL) +
  theme_void()
```

## À essayer

- Remplacez l'indicateur par `mean(temp, na.rm = TRUE)` ou `mean(wspd, na.rm = TRUE)` (vent), et adaptez la palette et `labels`.
- Changez la taille des points (`size`) selon une autre variable : `aes(size = ...)`.
- Restreignez à l'été avec `filter(month(date) %in% 6:8)`.
