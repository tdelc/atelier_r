---
titre: Extraire du texte et des liens
resume: html_text() pour le texte affiché, html_attr() pour les liens ; trouver soi-même le thème, le résumé, la date et l'adresse de l'article.
partie: 1. Une page statique : Statbel
---

# html_text() : le texte affiché

Une balise extraite contient tout ce qui se trouve entre son ouverture et sa fermeture. Pour n'en garder que le **texte visible** sur le site, on enchaîne avec `html_text()` :

```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")

page_actualites |> html_element("h3") |> html_text()
```

Et les dix titres, avec `html_elements()` :

```r
page_actualites |>
  html_elements("h3") |>
  html_text()
```

::: usage
On passe à la ligne après chaque `|>` : le code se lit de haut en bas, une étape par ligne.
:::

# Le code source invisible à l'écran

`html_text()` donne ce qui est **affiché**, pas ce qui est **dans** la balise. Or, pour un lien `<a>`, l'information la plus utile est invisible : l'adresse de destination, dans l'attribut `href`. 

![Le code source du titre d'une actualité](images/statbel_code_source.jpg "Le code source de Statbel : l'url est dans un attribut de la balise a")

# html_attr() : le contenu d'un attribut

Pour extraire un attribut d'une balise, on utilise `html_attr()` :

```r
page_actualites |> html_elements("a") |> html_attr("href") |> head()
```

**Lecture :** des liens internes (`#page`, `/fr`), un lien externe (`https://www.belgium.be/fr`), puis les liens vers les articles, chacun deux fois (l'image et le titre mènent au même article).

::: note
Extraire les liens d'une page pour aller lire les pages suivantes s'appelle le **spidering** : le programme voyage de lien en lien, comme une araignée sur sa toile.
:::

# À vous : le thème, le résumé, la date, le lien

Ouvrez la page des actualités dans votre navigateur, **inspectez** une actualité, et trouvez les sélecteurs qui donnent :

1. le **thème** de l'actualité (« Indicateurs conjoncturels ») ;
2. le **résumé** ;
3. la **date** de publication ;
4. l'**adresse** de l'article complet.

Le point de départ, à compléter dans **Découverte** :

```r
# Le thème : remplacez « h3 » par le bon sélecteur
page_actualites |> html_element("h3") |> html_text()
```

::: note
La page copiée dans l'atelier est celle du 7 décembre 2026. Si vous l'inspectez en direct, les actualités auront changé, mais la structure, elle, sera probablement la même.
:::

# La solution

```r
# Le thème
page_actualites |> html_element("div.views-field-field-theme") |> html_text()

# Le résumé
page_actualites |> html_element("div.views-field-body") |> html_text()

# La date de publication
page_actualites |> html_element("div.field-content time") |> html_text()

# L'adresse de l'article
page_actualites |> html_element("h3 a") |> html_attr("href")
```

**Lecture :** la première actualité, « Indicateurs conjoncturels », publiée le 4 décembre 2026. Le résumé commence par des espaces : on les retirera au moment de construire le tableau.

::: usage
`html_text2()` est une variante qui imite l'affichage du navigateur : elle retire les espaces superflus et respecte les retours à la ligne. Pratique pour du texte long.
:::
