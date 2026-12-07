---
titre: Extraire par bloc d'information
resume: Pourquoi extraire chaque information séparément est risqué ; cibler la balise qui contient toute l'actualité, puis y chercher chaque élément ; suivre le lien vers l'article.
partie: Une page statique : Statbel
---

# Le risque des vecteurs séparés

Nous savons extraire les dix titres, les dix thèmes, les dix dates. Mais si une actualité n'avait **pas** de résumé, nous obtiendrions dix titres et neuf résumés : impossible de savoir quel résumé va avec quel titre.

::: piege
Extraire chaque information **séparément** est risqué : la structure varie d'un élément à l'autre (un thème absent, un résumé manquant), et les vecteurs n'ont plus la même longueur.
:::

La solution : cibler la balise qui **englobe** toute l'actualité, puis chercher chaque information **à l'intérieur** de ce bloc. Une information absente donnera alors une valeur manquante (`NA`), à sa place.

![La balise qui englobe une actualité](images/statbel_bloc_actualite.jpg "Une balise div de classe views-row contient toute l'actualité")

# Les blocs : div.views-row

Chaque actualité est dans une balise `<div class="views-row">` :

```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")

page_actualites %>% html_elements("div.views-row")
```

**Lecture :** **onze** blocs, pour dix actualités. Il y en a un de trop.

```r
blocs <- page_actualites %>% html_elements("div.views-row")
blocs[[11]] %>% html_text()
```

**Lecture :** le onzième bloc n'est pas une actualité : c'est une date du **calendrier de diffusion**, affiché à côté des actualités et balisé de la même façon. Notre sélecteur est trop large.

# Préciser : les blocs de la liste des actualités

En lisant le code source, on voit que les actualités sont toutes dans une balise `<div class="view-news-list">`, qui ne contient pas le calendrier. On demande donc les `div.views-row` **contenus dans** `div.view-news-list` :

```r
page_actualites %>% html_elements("div.view-news-list div.views-row")
```

**Lecture :** dix blocs, une par actualité. En XPath, la même chose :

```r
page_actualites %>%
  html_elements(xpath = "//div[contains(@class,'view-news-list')]//div[@class = 'views-row']")
```

On garde cette liste :

```r
liste_actu <- page_actualites %>% html_elements("div.view-news-list div.views-row")
```

# Explorer une actualité

`liste_actu` est une **liste** de dix éléments. On en lit un avec les doubles crochets `[[ ]]` et sa position (qui commence à 1). Puis on applique, **sur ce bloc seulement**, les sélecteurs trouvés à la leçon précédente :

```r
actu <- liste_actu[[1]]

actu %>% html_element("h3") %>% html_text()                            # titre
actu %>% html_element("time") %>% html_text()                          # date
actu %>% html_element("div.views-field-field-theme") %>% html_text()   # thème
actu %>% html_element("div.views-field-body") %>% html_text()          # résumé
```

::: piege
En XPath, il faut un **point** au début du chemin pour chercher **dans le bloc** : `.//h3`. Sans le point, `//h3` repart de toute la page, et renvoie le premier titre de la page, quel que soit le bloc.

```r
actu %>% html_element(xpath = ".//h3") %>% html_text()
```
:::

# Suivre le lien : l'article complet

Le résumé ne suffit pas : nous voulons le **texte complet**. Il est sur la page de l'article, dont l'adresse est dans le lien du titre :

```r
url_article <- actu %>% html_element("h3 a") %>% html_attr("href")
url_article
```

Cette adresse n'était pas connue au départ : le programme l'a **découverte** sur la page, et peut maintenant aller la lire. On explore la nouvelle page comme la première :

```r
page_article <- read_html(url_article)

page_article %>% html_element("div.field--name-body") %>% html_text2() %>% substr(1, 300)
```

::: note
`substr(…, 1, 300)` n'affiche que les 300 premiers caractères. **La démarche, à retenir :** repérer la balise qui englobe chaque bloc, extraire la liste des blocs, puis chercher chaque information dans chaque bloc. Les données restent cohérentes, même quand une information manque.
:::
