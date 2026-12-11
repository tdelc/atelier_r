---
titre: Wikipédia : extraire un encadré
resume: Localiser l'encadré récapitulatif d'un article, choisir le bon tableau dans une liste, puis le structurer d'un coup avec html_table().
partie: Un deuxième site : Wikipédia
---

# Pourquoi Wikipédia ?

Les fonctions restent les mêmes ; seuls les sélecteurs et la logique d'extraction changent. Un deuxième site permet de voir la démarche **en général**, et non une recette propre à Statbel. Wikipédia s'y prête bien :

- son contenu est **libre** : on peut l'extraire et l'analyser sans difficulté ;
- sa structure est **stable** depuis des années : le code de cette leçon devrait fonctionner longtemps ;
- il contient du texte, des **tableaux**, des images : tous les cas de figure.

Notre première cible : l'article sur la **France**.

```r
page_france <- read_html("https://fr.wikipedia.org/wiki/France")
```

# L'objectif : l'encadré « Administration »

En haut à droite de la plupart des articles, un **encadré** résume les informations essentielles :

![L'encadré « Administration » de l'article France](images/wikipedia_encadre.jpg "L'encadré de l'article France (capture de février 2023)")

Le tableau visé, une ligne par information :

| TX_ENCADRE | TX_CATEGORIE | TX_INFO |
|---|---|---|
| Administration | Forme de l'État | République unitaire à régime semi-présidentiel |
| Administration | Président de la République | Emmanuel Macron |
| Administration | … | … |

::: note
Pour la seule France, le remplir à la main irait plus vite. Mais le but est d'écrire un code qui extraira ensuite **tous les encadrés** de **nombreux pays** : gardons ces deux objectifs en tête dès maintenant.
:::

# Les titres d'encadrés : caption

Dans le code source, le titre « Administration » est dans une balise `<caption>`, le titre d'un tableau HTML :

![Le code source de l'encadré](images/wikipedia_code_caption.jpg "Le titre de l'encadré est dans une balise caption, au début d'une balise table")

```r
page_france %>% html_elements("caption") %>% html_text()
```

**Lecture :** onze titres de tableaux. Les sept premiers (après un titre vide) sont ceux de l'encadré : Administration, Géographie, Histoire, Démographie, Économie, Développement, Divers. Les trois derniers viennent de tableaux ailleurs dans l'article (les aires urbaines, le gouvernement). Il faut **préciser** la recherche.

# Remonter à la balise qui englobe l'encadré

Au-dessus des tableaux, une balise `<div class="infobox_v3 noarchive">` contient tout l'encadré, et seulement lui :

![La balise qui englobe l'encadré](images/wikipedia_code_infobox.jpg "Une balise div de classe infobox_v3 contient l'encadré ; chaque partie est une balise table")

Cette balise a **deux classes** ; on en indique une, celle qui a le plus de chances de se retrouver sur les autres articles :

```r
page_france %>% html_elements("div.infobox_v3")
```

Puis on descend vers les tableaux qu'elle contient :

```r
liste_encadres <- page_france %>% html_elements("div.infobox_v3 table")
liste_encadres
```

**Lecture :** neuf tableaux. Le code ne dit pas lequel est lequel : il faut regarder.

# Regarder les éléments de la liste

```r
liste_encadres[[1]]
liste_encadres[[2]]
liste_encadres[[3]]
```

**Lecture :** le premier tableau n'a pas de `<caption>` (c'est le drapeau et les armoiries), le deuxième a une `<caption>` vide (la devise, l'hymne…), le troisième est l'encadré « Administration ».

```r
encadre_administration <- liste_encadres[[3]]
```

# html_text() ne suffit pas

```r
encadre_administration %>% html_text()
```

**Lecture :** tout le texte, collé en une seule chaîne. Aussi inutilisable que le texte brut de la page : sans structure, pas de données.

# html_table() : le tableau d'un coup

L'encadré est un tableau HTML : des lignes `<tr>`, avec une colonne de gauche `<th>` et une colonne de droite `<td>`. `html_table()` le transforme directement en tableau R :

```r
encadre_administration %>% html_table()
```

On renomme les deux colonnes avec `rename(nouveau = ancien)` :

```r
table_administration <- encadre_administration %>%
  html_table() %>%
  rename(TX_CATEGORIE = X1, TX_INFO = X2)

table_administration
```

::: piege
Regardez la ligne « Chambre hauteChambre basse » : sur Wikipédia, les deux termes sont séparés par un simple retour à la ligne, qui disparaît ici. Une extraction réussie n'est pas une extraction propre : il reste du **nettoyage**.
:::

# Le titre de l'encadré, et l'heure de l'extraction

Plutôt que d'écrire « Administration » à la main, on l'**extrait** : le même code servira pour les autres encadrés. Un seul titre est attendu, d'où `html_element()` sans *s* :

```r
titre_encadre <- encadre_administration %>% html_element("caption") %>% html_text()
titre_encadre
```

`mutate()` ajoute ce titre, et l'**horodatage** de l'extraction avec `now()` : une métadonnée indispensable pour comparer des extractions faites à des moments différents.

```r
table_administration <- table_administration %>%
  mutate(TX_ENCADRE = titre_encadre,
         TX_TIMESTAMP = now())

table_administration
```

**Lecture :** neuf lignes, quatre colonnes : l'encadré est structuré. Seules l'adresse de la page et la position de l'encadré (`[[3]]`) ont été données à la main ; tout le reste est automatique.
