---
titre: Tout le site : la pagination
resume: Comprendre l'adresse des pages suivantes, construire le vecteur des adresses avec paste(), puis tout collecter avec une double boucle ou avec map_df().
partie: Une page statique : Statbel
---

# Comment atteindre les pages suivantes ?

Les actualités de Statbel s'étendent sur près de 300 pages de dix actualités. En bas de chaque page, une **pagination** permet d'aller aux pages suivantes :

![La pagination en bas de la page](images/statbel_pagination.jpg "La pagination de la page des actualités (capture de mai 2024)")

On pourrait extraire, à chaque page, le lien « page suivante ». Il y a plus simple : cliquer sur « 2 » mène à cette adresse :

`https://statbel.fgov.be/fr/nouvelles?fulltext=&field_publication_date_value%5Bmin%5D=&field_publication_date_value%5Bmax%5D=&page=1`

| Morceau | Sens |
|---|---|
| `https://statbel.fgov.be/fr/nouvelles` | l'adresse de base, celle de la première page |
| `?` | début des **paramètres** de l'adresse, séparés par `&` |
| `fulltext=&field_publication_date_value…=&` | des paramètres vides (une recherche, des dates) : on peut les omettre |
| `page=1` | le numéro de la page, qui **commence à 0** : `page=1` est la deuxième page |

**Lecture :** `https://statbel.fgov.be/fr/nouvelles?page=1` suffit. Pour atteindre n'importe quelle page, il suffit de changer le numéro dans l'adresse : pas besoin de suivre les liens.

# Le vecteur des adresses : paste()

`0:2` crée le vecteur 0, 1, 2. `paste()` colle des textes et des vecteurs ; `sep = ""` évite l'espace qu'elle ajoute par défaut :

```r
vecteur_url <- paste("https://statbel.fgov.be/fr/nouvelles?page=", 0:2, sep = "")
vecteur_url
```

::: note
On se limite ici aux **trois premières pages**, celles qui ont été copiées pour l'atelier. Sur le vrai site, ne lancez pas les 300 pages d'un coup pour un essai : commencez petit, vérifiez, puis élargissez.
:::

# Avec deux boucles for

Une première boucle parcourt les pages ; dans chaque page, une seconde parcourt les actualités. La fonction `actu_to_table()` est celle de la leçon précédente :

```r setup
actu_to_table <- function(actu) {
  titre <- actu %>% html_element("h3") %>% html_text()
  date <- actu %>% html_element("time") %>% html_text()
  categorie <- actu %>% html_element("div.views-field-field-theme") %>% html_text()
  resume <- actu %>% html_element("div.views-field-body") %>% html_text()
  url_article <- actu %>% html_element("h3 a") %>% html_attr("href")
  page_article <- read_html(url_article)
  Sys.sleep(2)
  texte_article <- page_article %>% html_element("div.field--name-body") %>% html_text()
  return(tibble(TX_TITRE = titre, TX_DATE = date, TX_CATEGORIE = categorie,
                TX_RESUME = resume, TX_TEXTE = texte_article))
}
```

```r
tableau_actu <- tibble(TX_TITRE = character(), TX_DATE = character(),
                       TX_CATEGORIE = character(), TX_RESUME = character(),
                       TX_TEXTE = character())

for (url in vecteur_url) {
  print(url)                       # la page en cours
  page_actualites <- read_html(url)
  Sys.sleep(1)
  liste_actu <- page_actualites %>% html_elements("div.view-news-list div.views-row")

  for (i in 1:10) {
    tableau_actu <- tableau_actu %>% add_row(actu_to_table(liste_actu[[i]]))
  }
}

nrow(tableau_actu)
```

**Lecture :** 30 actualités, dix par page.

# Avec map_df() : deux fonctions emboîtées

Une seconde fonction, `url_to_table()`, reçoit l'adresse d'une page et renvoie le tableau de ses dix actualités ; elle utilise elle-même `actu_to_table()` :

```r
url_to_table <- function(url) {
  page_actualites <- read_html(url)
  Sys.sleep(1)
  liste_actu <- page_actualites %>% html_elements("div.view-news-list div.views-row")
  return(liste_actu %>% map_df(actu_to_table))
}

tableau_actu <- vecteur_url %>% map_df(url_to_table)
tableau_actu %>% select(TX_TITRE, TX_DATE, TX_CATEGORIE)
```

**Lecture :** toute la collecte tient en deux lignes : la liste des adresses, et `map_df()`. Les sélecteurs, eux, sont rangés dans les fonctions : si le site change, c'est là, et là seulement, qu'il faudra corriger.

# Et maintenant : analyser

Le tableau collecté est celui du module : `ACTUS_STATBEL` contient ces 30 actualités, avec le texte nettoyé, l'adresse, la date convertie et le nombre de mots. Les thèmes les plus fréquents :

```r
ACTUS_STATBEL %>% count(TX_CATEGORIE, sort = TRUE)
```

Et les articles les plus longs :

```r
ACTUS_STATBEL %>%
  arrange(desc(NB_MOTS)) %>%
  select(TX_TITRE, DT_PUBLICATION, NB_MOTS) %>%
  head(5)
```

::: note
Le **Dictionnaire** (en haut de l'écran) décrit chaque colonne de `ACTUS_STATBEL`. Le webscraping s'arrête là où commence l'analyse de données : à vous de jouer, dans **Découverte** et dans les **Exercices**.
:::
