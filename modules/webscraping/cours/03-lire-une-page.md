---
titre: Lire une page et son code source
resume: read_html() pour lire une page, les balises HTML, l'inspecteur du navigateur, puis html_element() et html_elements() avec les sélecteurs CSS et XPath.
partie: 1. Une page statique : Statbel
---

# L'objectif : les actualités de Statbel

Pour toute cette partie, nous scrapons la page des **actualités** (« Nouvelles ») de Statbel, l'office belge de statistique. Voici à quoi elle ressemblait en mai 2024 :

![La page des actualités de Statbel](images/statbel_page.jpg "Page des actualités de Statbel (capture du 31 mai 2024)")

Pour chaque actualité, on peut collecter le **titre**, le **thème**, la **date** de publication et le **résumé** ; puis, en suivant le lien, le **texte complet** de l'article. Le tableau visé, une ligne par actualité :

| TX_TITRE | TX_DATE | TX_CATEGORIE | TX_RESUME | TX_TEXTE |
|---|---|---|---|---|
| Volume des ventes en hausse de 6,3% dans le commerce de détail - octobre 2026 | 4 décembre 2026 | Indicateurs conjoncturels | Par rapport à septembre 2026… | … |
| Hausse de 1,6% des marchandises débarquées dans les ports belges | … | Mobilité | … | … |

# read_html() : lire une page

`read_html()` reçoit une adresse et renvoie le **code source** de la page :

```r
read_html("https://statbel.fgov.be/fr/nouvelles")
```

R affiche le résultat, puis l'oublie. Pour le réutiliser, on le **garde dans un objet** avec la flèche `<-` :

```r
page_actualites <- read_html("https://statbel.fgov.be/fr/nouvelles")
```

::: note
L'objet `page_actualites` contient tout le code source de la page. C'est dans ce code que nous allons chercher l'information : il faut donc comprendre comment il est construit.
:::

# Le code source : des balises

Le code source est ce que votre navigateur reçoit pour construire la page. Il est écrit en **HTML**, avec des **balises** : des mots entre chevrons, qui s'ouvrent (`<p>`) et se ferment (`</p>`). Toute la page est entre `<html>` et `</html>`.

| Balise | Rôle |
|---|---|
| `<h1>`, `<h2>`, `<h3>`… | les titres, du plus important au moins important |
| `<p>` | un paragraphe |
| `<a href="…">` | un lien ; l'attribut `href` contient l'adresse de destination |
| `<div>`, `<span>` | des blocs et des morceaux de texte, qui structurent la page |
| `<table>`, `<tr>`, `<th>`, `<td>` | un tableau, ses lignes, ses en-têtes, ses cellules |

::: usage
Pas besoin de savoir créer un site web. Ce qui compte : les balises **se répètent** d'une page à l'autre d'un même site. Une fois la structure comprise, on peut demander au programme d'aller chercher un élément précis, sur toutes les pages.
:::

# Explorer le code source : « Inspecter »

Dans Chrome, Firefox ou Edge : **clic droit** sur l'élément qui vous intéresse, puis **Inspecter**. La console de développement s'ouvre et montre le code de cet élément. En passant la souris sur le code, la partie correspondante de la page s'allume.

![Le code source du titre d'une actualité](images/statbel_code_source.jpg "Le code source de Statbel : le titre de la première actualité est dans une balise h3")

**Lecture :** le titre de l'actualité est dans une balise `<h3 class="field-content">`, elle-même dans un `<div class="views-field views-field-title">`, et contient un lien `<a href="…">` vers l'article.

# html_element() et html_elements()

`html_element()` renvoie le **premier** élément qui correspond au sélecteur ; `html_elements()`, avec un **s**, les renvoie **tous**. Le sélecteur s'écrit en **CSS** (le plus simple) ou en **XPath** :

```r
page_actualites |> html_element("h3")               # CSS : la première balise h3
page_actualites |> html_element(xpath = "//h3")     # XPath : « // » = n'importe où dans la page
```

```r
page_actualites |> html_elements("h3")
```

**Lecture :** dix balises `<h3>`, autant que d'actualités sur la page : bon signe.

::: usage
`|>` (le « pipe ») passe le résultat de gauche à la fonction de droite : il se lit « puis ». Dans RStudio, **Ctrl + Maj + M** l'écrit pour vous. Le pipe du package tidyverse, `%>%`, fait la même chose.
:::

# Une requête trop large

```r
page_actualites |> html_elements("div")
```

**Lecture :** 162 balises `<div>`. Inexploitable : une requête trop large ramène tout et n'importe quoi. Il faut **préciser** la balise visée avec ses attributs.

# Préciser : la classe, l'identifiant, un attribut

Deux attributs sont classiques : `id`, un identifiant **unique** dans la page, et `class`, la classe (qui sert à la mise en forme, et se répète).

| Cible | CSS | XPath |
|---|---|---|
| un `div` d'identifiant `ID` | `"div#ID"` | `"//div[@id='ID']"` |
| un `div` de classe `classe` | `"div.classe"` | `"//div[@class='classe']"` |
| un `div` avec un attribut quelconque | `"div[attribut='valeur']"` | `"//div[@attribut='valeur']"` |

Les titres des actualités, en CSS puis en XPath :

```r
page_actualites |> html_elements("h3.field-content")
page_actualites |> html_elements(xpath = "//h3[@class = 'field-content']")
```

::: piege
Une balise peut avoir **plusieurs classes**, séparées par un espace : `class="views-field views-field-title"`. En CSS, on n'en indique **qu'une** (`div.views-field-title`). En XPath, `@class` doit contenir **toutes** les classes, sauf avec `contains()` :

```r
page_actualites |> html_elements(xpath = "//div[contains(@class, 'views-field-title')]")
```
:::

# Descendre dans l'arborescence

Le HTML est un **arbre** : chaque balise est contenue dans une autre. On peut partir d'une balise facile à localiser pour descendre vers celle qu'on veut. En CSS, un **espace** signifie « contenu dans » :

```r
page_actualites |> html_elements("div.views-field-title h3")                        # CSS
page_actualites |> html_elements(xpath = "//div[contains(@class,'views-field-title')]/h3")   # XPath
```

::: note
Il y a toujours **plusieurs chemins** vers un même élément. Privilégiez le plus **simple** et le plus **stable** : un code qui repose sur une classe explicite (`views-field-title`) survivra mieux aux mises à jour du site qu'un chemin à rallonge. Pour vous entraîner aux sélecteurs CSS, de façon ludique : [flukeout.github.io](https://flukeout.github.io/).
:::
