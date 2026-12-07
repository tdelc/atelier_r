---
titre: Les sites dynamiques : émuler un navigateur
resume: Quand le code source arrive vide ; read_html_live() pour piloter un vrai navigateur, faire défiler la page, naviguer, cliquer, et s'identifier avec des cookies.
partie: Pour aller plus loin : les sites dynamiques
---

# Quand le code source arrive vide
format: slide

## Statique ou dynamique ?

::: colonnes
**Site statique** (Statbel, Wikipédia)

Le code source contient tout le contenu. Les balises sont les mêmes d'une page à l'autre et dans le temps. `read_html()` suffit.
|||
**Site dynamique** (réseaux sociaux)

La page arrive **vide, ou presque** : le contenu est ajouté ensuite par JavaScript, souvent au fil du défilement (*infinite scroll*).
:::

---

## Les reconnaître

::: incremental
- La page s'affiche avec un **temps de latence**, ou **progressivement** quand on fait défiler ;
- le contenu dépend de l'utilisateur·rice, ou d'une **connexion** ;
- `read_html()` renvoie un code source où l'information cherchée **n'existe pas**.
:::

::: centre
Solution : **émuler un navigateur**, qui exécute le JavaScript comme le vôtre.
:::

::: notes
L'émulation n'est pas pensée pour contourner des protections : un site qui personnalise son contenu ou le réserve à ses membres le fait pour ses utilisateurs. Le cours n'enseigne que l'accès à des contenus auxquels on a droit.
:::

# read_html_live() : un navigateur piloté par R

Depuis 2024, rvest intègre un émulateur de **Chrome** (avec le paquet chromote). Il faut avoir installé Chrome sur l'ordinateur ; inutile d'en faire votre navigateur par défaut.

```r norun
options(chromote.headless = "new")   # nécessaire en 2025 ; sans doute plus à l'avenir

chrome <- read_html_live("https://statbel.fgov.be/fr/nouvelles")
chrome$view()                        # affiche le navigateur émulé
```

`read_html_live()` fait le travail de `read_html()`, mais à travers le navigateur émulé. `$view()` ouvre une fenêtre pour le voir travailler ; si elle reste blanche, acceptez l'affichage en haut à droite de Chrome :

![Le bouton à cliquer pour afficher l'émulateur](images/chrome_devtools.png "Activer l'affichage de l'émulateur dans Chrome")

Les fonctions d'extraction restent **exactement** les mêmes :

```r norun
chrome %>% html_elements("h3") %>% html_text()
```

::: piege
L'émulation est **moins stable** qu'une simple lecture du code source. Ne l'utilisez que si `read_html()` ne suffit pas.
:::

# Un exemple : Bluesky

Le réseau social Bluesky affiche ses publications populaires sans inscription. Avec `read_html()`, le code source arrive avant les publications :

```r norun
page_bluesky <- read_html("https://bsky.app/")
page_bluesky %>% html_elements("div.r-1cvj4g8") %>% html_text2()
#> character(0)
```

Avec le navigateur émulé, et une **pause** pour laisser les publications se charger :

```r norun
page_bluesky <- read_html_live("https://bsky.app/")
Sys.sleep(5)
page_bluesky %>% html_elements("div.r-1cvj4g8") %>% html_text2() %>% head()
```

::: note
Les classes comme `r-1cvj4g8` n'ont aucun sens et **changent souvent** : sur un réseau social, le code de collecte est à revoir régulièrement. Multipliez les pauses et les tests de présence des éléments.
:::

# Faire défiler la page

Bluesky charge de nouvelles publications quand on arrive en bas de la page. `$scroll_by()` fait défiler d'un nombre de pixels ; une boucle descend dix fois :

```r norun
for (k in 1:10) {
  page_bluesky$scroll_by(50000)
  Sys.sleep(2)
}
```

Une fois la page déroulée, mieux vaut **récupérer son code source** et travailler dessus « à froid » : on peut le sauvegarder, et on ne dépend plus de l'émulateur.

```r norun
doc <- page_bluesky$session$DOM$getDocument()
page <- unlist(page_bluesky$session$DOM$getOuterHTML(doc$root$nodeId))
page_bluesky_statique <- read_html(page)
```

# Une fonction pour une publication

La démarche par bloc ne change pas : une fonction extrait chaque information d'une publication, `map_df()` les empile. Les sélecteurs `data-testid` sont plus stables que les classes :

```r norun
extract_post_bluesky <- function(post) {
  url_profil <- post %>% html_element("a") %>% html_attr("href")
  name_profil <- post %>% html_element("a[aria-label='Voir le profil']") %>% html_text()
  text <- post %>% html_element("div[data-testid='postText']") %>% html_text2()
  nb_reply <- post %>% html_element("button[data-testid='replyBtn']") %>% html_text2() %>% as.numeric()
  nb_repost <- post %>% html_element("div[data-testid='repostCount']") %>% html_text2() %>% as.numeric()
  return(tibble(TX_URL = url_profil, TX_NOM = name_profil, TX_TEXTE = text,
                NB_REPONSES = nb_reply, NB_PARTAGES = nb_repost))
}

liste_posts <- page_bluesky %>% html_elements("div.r-1cvj4g8")
table_bluesky <- liste_posts %>% map_df(extract_post_bluesky)
```

::: note
Fonctionnelle en octobre 2025. Un site peut aussi adapter son code au navigateur utilisé : si une balise reste introuvable, affichez tout le code reçu avec `as.character(page_bluesky)` pour comprendre.
:::

# Naviguer et cliquer

Avec l'émulateur, on peut **naviguer** : aller à une autre adresse, ou cliquer sur un élément de la page. Exemple sur Wikipédia : afficher un article au hasard, en passant par le menu principal.

![Deux clics : le menu, puis « Article au hasard »](images/wikipedia_hasard.png "Accéder à un article au hasard en deux clics")

```r norun
wiki <- read_html_live("https://fr.wikipedia.org/wiki/France")

# Aller à une adresse
wiki$session$Page$navigate("https://fr.wikipedia.org/wiki/Belgique")

# Cliquer : le bouton du menu, puis le lien « Article au hasard »
wiki$click("#vector-main-menu-dropdown-checkbox")
wiki$click("#n-randompage a")
Sys.sleep(2)
wiki %>% html_element("span.mw-page-title-main") %>% html_text()
```

::: note
Un seul émulateur à la fois : organisez votre parcours. Collectez d'abord tout ce dont vous avez besoin sur la page principale (par exemple les adresses des pages annexes), puis lisez ces pages, si possible avec `read_html()`.
:::

# S'identifier : les cookies

Beaucoup de sites demandent une **connexion**. Les **cookies** sont les fichiers où votre navigateur garde votre identification. On peut les enregistrer après une connexion manuelle, puis les recharger dans les collectes suivantes. Le site [web-scraping.dev](https://web-scraping.dev) propose des pages d'entraînement :

```r norun
session <- read_html_live("https://web-scraping.dev/login")
session$view()            # connectez-vous à la main, et vérifiez que c'est réussi

# Enregistrer les cookies
cookies <- session$session$Network$getCookies()
saveRDS(cookies, "cookies.rds")

# Plus tard : recharger les cookies, puis revenir sur le site, déjà identifié·e
cookies <- readRDS("cookies.rds")
session$session$Network$setCookies(cookies = cookies$cookies)
session$session$Page$navigate("https://web-scraping.dev/login")
```

::: piege
Il faut bien sûr un **compte valide** : ce cours n'explique aucune autre façon d'accéder à un contenu protégé. Et attention : identifié·e, votre activité est rattachée à votre compte. Une collecte trop intensive peut le faire **suspendre**. Avoir accès à un site n'autorise pas à l'extraire massivement.
:::
