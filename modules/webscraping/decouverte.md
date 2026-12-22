---
module: webscraping
---

# Explorer le code source d'une page
groupe: Lire une page

Lire une page, puis en extraire toutes les balises d'un type. Le code ci-dessous extrait les titres `h3` de la page des actualités de Statbel.

```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")

page_actualites %>% html_elements("h3") %>% html_text()
```

## À essayer

- Remplacez `"h3"` par `"h2"`, `"p"`, puis `"a"` : que trouve-t-on dans chaque type de balise ?
- Comptez les balises avec `length()` à la place de `html_text()`.
- Ajoutez `%>% html_attr("href")` après `html_elements("a")` : où mènent les liens de la page ?
- `pages_disponibles()` liste les autres pages copiées : essayez la deuxième page des actualités, ou un article.

# Tester des sélecteurs sur une page écrite à la main
groupe: Lire une page

`read_html()` accepte aussi du code HTML écrit dans un texte : idéal pour essayer un sélecteur sur un cas simple, avant un vrai site.

```r
page <- read_html('
<div id="menu">
  <h2>Menu du jour</h2>
  <ul>
    <li class="plat vegetarien">Risotto aux champignons <span class="prix">14</span></li>
    <li class="plat">Steak frites <span class="prix">18</span></li>
    <li class="plat vegetarien">Curry de légumes <span class="prix">13</span></li>
    <li class="dessert">Tiramisu <span class="prix">7</span></li>
  </ul>
</div>')

page %>% html_elements("li.vegetarien") %>% html_text()
```

## À essayer

- Les prix de tous les plats (mais pas du dessert) : `"li.plat span.prix"`.
- Le premier élément de la liste : `"li:first-child"` ; le deuxième : `"li:nth-child(2)"`.
- La même sélection qu'au départ, en XPath : `html_elements(xpath = "//li[contains(@class, 'vegetarien')]")`.
- Ajoutez un plat dans le HTML, avec une nouvelle classe, et sélectionnez-le.

# Suivre un lien vers un article
groupe: Lire une page

Le titre de chaque actualité est un lien vers l'article complet. On extrait l'adresse, puis on lit l'article.

```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")
liste_actu <- page_actualites %>% html_elements("div.view-news-list div.views-row")

url_article <- liste_actu[[1]] %>% html_element("h3 a") %>% html_attr("href")
page_article <- read_html(url_article)

page_article %>% html_element("div.field--name-body") %>% html_text2()
```

## À essayer

- Changez `[[1]]` en `[[4]]` : quel article lisez-vous ?
- Comparez `html_text()` et `html_text2()` sur le texte de l'article : lequel est le plus lisible ?
- Comptez les mots de l'article : `str_count(texte, "\\S+")`, après avoir gardé le texte dans un objet `texte`.
- Les intertitres de l'article sont-ils dans des balises `h2` ? Vérifiez avec `html_elements("div.field--name-body h2")`.

# Les encadrés de Wikipédia
groupe: Lire une page

L'encadré d'un article Wikipédia se transforme en tableau avec `html_table()`. Ici, l'encadré « Administration » de la Belgique.

```r
page <- read_html("https://fr.wikipedia.org/wiki/Belgique")
liste_encadres <- page %>% html_elements("div.infobox_v3 > table")

liste_encadres[[3]] %>% html_table()
```

## À essayer

- Remplacez `Belgique` par `France`, `Allemagne`, `Espagne`, `Italie` ou `Danemark` (les pages copiées pour l'atelier).
- Changez `[[3]]` en `[[4]]`, `[[7]]`… : quel encadré obtenez-vous ?
- Les titres de tous les encadrés : `liste_encadres %>% html_element("caption") %>% html_text()`.
- Les paragraphes de l'article : `page %>% html_elements("p") %>% html_text2() %>% head()`.

# Analyser les actualités collectées
groupe: Analyser les données collectées

`ACTUS_STATBEL` contient les 30 actualités collectées dans le cours. Le webscraping s'arrête là où commence l'analyse.

```r
ACTUS_STATBEL %>%
  count(TX_CATEGORIE, sort = TRUE)
```

## À essayer

- Le nombre d'actualités par jour, en graphique : `ACTUS_STATBEL %>% count(DT_PUBLICATION) %>% ggplot(aes(DT_PUBLICATION, n)) + geom_col()`.
- Les actualités qui parlent d'inflation : `filter(str_detect(TX_TEXTE, "inflation"))`.
- La longueur des articles : `summary(ACTUS_STATBEL$NB_MOTS)`, puis un histogramme avec `hist()`.
- Le résumé est-il toujours le début du texte ? Comparez `TX_RESUME` et `TX_TEXTE` pour quelques actualités.

# Nettoyer les informations des encadrés
groupe: Analyser les données collectées

Les informations des encadrés sont du texte brut, notes de bas de page comprises. Ici, la population de chaque pays.

```r
ENCADRES_PAYS %>%
  filter(str_detect(TX_CATEGORIE, "Population totale")) %>%
  select(TX_PAGE, TX_CATEGORIE, TX_INFO)
```

## À essayer

- Gardez le nombre d'habitants : `str_extract(TX_INFO, "^[0-9 ]+")`, puis retirez les espaces et convertissez avec `as.numeric()`.
- L'année de la population est dans `TX_CATEGORIE` : `str_extract(TX_CATEGORIE, "[0-9]{4}")`.
- Faites de même pour la ligne « Densité » : en quelle unité est-elle donnée ?
- Quels encadrés ont le plus de lignes ? `ENCADRES_PAYS %>% count(TX_ENCADRE, sort = TRUE)`.
