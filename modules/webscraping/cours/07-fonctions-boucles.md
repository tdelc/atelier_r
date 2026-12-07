---
titre: Une fonction, puis une boucle
resume: Écrire la fonction actu_to_table(), qui transforme une actualité en ligne de tableau ; l'appliquer aux dix actualités avec une boucle for, puis avec map_df().
partie: Une page statique : Statbel
---

# Une fonction : actu_to_table()

Pour passer de une à dix actualités, seule une ligne change : `actu <- liste_actu[[1]]`. On range donc tout le reste dans une **fonction**, qui reçoit une actualité et renvoie une ligne de tableau :

```r
actu_to_table <- function(actu) {

  # Les informations de l'actualité
  titre <- actu %>% html_element("h3") %>% html_text()
  date <- actu %>% html_element("time") %>% html_text()
  categorie <- actu %>% html_element("div.views-field-field-theme") %>% html_text()
  resume <- actu %>% html_element("div.views-field-body") %>% html_text()

  # L'adresse de l'article, puis son texte
  url_article <- actu %>% html_element("h3 a") %>% html_attr("href")
  page_article <- read_html(url_article)
  Sys.sleep(2)
  texte_article <- page_article %>% html_element("div.field--name-body") %>% html_text()

  return(tibble(TX_TITRE = titre,
                TX_DATE = date,
                TX_CATEGORIE = categorie,
                TX_RESUME = resume,
                TX_TEXTE = texte_article))
}
```

On la teste sur la troisième actualité :

```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")
liste_actu <- page_actualites %>% html_elements("div.view-news-list div.views-row")

actu_to_table(liste_actu[[3]])
```

::: note
Les objets créés **dans** une fonction (`titre`, `date`…) disparaissent à la fin de la fonction : seul ce que renvoie `return()` est conservé.
:::

# Sys.sleep() : ménager le site

La fonction lit une page à chaque appel. Sur un vrai site, des dizaines de requêtes en quelques secondes peuvent le ralentir, et vous faire **bloquer** par ses administrateurs. `Sys.sleep(2)` met le programme en pause deux secondes après chaque lecture : le rythme ressemble davantage à celui d'un humain.

::: note
Dans l'atelier, `Sys.sleep()` ne fait pas attendre : les pages sont des copies, et aucun serveur n'est sollicité. Mais gardez-la dans vos scripts.
:::

# La boucle for

Une boucle `for` répète un bloc de code pour chaque valeur d'un vecteur. Ici, `i` prend les valeurs de 1 à 10 :

```r
for (i in 1:10) {
  print(sqrt(i))
}
```

::: piege
Dans une boucle, les résultats ne s'affichent **pas** d'eux-mêmes : il faut `print()`. C'est aussi le moyen de suivre l'avancement d'une longue collecte.
:::

On peut maintenant remplir le tableau avec les dix actualités :

```r
tableau_actu <- tibble(TX_TITRE = character(), TX_DATE = character(),
                       TX_CATEGORIE = character(), TX_RESUME = character(),
                       TX_TEXTE = character())

for (i in 1:10) {
  print(i)    # l'avancement
  tableau_actu <- tableau_actu %>% add_row(actu_to_table(liste_actu[[i]]))
}

tableau_actu
```

# map() et map_df() : appliquer une fonction à chaque élément

`map()`, du paquet purrr (dans le tidyverse), applique une fonction à chaque élément d'un vecteur ou d'une liste, et renvoie une **liste** :

```r
1:5 %>% map(sqrt)
```

`unlist()` transforme cette liste en vecteur :

```r
1:5 %>% map(sqrt) %>% unlist()
```

`map_df()` va plus loin : chaque résultat est une ligne de tableau, et elle **empile** les lignes. Toute la boucle précédente tient en une ligne :

```r
tableau_actu <- liste_actu %>% map_df(actu_to_table)
tableau_actu
```

**Lecture :** dix lignes, cinq colonnes : les dix actualités de la première page.

# Exporter le tableau

Le tableau s'exporte en CSV pour un tableur. `write_csv2()` utilise le point-virgule comme séparateur, le format lisible par un Excel européen :

```r norun
write_csv2(tableau_actu, file = "C:/chemin/vers/vos/données/actualites.csv")
```

::: piege
Dans un chemin de fichier, écrivez des barres obliques `/`, pas les barres inverses `\` de Windows. Dans l'atelier, l'écriture de fichiers n'est pas permise : ce code n'est pas exécuté ici.
:::
