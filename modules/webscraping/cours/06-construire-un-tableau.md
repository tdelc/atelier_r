---
titre: Ranger une actualité dans un tableau
resume: Définir la ligne du tableau, créer un tableau vide avec tibble(), extraire toutes les informations d'une actualité et l'ajouter avec add_row().
partie: Une page statique : Statbel
---

# Que représente une ligne ?

Avant de créer un tableau, une question : **que sera une ligne ?** Une actualité, un jour, une personne, un ménage, une publication ? Ici, **une ligne = une actualité**, et chaque colonne une information sur cette actualité.

::: usage
Nommez vos colonnes de façon systématique. Le cours préfixe le texte par `TX_` : `TX_TITRE`, `TX_DATE`… On repère ainsi d'un coup d'œil qu'une colonne est encore du texte brut, à convertir plus tard (une date, un nombre).
:::

# Créer un tableau vide : tibble()

`tibble()` crée un tableau. On donne le nom de chaque colonne et son type ; `character()` crée une colonne de texte vide :

```r
tableau_actu <- tibble(
  TX_TITRE = character(),
  TX_DATE = character(),
  TX_CATEGORIE = character(),
  TX_RESUME = character(),
  TX_TEXTE = character()
)

tableau_actu
```

**Lecture :** un tableau de 0 ligne et 5 colonnes, toutes de type `<chr>` (texte).

::: note
Créez d'abord des colonnes de **texte** : tout ce qu'on extrait d'une page est du texte. La conversion (en date, en nombre) vient après, une fois les données collectées.
:::

# Extraire une actualité

Le code de la leçon précédente, rassemblé. Chaque information est gardée dans un objet ; rien ne s'affiche :

```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")
liste_actu <- page_actualites %>% html_elements("div.view-news-list div.views-row")

actu <- liste_actu[[1]]

# Les informations de l'actualité
titre <- actu %>% html_element("h3") %>% html_text()
date <- actu %>% html_element("time") %>% html_text()
categorie <- actu %>% html_element("div.views-field-field-theme") %>% html_text()
resume <- actu %>% html_element("div.views-field-body") %>% html_text()

# L'adresse de l'article, puis son texte
url_article <- actu %>% html_element("h3 a") %>% html_attr("href")
page_article <- read_html(url_article)
texte_article <- page_article %>% html_element("div.field--name-body") %>% html_text()
```

# add_row() : ajouter une ligne

`add_row()` ajoute une ligne à un tableau existant, en donnant la valeur de chaque colonne. On réassigne le résultat à `tableau_actu`, sinon l'ajout est perdu :

```r
tableau_actu <- tableau_actu %>%
  add_row(TX_TITRE = titre,
          TX_DATE = date,
          TX_CATEGORIE = categorie,
          TX_RESUME = resume,
          TX_TEXTE = texte_article)

tableau_actu
```

**Lecture :** une ligne, cinq colonnes : toute l'actualité est rangée.

::: note
Tant de lignes de code pour une seule actualité ? Un copier-coller irait plus vite. Mais ce code est presque prêt à collecter les dix actualités de la page, puis tout le site : c'est l'objet des deux leçons suivantes.
:::
