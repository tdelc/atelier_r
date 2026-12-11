---
module: webscraping
---

# Les titres de la deuxième page
niveau: 1
groupe: Lire une page
theme: read_html + html_elements + html_text

## Énoncé
Extrayez les dix titres d'actualités de la **deuxième** page des actualités de Statbel.

## Indice
La deuxième page a pour adresse `https://statbel.fgov.be/fr/nouvelles?page=1` (la numérotation commence à 0). Les titres sont dans des balises `h3`.

## Code de départ
```r
read_html("https://statbel.fgov.be/fr/nouvelles?page=1") %>%
  html_elements(...) %>%
  html_text()
```

## Correction
```r
read_html("https://statbel.fgov.be/fr/nouvelles?page=1") %>%
  html_elements("div.view-news-list h3") %>%
  html_text()
```

## Commentaire
Dix titres, de « L’inflation s’élève à 5,09% » à « 28.832.178 animaux abattus en octobre 2026 ». Le sélecteur `"h3"` seul donne ici le même résultat ; `div.view-news-list h3` est plus sûr, si la page contenait d'autres titres `h3`.

# Les dates de publication
niveau: 1
groupe: Lire une page
theme: html_elements + html_text

## Énoncé
Extrayez les dates de publication des dix actualités de la première page, sous forme de texte.

## Indice
Inspectez une date : elle est dans une balise `time`.

## Code de départ
```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")
page_actualites %>% ...
```

## Correction
```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")
page_actualites %>%
  html_elements("div.view-news-list time") %>%
  html_text()
```

## Commentaire
Du 4 décembre au 27 novembre 2026 : trois actualités le 4 décembre, trois le 30 novembre. Avec `html_elements("time")` seul, vous auriez aussi la date du calendrier de diffusion, affiché à côté des actualités.

# Combien de liens ?
niveau: 1
groupe: Lire une page
theme: html_elements + length

## Énoncé
Combien de liens (balises `a`) la page des actualités contient-elle ?

## Indice
`length()` compte les éléments d'une liste.

## Correction
```r
read_html("https://statbel.fgov.be/fr/nouvelles") %>%
  html_elements("a") %>%
  length()
```

## Commentaire
27 liens dans la copie de l'atelier, dont deux par actualité (l'image et le titre). Sur le vrai site, il y en a bien plus : les menus de navigation ont été retirés des copies, qui ne gardent que ce que le cours utilise.

# Le thème de la cinquième actualité
niveau: 1
groupe: Lire une page
theme: liste + [[ ]] + html_element

## Énoncé
Quel est le **thème** de la cinquième actualité de la première page ?

## Indice
Gardez d'abord la liste des blocs d'actualités dans un objet, puis prenez le cinquième avec `[[5]]`.

## Code de départ
```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")
liste_actu <- page_actualites %>% html_elements("div.view-news-list div.views-row")

```

## Correction
```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")
liste_actu <- page_actualites %>% html_elements("div.view-news-list div.views-row")
liste_actu[[5]] %>% html_element("div.views-field-field-theme") %>% html_text()
```

## Commentaire
« Emploi & formation ». Attention à l'écriture `page_actualites %>% html_elements(...)[[5]]` en une seule ligne : `[[5]]` s'appliquerait au **sélecteur** (le texte), et non au résultat. Passez par un objet.

# Les noms des produits
niveau: 2
groupe: Les sélecteurs, sur une page d'exemple
theme: read_html sur du texte + html_elements

## Énoncé
Le code de préparation contient le code source d'une petite page de boutique, dans le texte `html_boutique`. Lisez-le avec `read_html()`, puis extrayez le **nom** de chaque produit.

## Indice
`read_html()` accepte aussi du code HTML écrit dans un texte. Les noms sont dans des balises `span` de classe `nom`.

## Préparation
```r
html_boutique <- '<div id="catalogue">
  <h2>Fruits de saison</h2>
  <ul>
    <li class="produit"><span class="nom">Pommes</span><span class="prix">2,50</span><a href="/produits/pommes">Voir</a></li>
    <li class="produit promo"><span class="nom">Poires</span><span class="prix">3,10</span><a href="/produits/poires">Voir</a></li>
    <li class="produit"><span class="nom">Kiwis</span><a href="/produits/kiwis">Voir</a></li>
    <li class="produit promo"><span class="nom">Raisins</span><span class="prix">4,20</span><a href="/produits/raisins">Voir</a></li>
  </ul>
  <table id="horaires">
    <tr><th>Jour</th><th>Ouverture</th></tr>
    <tr><td>Lundi</td><td>Fermé</td></tr>
    <tr><td>Mardi</td><td>9h-18h</td></tr>
    <tr><td>Samedi</td><td>8h-13h</td></tr>
  </table>
</div>'
```

## Code de départ
```r
page <- read_html(html_boutique)
page %>% ...
```

## Correction
```r
page <- read_html(html_boutique)
page %>% html_elements("span.nom") %>% html_text()
```

## Commentaire
Pommes, Poires, Kiwis, Raisins. Lire du HTML écrit à la main est un bon moyen de tester un sélecteur sur un cas simple, avant de l'essayer sur un vrai site.

# Les produits en promotion
niveau: 2
groupe: Les sélecteurs, sur une page d'exemple
theme: plusieurs classes + descendant

## Énoncé
Extrayez le nom des seuls produits **en promotion**.

## Indice
Les produits en promotion ont deux classes : `produit` et `promo`. En CSS, on en indique une, puis on descend vers le nom.

## Préparation
```r
html_boutique <- '<div id="catalogue">
  <h2>Fruits de saison</h2>
  <ul>
    <li class="produit"><span class="nom">Pommes</span><span class="prix">2,50</span><a href="/produits/pommes">Voir</a></li>
    <li class="produit promo"><span class="nom">Poires</span><span class="prix">3,10</span><a href="/produits/poires">Voir</a></li>
    <li class="produit"><span class="nom">Kiwis</span><a href="/produits/kiwis">Voir</a></li>
    <li class="produit promo"><span class="nom">Raisins</span><span class="prix">4,20</span><a href="/produits/raisins">Voir</a></li>
  </ul>
  <table id="horaires">
    <tr><th>Jour</th><th>Ouverture</th></tr>
    <tr><td>Lundi</td><td>Fermé</td></tr>
    <tr><td>Mardi</td><td>9h-18h</td></tr>
    <tr><td>Samedi</td><td>8h-13h</td></tr>
  </table>
</div>'
```

## Code de départ
```r
page <- read_html(html_boutique)

```

## Correction
```r
page <- read_html(html_boutique)
page %>% html_elements("li.promo span.nom") %>% html_text()
```

## Commentaire
Poires et Raisins. `li.promo` cible les `li` qui ont la classe `promo`, quelles que soient leurs autres classes ; l'espace signifie « contenu dans ».

# Les liens des produits
niveau: 2
groupe: Les sélecteurs, sur une page d'exemple
theme: html_attr

## Énoncé
Extrayez l'adresse (attribut `href`) du lien « Voir » de chaque produit.

## Indice
`html_attr("href")` après `html_elements()`.

## Préparation
```r
html_boutique <- '<div id="catalogue">
  <h2>Fruits de saison</h2>
  <ul>
    <li class="produit"><span class="nom">Pommes</span><span class="prix">2,50</span><a href="/produits/pommes">Voir</a></li>
    <li class="produit promo"><span class="nom">Poires</span><span class="prix">3,10</span><a href="/produits/poires">Voir</a></li>
    <li class="produit"><span class="nom">Kiwis</span><a href="/produits/kiwis">Voir</a></li>
    <li class="produit promo"><span class="nom">Raisins</span><span class="prix">4,20</span><a href="/produits/raisins">Voir</a></li>
  </ul>
  <table id="horaires">
    <tr><th>Jour</th><th>Ouverture</th></tr>
    <tr><td>Lundi</td><td>Fermé</td></tr>
    <tr><td>Mardi</td><td>9h-18h</td></tr>
    <tr><td>Samedi</td><td>8h-13h</td></tr>
  </table>
</div>'
```

## Code de départ
```r
page <- read_html(html_boutique)

```

## Correction
```r
page <- read_html(html_boutique)
page %>% html_elements("li.produit a") %>% html_attr("href")
```

## Commentaire
Quatre adresses **relatives** (`/produits/pommes`…) : elles commencent par `/` et se complètent avec l'adresse du site. `html_text()` aurait donné quatre fois « Voir » : le texte affiché, pas la destination.

# Les prix en promotion, en XPath
niveau: 3
groupe: Les sélecteurs, sur une page d'exemple
theme: XPath + contains

## Énoncé
Avec un sélecteur **XPath**, extrayez le prix des produits en promotion.

## Indice
En XPath, `contains(@class, 'promo')` teste si l'attribut `class` contient `promo`. Puis `/span[@class = 'prix']` descend vers le prix.

## Préparation
```r
html_boutique <- '<div id="catalogue">
  <h2>Fruits de saison</h2>
  <ul>
    <li class="produit"><span class="nom">Pommes</span><span class="prix">2,50</span><a href="/produits/pommes">Voir</a></li>
    <li class="produit promo"><span class="nom">Poires</span><span class="prix">3,10</span><a href="/produits/poires">Voir</a></li>
    <li class="produit"><span class="nom">Kiwis</span><a href="/produits/kiwis">Voir</a></li>
    <li class="produit promo"><span class="nom">Raisins</span><span class="prix">4,20</span><a href="/produits/raisins">Voir</a></li>
  </ul>
  <table id="horaires">
    <tr><th>Jour</th><th>Ouverture</th></tr>
    <tr><td>Lundi</td><td>Fermé</td></tr>
    <tr><td>Mardi</td><td>9h-18h</td></tr>
    <tr><td>Samedi</td><td>8h-13h</td></tr>
  </table>
</div>'
```

## Code de départ
```r
page <- read_html(html_boutique)
page %>% html_elements(xpath = "...") %>% html_text()
```

## Correction
```r
page <- read_html(html_boutique)
page %>%
  html_elements(xpath = "//li[contains(@class, 'promo')]/span[@class = 'prix']") %>%
  html_text()
```

## Commentaire
« 3,10 » et « 4,20 ». Avec `@class = 'promo'`, rien ne serait trouvé : l'attribut vaut `produit promo`, et `=` exige l'égalité exacte. D'où `contains()`.

# Le prix moyen
niveau: 3
groupe: Les sélecteurs, sur une page d'exemple
theme: html_text + str_replace + as.numeric

## Énoncé
Calculez le prix moyen des produits dont le prix est affiché.

## Indice
Les prix sont du texte, avec une virgule : remplacez-la par un point (`str_replace()`), puis `as.numeric()`, puis `mean()`.

## Préparation
```r
html_boutique <- '<div id="catalogue">
  <h2>Fruits de saison</h2>
  <ul>
    <li class="produit"><span class="nom">Pommes</span><span class="prix">2,50</span><a href="/produits/pommes">Voir</a></li>
    <li class="produit promo"><span class="nom">Poires</span><span class="prix">3,10</span><a href="/produits/poires">Voir</a></li>
    <li class="produit"><span class="nom">Kiwis</span><a href="/produits/kiwis">Voir</a></li>
    <li class="produit promo"><span class="nom">Raisins</span><span class="prix">4,20</span><a href="/produits/raisins">Voir</a></li>
  </ul>
  <table id="horaires">
    <tr><th>Jour</th><th>Ouverture</th></tr>
    <tr><td>Lundi</td><td>Fermé</td></tr>
    <tr><td>Mardi</td><td>9h-18h</td></tr>
    <tr><td>Samedi</td><td>8h-13h</td></tr>
  </table>
</div>'
```

## Code de départ
```r
page <- read_html(html_boutique)

```

## Correction
```r
page <- read_html(html_boutique)
page %>%
  html_elements("span.prix") %>%
  html_text() %>%
  str_replace(",", ".") %>%
  as.numeric() %>%
  mean()
```

## Commentaire
3,27 € en moyenne, sur trois produits : les kiwis n'ont pas de prix. Tout ce qu'on extrait d'une page est du **texte** ; le convertir en nombre fait partie du travail.

# Un tableau par bloc
niveau: 3
groupe: Blocs et tableaux
theme: fonction + map_df + NA

## Énoncé
Construisez un tableau avec une ligne par produit et deux colonnes : `nom` et `prix` (en texte). Le kiwi, qui n'a pas de prix, doit avoir un prix manquant (`NA`).

## Indice
Extraire les noms et les prix séparément donnerait quatre noms et trois prix. Écrivez une fonction qui reçoit **un** produit (une balise `li`) et renvoie un `tibble()` d'une ligne, puis `map_df()`.

## Préparation
```r
html_boutique <- '<div id="catalogue">
  <h2>Fruits de saison</h2>
  <ul>
    <li class="produit"><span class="nom">Pommes</span><span class="prix">2,50</span><a href="/produits/pommes">Voir</a></li>
    <li class="produit promo"><span class="nom">Poires</span><span class="prix">3,10</span><a href="/produits/poires">Voir</a></li>
    <li class="produit"><span class="nom">Kiwis</span><a href="/produits/kiwis">Voir</a></li>
    <li class="produit promo"><span class="nom">Raisins</span><span class="prix">4,20</span><a href="/produits/raisins">Voir</a></li>
  </ul>
  <table id="horaires">
    <tr><th>Jour</th><th>Ouverture</th></tr>
    <tr><td>Lundi</td><td>Fermé</td></tr>
    <tr><td>Mardi</td><td>9h-18h</td></tr>
    <tr><td>Samedi</td><td>8h-13h</td></tr>
  </table>
</div>'
```

## Code de départ
```r
page <- read_html(html_boutique)
produit_to_table <- function(produit) {
  tibble(nom = ...,
         prix = ...)
}

```

## Correction
```r
page <- read_html(html_boutique)
produit_to_table <- function(produit) {
  tibble(nom = produit %>% html_element("span.nom") %>% html_text(),
         prix = produit %>% html_element("span.prix") %>% html_text())
}
page %>% html_elements("li.produit") %>% map_df(produit_to_table)
```

## Commentaire
Quatre lignes, et un `NA` pour le prix du kiwi, **à sa place**. C'est tout l'intérêt de l'extraction par bloc : `html_element()` (sans *s*) renvoie un élément vide quand la balise manque, et `html_text()` en fait un `NA`.

# Le tableau des horaires
niveau: 2
groupe: Blocs et tableaux
theme: html_table

## Énoncé
La page de la boutique contient un tableau des horaires. Transformez-le en tableau R.

## Indice
Le tableau a l'identifiant `horaires` : sélecteur `table#horaires`, puis `html_table()`.

## Préparation
```r
html_boutique <- '<div id="catalogue">
  <h2>Fruits de saison</h2>
  <ul>
    <li class="produit"><span class="nom">Pommes</span><span class="prix">2,50</span><a href="/produits/pommes">Voir</a></li>
    <li class="produit promo"><span class="nom">Poires</span><span class="prix">3,10</span><a href="/produits/poires">Voir</a></li>
    <li class="produit"><span class="nom">Kiwis</span><a href="/produits/kiwis">Voir</a></li>
    <li class="produit promo"><span class="nom">Raisins</span><span class="prix">4,20</span><a href="/produits/raisins">Voir</a></li>
  </ul>
  <table id="horaires">
    <tr><th>Jour</th><th>Ouverture</th></tr>
    <tr><td>Lundi</td><td>Fermé</td></tr>
    <tr><td>Mardi</td><td>9h-18h</td></tr>
    <tr><td>Samedi</td><td>8h-13h</td></tr>
  </table>
</div>'
```

## Code de départ
```r
page <- read_html(html_boutique)

```

## Correction
```r
page <- read_html(html_boutique)
page %>% html_element("table#horaires") %>% html_table()
```

## Commentaire
Trois lignes, deux colonnes. Comme le tableau a une ligne d'en-têtes (`th`), `html_table()` s'en sert pour nommer les colonnes : `Jour` et `Ouverture`, et non `X1` et `X2` comme pour les encadrés de Wikipédia.

# L'encadré Démographie de l'Italie
niveau: 3
groupe: Blocs et tableaux
theme: Wikipédia + [[ ]] + html_table

## Énoncé
Extrayez, sous forme de tableau, l'encadré **Démographie** de l'article Wikipédia sur l'Italie.

## Indice
Listez les tableaux de `div.infobox_v3 > table`, puis trouvez le bon. Les encadrés sont dans le même ordre pour tous les pays : un tableau sans titre, un titre vide, Administration, Géographie, Histoire, Démographie…

## Code de départ
```r
page <- read_html("https://fr.wikipedia.org/wiki/Italie")
liste_encadres <- page %>% html_elements("div.infobox_v3 > table")

```

## Correction
```r
page <- read_html("https://fr.wikipedia.org/wiki/Italie")
liste_encadres <- page %>% html_elements("div.infobox_v3 > table")
liste_encadres[[6]] %>% html_table()
```

## Commentaire
Trois lignes : le gentilé, la population totale (58 934 177 habitants en 2025) et la densité. Pour retrouver l'encadré sans compter, on peut lire les titres : `liste_encadres %>% map_chr(~ .x %>% html_element("caption") %>% html_text())`.

# Le titre et le thème d'une page entière
niveau: 4
groupe: Automatiser la collecte
theme: fonction + map_df

## Énoncé
Écrivez une fonction `titre_et_theme()` qui reçoit un bloc d'actualité et renvoie un tableau d'une ligne avec `TX_TITRE` et `TX_CATEGORIE`. Appliquez-la aux dix actualités de la **troisième** page.

## Indice
La troisième page est `?page=2`. Le modèle : `actu_to_table()` de la leçon « Une fonction, puis une boucle », sans la lecture de l'article.

## Code de départ
```r
titre_et_theme <- function(actu) {
  tibble(TX_TITRE = ...,
         TX_CATEGORIE = ...)
}

```

## Correction
```r
titre_et_theme <- function(actu) {
  tibble(TX_TITRE = actu %>% html_element("h3") %>% html_text(),
         TX_CATEGORIE = actu %>% html_element("div.views-field-field-theme") %>% html_text())
}
page <- read_html("https://statbel.fgov.be/fr/nouvelles?page=2")
page %>%
  html_elements("div.view-news-list div.views-row") %>%
  map_df(titre_et_theme)
```

## Commentaire
Dix lignes, du Census au secteur environnemental. Une fonction simple, testée sur une page, puis appliquée à toutes : c'est la démarche de tout le cours.

# Les thèmes des trois pages
niveau: 4
groupe: Automatiser la collecte
theme: paste + map + unlist + count

## Énoncé
Pour les trois pages d'actualités copiées (`?page=0` à `?page=2`), récupérez le **thème** de chaque actualité, puis comptez les actualités par thème, de la plus fréquente à la moins fréquente.

## Indice
Une fonction qui reçoit une adresse et renvoie le vecteur des thèmes de la page ; `map()` sur le vecteur des adresses, puis `unlist()`. Mettez le résultat dans un `tibble()` pour utiliser `count(..., sort = TRUE)`.

## Code de départ
```r
themes_page <- function(url) {
  ...
}
vecteur_url <- paste("https://statbel.fgov.be/fr/nouvelles?page=", 0:2, sep = "")

```

## Correction
```r
themes_page <- function(url) {
  read_html(url) %>%
    html_elements("div.view-news-list div.views-field-field-theme") %>%
    html_text()
}
vecteur_url <- paste("https://statbel.fgov.be/fr/nouvelles?page=", 0:2, sep = "")
tibble(TX_CATEGORIE = vecteur_url %>% map(themes_page) %>% unlist()) %>%
  count(TX_CATEGORIE, sort = TRUE)
```

## Commentaire
Douze thèmes ; « Entreprises » en tête avec 5 actualités, puis les indicateurs conjoncturels (4). Le même résultat que `ACTUS_STATBEL %>% count(TX_CATEGORIE, sort = TRUE)` : vous venez de refaire la collecte du module, pour une colonne.

# La capitale de six pays
niveau: 5
groupe: Automatiser la collecte
theme: fonction + paste + html_table + filter + map_df

## Énoncé
Pour les six pays du cours, construisez un tableau avec deux colonnes : `pays` et `capitale` (le texte de l'encadré, tel quel).

## Indice
Une fonction qui reçoit un nom de pays : elle fabrique l'adresse avec `paste()`, lit la page, prend l'encadré Administration (le troisième tableau), le passe à `html_table()`, garde la ligne `X1 == "Capitale"`, puis renvoie le pays et la colonne `X2`.

## Code de départ
```r
capitale_pays <- function(pays) {
  ...
}
c("France", "Belgique", "Allemagne", "Espagne", "Italie", "Danemark") %>% map_df(capitale_pays)
```

## Correction
```r
capitale_pays <- function(pays) {
  page <- read_html(paste("https://fr.wikipedia.org/wiki/", pays, sep = ""))
  encadres <- page %>% html_elements("div.infobox_v3 > table")
  encadres[[3]] %>%
    html_table() %>%
    filter(X1 == "Capitale") %>%
    mutate(pays = pays) %>%
    select(pays, capitale = X2)
}
c("France", "Belgique", "Allemagne", "Espagne", "Italie", "Danemark") %>% map_df(capitale_pays)
```

## Commentaire
Six capitales, collées à leurs coordonnées géographiques (« Paris48° 52′ N… ») : il reste à nettoyer, avec `str_extract(capitale, "^[^0-9]+")`. `select(pays, capitale = X2)` choisit et renomme en une fois.

# La longueur des articles par thème
niveau: 3
groupe: Analyser les données collectées
theme: group_by + summarise

## Énoncé
Avec `ACTUS_STATBEL`, calculez pour chaque thème le nombre d'actualités (`actualites`) et le nombre **moyen** de mots du texte, arrondi à l'unité (`mots_moyen`). Triez du thème aux articles les plus longs au thème aux articles les plus courts.

## Indice
`group_by()`, `summarise()` avec `n()` et `round(mean(NB_MOTS))`, puis `arrange(desc(...))`.

## Code de départ
```r
ACTUS_STATBEL %>%
  group_by(TX_CATEGORIE) %>%
  summarise(...)
```

## Correction
```r
ACTUS_STATBEL %>%
  group_by(TX_CATEGORIE) %>%
  summarise(actualites = n(), mots_moyen = round(mean(NB_MOTS))) %>%
  arrange(desc(mots_moyen))
```

## Commentaire
Les deux actualités sur les prix à la consommation sont les plus longues (1 606 mots en moyenne) : les communiqués sur l'inflation détaillent tous les postes. Prudence : avec une à cinq actualités par thème, ces moyennes décrivent ces 30 actualités, pas l'ensemble des publications de Statbel.

# Les jours les plus chargés
niveau: 2
groupe: Analyser les données collectées
theme: count + arrange

## Énoncé
Avec `ACTUS_STATBEL`, quels sont les trois jours où Statbel a publié le plus d'actualités ? Donnez le tableau des trois jours, avec leur nombre d'actualités.

## Indice
`count(DT_PUBLICATION)`, puis `arrange(desc(n))` et `head(3)`.

## Correction
```r
ACTUS_STATBEL %>%
  count(DT_PUBLICATION) %>%
  arrange(desc(n)) %>%
  head(3)
```

## Commentaire
Le 19 et le 26 novembre (4 actualités chacun), puis le 25 novembre (3). `DT_PUBLICATION` est une vraie date, convertie depuis le texte « 19 novembre 2026 » : c'est elle qu'il faut utiliser pour trier ou compter par période.

# Les actualités sur la mobilité
niveau: 2
groupe: Analyser les données collectées
theme: filter + str_detect

## Énoncé
Avec `ACTUS_STATBEL`, gardez les actualités dont l'**adresse** (`TX_URL`) contient `/themes/mobilite/`, et affichez leur titre.

## Indice
`filter(str_detect(TX_URL, "/themes/mobilite/"))`.

## Correction
```r
ACTUS_STATBEL %>%
  filter(str_detect(TX_URL, "/themes/mobilite/")) %>%
  select(TX_TITRE)
```

## Commentaire
Deux actualités : les ports et la navigation intérieure. L'adresse d'une page porte souvent une information utile (ici, la rubrique du site) : c'est une raison de la collecter, même si elle ne s'affiche pas.

# La superficie des six pays
niveau: 4
groupe: Analyser les données collectées
theme: str_extract + str_remove_all + as.numeric

## Énoncé
Avec `ENCADRES_PAYS`, gardez la ligne « Superficie totale » de chaque pays et convertissez-la en **nombre** de km² (colonne `superficie`). Affichez le pays et la superficie, de la plus grande à la plus petite.

## Indice
Le texte ressemble à « 672 051[1],[2],[N 1] km2(classé 41e) ». `str_extract(TX_INFO, "^[0-9 ]+")` garde les chiffres et les espaces du début ; `str_remove_all(..., " ")` retire les espaces ; `as.numeric()` convertit.

## Code de départ
```r
ENCADRES_PAYS %>%
  filter(TX_CATEGORIE == "Superficie totale") %>%
  mutate(superficie = ...)
```

## Correction
```r
ENCADRES_PAYS %>%
  filter(TX_CATEGORIE == "Superficie totale") %>%
  mutate(superficie = as.numeric(str_remove_all(str_extract(TX_INFO, "^[0-9 ]+"), " "))) %>%
  select(TX_PAGE, superficie) %>%
  arrange(desc(superficie))
```

## Commentaire
Le Danemark en tête, avec 2 210 579 km² : Wikipédia compte le Groenland et les îles Féroé. Une valeur surprenante se vérifie toujours à la source : ici, elle est juste, mais elle ne mesure pas ce qu'on croyait. La Belgique ferme la marche (30 688 km²).
