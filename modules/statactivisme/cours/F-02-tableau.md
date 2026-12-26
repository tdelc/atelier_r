---
titre: Un tableau à diffuser
resume: Calculer un tableau court, puis l'habiller avec le paquet gt - titre, libellés, pourcentages, source.
partie: Mettre en forme une statistique
---

# Deux temps : calculer, puis présenter

Un tableau se construit toujours en deux temps :

::: etape
1. **Calculer** avec les verbes que vous connaissez : `group_by()`, `summarise()`, `mutate()`…
2. **Présenter** le résultat avec le paquet **gt** : titre, libellés, format des nombres, source.
:::

Nous repartons de `db_orignom`, la base de la partie « Produire une statistique ». Elle est déjà chargée, il n'y a rien à préparer.

```r
db_orignom |>
  count(FILIATION, NOM)
```

Ce tableau est juste, et personne ne le lira : quinze lignes, des effectifs impossibles à comparer, des préfixes techniques.

# Choisir ce que l'on montre

Le message : **quand les parents ont le choix, le nom du père domine**. Il suffit pour cela d'une ligne par situation et de trois pourcentages.

```r
SITUATIONS <- db_orignom |>
  group_by(FILIATION) |>
  summarise(NB         = n(),
            PERE_SEUL  = mean(NOM == "Père"),
            DOUBLE_NOM = mean(NOM %in% c("Père-Mère", "Mère-Père")),
            MERE_SEUL  = mean(NOM == "Mère"))

SITUATIONS
```

::: note
Chaque **ligne** fait 100 %, à 0,4 point près : il manque la modalité « Autre ». On l'a retirée pour alléger, il faudra l'écrire sous le tableau.
:::

# Ajouter une ligne « Ensemble »

Votre lectorat a besoin d'un point de repère. R ne gère pas très bien nativement les lignes ou les colonnes de totaux. Pour pallier, on calcule la même chose sans le `group_by()`, puis on colle les deux tableaux avec `bind_rows()`.

```r
ENSEMBLE <- db_orignom |>
  summarise(NB         = n(),
            PERE_SEUL  = mean(NOM == "Père"),
            DOUBLE_NOM = mean(NOM %in% c("Père-Mère", "Mère-Père")),
            MERE_SEUL  = mean(NOM == "Mère")) |>
  mutate(FILIATION = "4_Ensemble des naissances")

TABLEAU <- bind_rows(SITUATIONS, ENSEMBLE) |>
  mutate(FILIATION = str_sub(FILIATION, 3))   # retire "1_", "2_"...

TABLEAU
```

::: usage
- **`bind_rows()`** empile deux tableaux qui ont les mêmes noms de colonnes.
- **`str_sub(FILIATION, 3)`** garde le texte à partir du 3e caractère. Le préfixe a servi à trier, on peut l'enlever.
:::

# Le tableau brut avec gt()

```r norun
install.packages("gt")   # une seule fois
library(gt)              # au début du script
```

```r
gt(TABLEAU)
```

Dans l'atelier, `gt` est déjà chargé. Dans RStudio, le tableau s'affiche dans le **Viewer**, en bas à droite.

C'est déjà plus lisible, mais les colonnes portent encore leurs noms de code et les parts ont neuf décimales.

# Libellés et pourcentages

Comme pour les verbes, on enchaîne les fonctions avec `|>`.

```r
TAB_GT <- gt(TABLEAU) |>
  cols_label(FILIATION  = "Situation des parents",
             NB         = "Naissances",
             PERE_SEUL  = "Seul nom du père",
             DOUBLE_NOM = "Les deux noms",
             MERE_SEUL  = "Seul nom de la mère") |>
  fmt_integer(columns = NB, locale = "fr") |>
  fmt_percent(columns = c(PERE_SEUL, DOUBLE_NOM, MERE_SEUL),
              decimals = 1, locale = "fr")

TAB_GT
```

::: usage
| Fonction | Rôle |
|---|---|
| `cols_label(COLONNE = "Libellé")` | un vrai nom pour chaque colonne |
| `fmt_integer(columns)` | 270679 devient 270 679 |
| `fmt_percent(columns, decimals)` | 0,932 devient 93,2 % |

`locale = "fr"` met la virgule et les espaces à la française.
:::

::: piege
**Combien de décimales ?** Une au maximum, et souvent zéro. « 93,234 % » n'est pas plus sérieux que « 93 % » : personne ne retient les décimales, et elles donnent une impression de précision que les données n'ont pas toujours.
:::

# Titre, champ et source

```r
TAB_GT <- TAB_GT |>
  tab_header(
    title    = "Le nom du père domine, que les parents soient mariés ou non",
    subtitle = "Nom de famille porté par les enfants nés en France en 2021"
  ) |>
  tab_footnote("Aucune reconnaissance du père dans le fichier. Il peut être connu : plus de la moitié de ces enfants portent son nom.",
               locations = cells_body(columns = FILIATION, rows = 3)) |>
  tab_source_note("Lecture : 93,2 % des enfants de parents mariés portent le seul nom de leur père. Les autres cas (0,1 %) ne sont pas affichés.") |>
  tab_source_note("Champ : naissances de 2021 en France, hors jugements déclaratifs.") |>
  tab_source_note("Source : Insee, état civil 2021. Calculs : nom du collectif.")

TAB_GT
```

::: usage
- **`tab_header()`** : le titre porte le message, le sous-titre dit ce que l'on mesure.
- **`tab_footnote()`** : une note accrochée à une case. Ici, la limite que nous avons découverte dans la partie précédente.
- **`tab_source_note()`** : une ligne sous le tableau. On peut en mettre plusieurs.
:::

# Guider le regard

Dernière étape : aligner, et mettre en valeur **une** chose. Ici, la ligne « Ensemble » en gras et la colonne du message en couleur.

```r
TAB_GT |>
  opt_align_table_header(align = "left") |>
  tab_style(style = cell_text(weight = "bold"),
            locations = cells_body(rows = 4)) |>
  tab_style(style = cell_fill(color = "#ece4f5"),
            locations = cells_body(columns = PERE_SEUL)) |>
  cols_width(FILIATION ~ px(300))
```

::: usage
`tab_style()` a besoin de deux informations : **quel style** (`cell_text()`, `cell_fill()`) et **à quel endroit** (`cells_body()`, avec des colonnes, des lignes, ou les deux).
:::

::: piege
Trois couleurs, des bordures partout et des lignes grisées une sur deux : le tableau devient plus difficile à lire. Si tout est mis en valeur, rien ne l'est.
:::

# Enregistrer le tableau

Ces commandes écrivent un fichier dans votre dossier de travail, elles ne fonctionnent que dans RStudio.

```r norun
gtsave(TAB_GT, "tableau_noms.png")    # une image, pour les réseaux sociaux
gtsave(TAB_GT, "tableau_noms.html")   # une page web, pour un site
gtsave(TAB_GT, "tableau_noms.docx")   # un tableau modifiable dans Word
```

::: note
L'export en `.png` a besoin du paquet `webshot2` et d'un navigateur de type Chrome sur votre ordinateur. Dans un rapport ou sur un site, préférez `.docx` ou `.html` : le lecteur pourra copier les chiffres, et un lecteur d'écran pourra les lire.
:::

# À vous !

::: usage
Faites le même tableau selon la nationalité de la mère (`NATIO_MERE`), pour les seuls parents **non mariés**. Quel titre lui donnez-vous ?
:::

::: note cache Réponse
On commence par `filter(!MARIAGE)`, puis `group_by(NATIO_MERE)`. Hors mariage, 74 % des enfants de mère française portent le seul nom du père, et 72 % des enfants de mère étrangère. Un titre possible : « Hors mariage, le nom du père domine, que la mère soit française ou étrangère ». Le champ « parents non mariés » doit apparaître dans le titre ou le sous-titre : sans lui, le tableau raconte autre chose.
:::
