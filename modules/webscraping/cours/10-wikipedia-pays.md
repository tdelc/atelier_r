---
titre: Wikipédia : tous les encadrés, plusieurs pays
resume: Une fonction par encadré, une fonction par page, puis map_df() sur une liste de pays ; vérifier la collecte avec un tableau de synthèse.
partie: Un deuxième site : Wikipédia
---

# Une fonction par encadré : encadre_to_table()

Pour un autre encadré, seule la position dans la liste change. On range donc les étapes de la leçon précédente dans une fonction :

```r
encadre_to_table <- function(encadre) {
  titre_encadre <- encadre %>% html_element("caption") %>% html_text()
  table_encadre <- html_table(encadre) %>%
    rename(TX_CATEGORIE = X1, TX_INFO = X2) %>%
    mutate(TX_ENCADRE = titre_encadre, TX_TIMESTAMP = now())
  return(table_encadre)
}

page_france <- read_html("https://fr.wikipedia.org/wiki/France")
liste_encadres <- page_france %>% html_elements("div.infobox_v3 table")

encadre_to_table(liste_encadres[[4]])
```

**Lecture :** l'encadré « Géographie » : les plus grandes villes, la superficie, le fuseau horaire.

::: usage
Une fonction **sépare** les sélecteurs (dans la fonction) de la navigation (les boucles). Le jour où Wikipédia modifie son code source, vous ne corrigerez que la fonction, au lieu de chercher dans tout votre script. Donnez aux objets de vos fonctions des noms simples et explicites : vous les relirez dans six mois.
:::

# Tous les encadrés d'un coup

`map_df()` applique la fonction à chaque tableau de la liste et empile les résultats :

```r
liste_encadres %>% map_df(encadre_to_table)
```

**Lecture :** une soixantaine de lignes pour toute la France. Les premières, sans titre d'encadré (`NA`, puis un titre vide), sont le drapeau, la devise et l'hymne.

# Le nom du pays

Pour collecter plusieurs pays, il faut une colonne avec le **nom du pays**, sinon on ne saura plus d'où vient chaque ligne. Deux balises le donnent :

```r
page_france %>% html_element("div.infobox_v3 div.entete") %>% html_text()
page_france %>% html_element("span.mw-page-title-main") %>% html_text()
```

**Lecture :** « République française » dans l'en-tête de l'encadré, « France » dans le titre de l'article. On garde le second, plus simple : face à deux solutions, choisissez l'information la plus pertinente et la plus simple à extraire.

# Une fonction par page : url_to_encadres()

```r
url_to_encadres <- function(url) {
  page <- read_html(url)
  Sys.sleep(1)
  nom_pays <- page %>% html_element("span.mw-page-title-main") %>% html_text()
  liste_encadres <- page %>% html_elements("div.infobox_v3 > table")
  table_encadres <- liste_encadres %>%
    map_df(encadre_to_table) %>%
    mutate(TX_PAGE = nom_pays)
  return(table_encadres)
}

url_to_encadres("https://fr.wikipedia.org/wiki/Belgique")
```

::: note
`div.infobox_v3 > table` : le `>` demande les tableaux **directement** dans le `div`, pas ceux qui seraient imbriqués plus bas. Une précaution, ici, qui évite de ramasser un tableau dans un tableau.
:::

# Plusieurs pays

On construit les adresses à partir des noms de pays (choisis en un mot, sans accent, pour que l'adresse soit simple à fabriquer) :

```r
vecteur_nom_pays <- c("France", "Belgique", "Allemagne", "Espagne", "Italie", "Danemark")
vecteur_url_pays <- paste("https://fr.wikipedia.org/wiki/", vecteur_nom_pays, sep = "")
vecteur_url_pays
```

Puis une seule ligne collecte tout :

```r
table_encadres <- vecteur_url_pays %>% map_df(url_to_encadres)
table_encadres
```

# Vérifier la collecte

Plus de 300 lignes : impossible de tout relire. Un **tableau de synthèse** compte les lignes par pays et par encadré :

```r
table_encadres %>%
  count(TX_PAGE, TX_ENCADRE) %>%
  pivot_wider(names_from = TX_PAGE, values_from = n)
```

**Lecture :** les mêmes encadrés pour les six pays, avec à peu près le même nombre de lignes. Wikipédia structure ses articles de la même façon d'un pays à l'autre : c'est ce qui rend la collecte automatique possible. L'encadré « Histoire », plus ou moins détaillé selon le pays, varie davantage.

::: note
Ce code n'est pas propre aux pays : il extrait l'encadré de **n'importe quel** article de Wikipédia qui en a un (une ville, une entreprise, une personnalité). Seuls les titres d'encadrés changeront.
:::

# Nettoyer : un premier pas

Le tableau `ENCADRES_PAYS` du module contient ce résultat, déjà rangé. Les informations restent du **texte brut**, notes de bas de page comprises :

```r
ENCADRES_PAYS %>%
  filter(TX_CATEGORIE == "Capitale") %>%
  select(TX_PAGE, TX_INFO)
```

**Lecture :** le nom de la capitale est collé à ses coordonnées géographiques (« Paris48° 52′ N… »). `str_extract()` garde le début du texte, jusqu'au premier chiffre :

```r
ENCADRES_PAYS %>%
  filter(TX_CATEGORIE == "Capitale") %>%
  mutate(capitale = str_extract(TX_INFO, "^[^0-9]+")) %>%
  select(TX_PAGE, capitale)
```

::: usage
`"^[^0-9]+"` est une **expression régulière** : « depuis le début (`^`), un ou plusieurs (`+`) caractères qui ne sont pas des chiffres (`[^0-9]`) ». Le nettoyage du texte collecté fait partie du travail : prévoyez-le.
:::
