---
titre: Mise en route
resume: Charger les données, afficher la base, comprendre ce qu'est une ligne et une colonne.
partie: Lire une base de données
---

# La base de données et la question de recherche

Cette section du cours s'appuie sur une base de données `db_nais` mise à jour annuellement par l'INSEE : les naissances en France. Cette base de données recense toutes les naissances, avec des caractéristiques sur celles-ci et sur les parents. Nous travaillerons ici sur le millésime 2021.

Depuis 2005, les parents peuvent choisir le nom de leur enfant : celui du père, celui de la mère, ou les deux. S'ils ne déclarent rien, c'est en général le nom du père qui s'applique. La loi a changé, mais les pratiques ? Dans toute cette partie, nous garderons la même question :

::: centre
Combien de mères transmettent leur nom de famille lors de la naissance de leur enfant ? 

Y a-t-il des facteurs explicatifs à cela ? 
:::

Chaque ligne de `db_nais` est **une naissance** en France en 2021 (source : INSEE, fichier détail de l'état civil). Il y en a un peu plus de 740 000.

Les colonnes que nous utiliserons le plus :

| Colonne | Contenu |
|---|---|
| `DEPNAIS` | Département de naissance (texte : `"59"`, `"75"`, `"02"`…) |
| `DEPDOM` | Département de domicile de la mère |
| `SEXE` | Sexe de l'enfant (1 = garçon, 2 = fille) |
| `AGEMERE`, `AGEPERE` | Âge de la mère, âge du père |
| `MNAIS` | Mois de naissance (texte : `"01"` à `"12"`) |
| `NBENF` | Nombre d'enfants issus de l'accouchement (2 ou plus = naissance multiple) |
| `AMAR` | Année du mariage des parents (`"0000"` si non mariés) |
| `ORIGINOM` | Origine du nom de famille donné à l'enfant |
| `ARECP`, `ARECC` | Année de la reconnaissance par le père, ou conjointe (`"0000"` si aucune n'est enregistrée) |
| `SITUATMR`, `SITUATPR` | Situation professionnelle de la mère, du père |
| `INDNATM` | Nationalité de la mère (1 = française, 2 = étrangère) |

::: piege
**Attention aux guillemets.** Les codes comme `DEPNAIS`, `MNAIS` ou `AMAR` sont du **texte** : on écrit `DEPNAIS == "59"` et non `DEPNAIS == 59`. Les guillemets gardent aussi le zéro initial (`"02"` pour l'Aisne).
:::

# Comprendre la base de données

Avant de charger et de traiter la base de données en R, il est essentiel de comprendre son contenu. Pour cela, il faut aller sur le site web du fournisseur de données (ici l'INSEE) et consulter la description de la base de données ainsi que les métadonnées. Bien souvent, il s'agit d'une description de chaque colonne, ainsi que de la méthodologie utilisée pour la collecte des données.

Voici la description de la base de données, d'après le site web de l'INSEE :

::: note
Le fichier annuel des naissances est le résultat de l'exploitation des bulletins d'état civil envoyés par les mairies ayant enregistré des naissances en France métropolitaine, dans les départements d'outre-mer (y compris Mayotte depuis 2014) et à Saint-Martin, Saint-Barthélemy, Saint-Pierre-et-Miquelon (à partir de 2007).

Toute naissance survenue sur le territoire français fait l'objet d'une déclaration d'état civil. Cette source administrative permet de comptabiliser et d'étudier les naissances selon divers critères socio-démographiques (âge des parents, environnement familial...).

Les dernières données disponibles portent sur l'année 2025.
:::

Pour chaque base de données, on trouve aussi le dictionnaire des variables. Voici la liste des variables (source : https://www.insee.fr/fr/statistiques/6652024)

![Dictionnaire des données](images/bdd_nais_dico.png "Dictionnaire des données"){width=80%}

# Ce que la base compte, et ce qu'elle ne compte pas

Une base de données est faite de choix : quelqu'un a décidé des colonnes, et des réponses possibles dans chaque colonne. Avant de compter, regardons ce que `db_nais` peut dire de notre question.

| La base dit… | La base ne dit pas… |
|---|---|
| quel nom l'enfant a reçu (`ORIGINOM`) | pourquoi ce nom, ni qui l'a décidé |
| si les parents sont mariés (`AMAR`) | s'ils vivent ensemble |
| si une reconnaissance du père est enregistrée (`ARECP`, `ARECC`) | si le père est présent ou non |

::: note
Les colonnes parlent d'une « mère » et d'un « père ». Où sont les enfants qui ont deux mères ? Gardez ce réflexe pour toutes les bases : qui n'entre pas dans les cases ?
:::

::: etape
**Notre question, leçon après leçon :**

1. **Filtrer** : de quels enfants parle-t-on ?
2. **Compter** : combien portent le nom de leur mère ?
3. **Grouper** : que donne le calcul pour chaque origine du nom ?
4. **Trier et pivoter** : où ce nom est-il le plus transmis ?
5. **Créer des variables** : comment coder « la mère transmet son nom » ?
6. **Traduire une phrase** : comment passer d'une question politique à du code ?

Nous nous arrêterons aux chiffres. Les expliquer, c'est l'objet de la partie « Produire une statistique ».
:::

# Charger le tidyverse et la base

Dans RStudio, ces commandes se placent **en haut de chaque script**.

```r norun
install.packages("tidyverse")   # une seule fois sur votre ordinateur
library(tidyverse)              # à chaque ouverture de RStudio

setwd("C:/mon/répertoire/de/travail")   # votre dossier de travail
db_nais <- read_csv2("FD_NAIS_2021.csv")
```

::: usage
- `install.packages()` télécharge un paquet **une seule fois** ; `library()` le charge **à chaque nouvelle session**.
- `setwd()` indique à R le dossier où lire et enregistrer les fichiers. Remplacez le chemin par le vôtre, et les antislashs `\` par des slashs `/`.
- `read_csv2()` lit un fichier dont le séparateur est le **point-virgule** ; `read_csv()` un fichier séparé par des **virgules**.
:::

::: note
**Dans cet atelier, tout est déjà fait** : le tidyverse est chargé et la base `db_nais` est prête. Ces lignes ne sont pas exécutées ici, mais vous devrez les écrire dans vos propres scripts.
:::

# Afficher la base

Taper le nom d'un objet l'affiche. Pour un grand tableau, R n'affiche que les 10 premières lignes et les colonnes qui tiennent dans la largeur.

```r
db_nais
```

L'en-tête `# A tibble: 742,052 × 32` donne la dimension de la table : **742 052 lignes** (naissances) et **32 colonnes** (variables). Sous chaque nom de colonne, son **type** : `<dbl>` pour un nombre, `<chr>` pour du texte.

# head() : les premières lignes

```r
head(db_nais)       # les 6 premières lignes
```

::: usage
`head()` affiche le début d'un objet. On peut choisir le nombre de lignes : `head(db_nais, 3)`.
:::

# print(n = ) : afficher toutes les lignes

Pour toutes les bases de données, si le résultat a beaucoup de lignes dans la console, R n'en affiche que 10. Pour en voir plus : `print(table, n = 50)`.

```r
print(db_nais, n = 50)
```

Dans RStudio, vous pouvez aussi cliquer sur l'objet dans votre environnement, et ainsi le voir apparaître en lecture seule à la place de votre fenêtre de script. Dans cette interface, il est possible de filtrer automatiquement, d'obtenir quelques statistiques descriptives de vos variables, mais aucun calcul n'est possible.

# dim(), nrow(), ncol() : la taille du tableau

```r
dim(db_nais)    # lignes, colonnes
nrow(db_nais)   # nombre de naissances
ncol(db_nais)   # nombre de variables
```

Un ordre de grandeur permet de détecter une importation ratée : environ 740 000 naissances en France par an, c'est cohérent.

# glimpse() : aperçu de toutes les colonnes

```r
glimpse(db_nais)
```

::: usage
`glimpse()` affiche, pour **chaque** colonne, son nom, son type et ses premières valeurs. C'est la première commande à lancer sur une base inconnue.
:::

::: piege
Regardez les types : `DEPNAIS`, `MNAIS`, `AMAR` sont en `<chr>` (texte), alors que `SEXE` ou `AGEMERE` sont en `<dbl>` (nombre). C'est ce qui décide si l'on écrit des guillemets ou non dans les conditions.
:::

# $ : désigner une colonne

```r
db_nais$AGEMERE |> head()   # les 6 premières valeurs de la colonne
```

::: usage
`BDD$COLONNE` extrait **une colonne** du tableau, sous forme de vecteur. On s'en sert pour donner une colonne à une fonction de R base, par exemple `mean(db_nais$AGEMERE)`.
:::

# <- : conserver un résultat

Sans `<-`, le résultat s'affiche puis disparaît. Avec `<-`, on lui donne un nom pour le réutiliser.

```r
BDD_NAIS_NORD <- db_nais |> filter(DEPNAIS == "59")

nrow(BDD_NAIS_NORD)
```

::: piege
Écrire `db_nais <- db_nais |> filter(...)` **écrase** la base d'origine : vous perdez toutes les autres lignes. Pour une sous-base, choisissez un **nouveau nom**.
:::

# |> : le pipe

Le pipe prend le résultat de gauche et l'envoie dans la fonction de droite. Il se lit « **puis** ».

```r
db_nais |>                     # je prends la base des naissances,
  filter(DEPNAIS == "59") |>    # puis je garde le Nord,
  count()                       # puis je compte les lignes
```

::: note
On passe à la ligne après chaque `|>` pour que le code reste lisible : RStudio décale automatiquement la ligne suivante.

Dans du code trouvé en ligne, vous verrez souvent `%>%` : c'est l'ancien pipe, qui fait la même chose dans presque tous les cas.
:::
