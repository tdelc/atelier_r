---
titre: Un premier graphique
resume: Construire un diagramme en barres avec ggplot2, couche par couche.
partie: Mettre en forme une statistique
---

# plot() pour soi, ggplot() pour les autres

Dans la partie précédente, `plot()` et `hist()` donnaient en une ligne un graphique rapide, pour comprendre. Pour un graphique à diffuser, on utilise le paquet **ggplot2**, chargé avec le `tidyverse`. Il demande plus de lignes, mais tout est réglable.

Un graphique ggplot2 s'écrit par **couches**, reliées par des `+` :

::: etape
1. **Les données et les axes** : `ggplot(TABLEAU, aes(x = ..., y = ...))`
2. **La forme** : `geom_col()` pour des barres, `geom_line()` pour une courbe, `geom_point()` pour des points
3. **L'habillage** : `labs()` pour les textes, `theme_minimal()` pour le style
:::

# Calculer d'abord, dessiner ensuite

Comme pour un tableau, on commence par calculer. Voici les noms portés par les enfants dont la filiation est établie avec le père, par le mariage ou la reconnaissance : la population où le choix existe.

```r
NOMS <- db_orignom |>
  filter(FILIATION != "3_Sans reconnaissance enregistrée") |>
  count(NOM) |>
  mutate(PCT = 100 * n / sum(n))

NOMS
```

::: usage
**Vérifiez le tableau avant de dessiner.** Une erreur se voit dans cinq lignes de chiffres. Dans un graphique, elle passe pour un résultat.
:::

# Première couche : les données et les axes

```r
ggplot(NOMS, aes(x = PCT, y = NOM))
```

Un cadre vide, avec les bons axes : R sait **quoi** placer, mais pas encore **sous quelle forme**.

::: usage
**`aes()`** (pour *aesthetics*) fait le lien entre les colonnes du tableau et le graphique : quelle colonne sur l'axe horizontal, laquelle sur l'axe vertical, laquelle pour la couleur.
:::

# Deuxième couche : la forme

```r
ggplot(NOMS, aes(x = PCT, y = NOM)) +
  geom_col()
```

::: piege
Entre les couches, c'est un **`+`**, et pas `|>`. Le pipe enchaîne des **calculs**, le `+` assemble les **couches** d'un dessin. Le `+` se place en fin de ligne, jamais au début de la suivante.
:::

Les barres sont horizontales parce que `NOM` est sur l'axe vertical. C'est souvent le meilleur choix : les libellés se lisent sans pencher la tête, même s'ils sont longs.

# Troisième couche : l'habillage

```r
ggplot(NOMS, aes(x = PCT, y = NOM)) +
  geom_col(fill = "#6a3d9a") +
  labs(title = "Nom de famille des enfants nés en 2021",
       x = "Part des enfants (en %)",
       y = NULL) +
  theme_minimal()
```

::: usage
- **`fill`** : la couleur de remplissage, par son nom anglais (`"purple"`) ou son code (`"#6a3d9a"`).
- **`labs()`** : tous les textes du graphique. `NULL` supprime un titre d'axe inutile.
- **`theme_minimal()`** : retire le fond gris.
:::

# Ordonner les barres

`NOM` est un facteur : les barres suivent l'ordre choisi dans `factor()`, en partant du bas. Pour les classer selon leur valeur, on utilise `fct_reorder()`.

```r
ggplot(NOMS, aes(x = PCT, y = fct_reorder(NOM, PCT))) +
  geom_col(fill = "#6a3d9a") +
  labs(title = "Nom de famille des enfants nés en 2021",
       x = "Part des enfants (en %)", y = NULL) +
  theme_minimal()
```

::: usage
`fct_reorder(NOM, PCT)` se lit : « les modalités de `NOM`, rangées selon `PCT` ».
:::

::: piege
**Ne classez pas ce qui a déjà un ordre.** Des tranches d'âge, des niveaux de diplôme ou des années se lisent dans leur ordre naturel. Rangées par valeur, elles deviennent incompréhensibles.
:::

# Dedans ou dehors de aes() ?

L'erreur la plus fréquente avec ggplot2 concerne la couleur. Comparez :

```r
# Une couleur fixe : en dehors de aes()
ggplot(NOMS, aes(x = PCT, y = NOM)) +
  geom_col(fill = "#6a3d9a")

# Une couleur qui dépend d'une colonne : dans aes()
ggplot(NOMS, aes(x = PCT, y = NOM, fill = NOM)) +
  geom_col()
```

::: note
Dans le second graphique, ggplot2 choisit une couleur par modalité et ajoute une légende. Ici, elle ne sert à rien : elle répète ce que dit déjà l'axe. Une couleur doit apporter une information.
:::

# À vous !

::: usage
Dessinez la part de mères qui transmettent leur nom (`NOM_MERE_TRANSMIS`) selon leur tranche d'âge (`AGEMERE_CAT`). Commencez par le tableau, puis ajoutez les couches une à une. Faut-il classer les barres ?
:::

::: note cache Réponse
```
PAR_AGE <- db_orignom |>
  group_by(AGEMERE_CAT) |>
  summarise(PCT = 100 * mean(NOM_MERE_TRANSMIS))

ggplot(PAR_AGE, aes(x = AGEMERE_CAT, y = PCT)) +
  geom_col(fill = "#6a3d9a") +
  labs(title = "Enfants qui portent le nom de leur mère, selon son âge",
       x = NULL, y = "Part des enfants (en %)") +
  theme_minimal()
```

On ne classe pas : les tranches d'âge ont un ordre. Le U de la partie précédente apparaît, et il disparaîtrait avec `fct_reorder()`.
:::
