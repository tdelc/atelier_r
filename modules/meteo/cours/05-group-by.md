---
titre: Calculer par groupe
resume: Découper la base par ville, par année, par mois avec group_by().
partie: Les bases
---

# Découper, calculer, rassembler
format: slide

## Une question « par groupe »

On veut la température moyenne, **pour chaque ville**.

::: incremental
- **Découper** la base en groupes : une sous-table par modalité de `name`
- **Calculer** dans chaque groupe : un `summarise()`
- **Rassembler** les résultats : **une ligne par groupe**
:::

---

## Avant, après

::: colonnes
### La base : une ligne par observation

| name | temp |
|---|---|
| Brest | 12 |
| Nice | 18 |
| Brest | 14 |
| Nice | 20 |

|||

### Le résultat : une ligne par groupe

| name | TEMP_MOY |
|---|---|
| Brest | 13 |
| Nice | 19 |
:::

::: note
Chiffres inventés, pour l'illustration : le vrai calcul est sur la diapositive suivante.
:::

---

## En R : group_by() puis summarise()

```r
BDD_METEO |>
  group_by(name) |>
  summarise(NB_JOURS = n(), TEMP_MOY = mean(temp, na.rm = TRUE))
```

---

## À retenir

::: centre
`group_by()` ne calcule rien : il **prépare** le découpage. C'est le verbe suivant qui calcule, dans chaque groupe.
:::

::: notes
Faire deviner le nombre de lignes du résultat avant d'exécuter : autant de lignes que de modalités de la variable de regroupement.
:::

# group_by() : calculer dans chaque groupe

::: usage
**À quoi ça sert ?** Préparer un découpage de la base selon les modalités d'une (ou plusieurs) variable(s), pour que le calcul suivant (`summarise` ou `count`) soit fait **dans chaque groupe**.

**Écriture :** `BDD |> group_by(VARIABLE) |> summarise(...)`
:::

```r
# Nombre de relevés par ville
BDD_METEO |>
  group_by(name) |>
  count()
```

# Plusieurs indicateurs par ville

```r
BDD_METEO |>
  group_by(name) |>
  summarise(TEMP_MOY   = mean(temp, na.rm = TRUE),
            NB_JOURS_35 = sum(tmax > 35, na.rm = TRUE),
            PART_PLUIE  = mean(prcp > 0, na.rm = TRUE))
```

::: note
**Lecture :** Nice, Bastia et Perpignan sont les villes les plus chaudes en moyenne… mais ce ne sont pas celles qui connaissent le plus de jours à plus de 35 °C : c'est Montélimar, dans la vallée du Rhône. Une moyenne et un indicateur d'extrême racontent deux histoires différentes.
:::

# Trier le résultat

```r
BDD_METEO |>
  group_by(name) |>
  summarise(TEMP_MOY = mean(temp, na.rm = TRUE)) |>
  arrange(desc(TEMP_MOY))
```

::: usage
`arrange(desc(COLONNE))` trie du plus grand au plus petit. Sans `desc()`, l'ordre est croissant.
:::

# Filtrer, puis regrouper, puis calculer

```r
# Dans les villes méditerranéennes, la pluie selon la ville
BDD_METEO |>
  filter(name %in% c("Nice", "Bastia", "Perpignan", "Marseille / Marignane", "Montpellier")) |>
  group_by(name) |>
  summarise(PLUIE_MOY = mean(prcp, na.rm = TRUE),
            PART_PLUIE = mean(prcp > 0, na.rm = TRUE))
```

::: usage
**L'ordre des verbes** suit presque toujours la même logique :

1. `filter()` — de qui parle-t-on ?
2. `group_by()` — comparé selon quoi ?
3. `summarise()` ou `count()` — quel calcul ?
:::

# Regrouper selon deux variables

Pour regrouper par année, il faut d'abord **extraire l'année** de la date, avec `year()` (voir la leçon « Créer des variables »).

```r
BDD_METEO |>
  filter(name %in% c("Lille", "Nice")) |>
  group_by(name, annee = year(date)) |>
  summarise(TEMP_MOY = mean(temp, na.rm = TRUE)) |>
  print(n = 40)
```

::: note
On obtient **une ligne par croisement** ville × année. `print(n = 40)` affiche plus que les 10 lignes par défaut. La leçon « Mettre en forme » montre comment rendre ce tableau plus lisible avec `pivot_wider()`.
:::
