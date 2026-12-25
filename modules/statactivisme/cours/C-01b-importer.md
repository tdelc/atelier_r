---
titre: Importer des données
resume: Reconnaître le format d'un fichier, choisir la bonne fonction, régler les options et vérifier le résultat.
partie: Lire une statistique
---

# Connaître son fichier avant de l'importer

Avant de vouloir importer un fichier, ouvrez-le avec un éditeur de texte (ou avec Excel, seulement s'il est au format `.xlsx`), puis analysez-le.

::: etape
1. Quel est le **format** du fichier ? Regardez son extension : `.csv`, `.txt`, `.xlsx`, `.parquet`…
2. Y a-t-il une ligne pour indiquer le **nom des colonnes** ?
3. Qu'est-ce qui **sépare** chaque valeur dans le tableau ? (`;`, `,`, `|`, une tabulation…)
4. Est-ce que les données commencent dès la **première ligne** du fichier, ou y a-t-il un titre, une source, des lignes vides ?
5. Comment sont écrits les **nombres** ? (`12,5` ou `12.5`, `1.200` ou `1 200`)
6. Est-ce que le fichier a des **caractères spéciaux** ? (accents, symbole monétaire…)
7. Comment sont notées les **valeurs manquantes** ? (case vide, `NA`, `s` pour « secret statistique », `:`…)
:::

Chacune de ces particularités implique une option à indiquer lors de l'import des données.

::: piege
N'ouvrez pas un `.csv` en double-cliquant dessus : Excel l'interprète à sa façon (`02` devient `2`, certains codes deviennent des dates) et, si vous enregistrez, le fichier d'origine est abîmé. Utilisez le Bloc-notes, Notepad++, ou RStudio (clic sur le fichier, puis *View File*).
:::

# Les formats de fichiers et leurs fonctions

L'extension du fichier indique la famille, et donc la fonction à utiliser.

| Format | Où le rencontre-t-on ? | Fonction | Paquet |
|---|---|---|---|
| `.csv`, séparé par `;` | INSEE, administrations françaises et belges | `read_csv2()` | readr |
| `.csv`, séparé par `,` | sources internationales et anglophones | `read_csv()` | readr |
| `.txt`, `.tsv`, séparé par une tabulation | Statbel, Eurostat | `read_tsv()` | readr |
| `.txt`, `.csv`, autre séparateur (`\|`…) | Statbel | `read_delim()` | readr |
| `.xlsx`, `.xls` | partout | `read_excel()` | readxl |
| `.ods` (LibreOffice) | associations, administrations | `read_ods()` | readODS |
| `.parquet` | INSEE, data.gouv.fr, gros fichiers | `read_parquet()` | arrow |
| `.rds` | échanges entre personnes qui utilisent R | `readRDS()` | R de base |
| `.sav` (SPSS), `.dta` (Stata), `.sas7bdat` (SAS) | enquêtes universitaires et internationales | `read_sav()`, `read_dta()`, `read_sas()` | haven |
| `.json` | sites web et API | `fromJSON()` | jsonlite |

`readr` est chargé avec le tidyverse. Les autres paquets s'installent une fois, puis se chargent en haut du script.

```r norun
install.packages(c("readxl", "readODS", "arrow", "haven", "jsonlite"))   # une seule fois

library(tidyverse)   # contient readr
library(readxl)      # pour les fichiers Excel
```

::: note
Le choix du format est parfois possible. Quand un site propose le même tableau en Excel, en CSV et en Parquet, prenez le **Parquet** ou le **CSV** : ils contiennent un seul tableau, sans titre ni mise en page.

Un tableau dans un **PDF** n'est pas un fichier de données. Cherchez d'abord si le tableau existe ailleurs, ou demandez-le à l'institut.
:::

# Les fichiers d'exemple

Les fonctions d'import lisent des fichiers sur votre ordinateur. Dans l'atelier, elles sont **désactivées** : les codes de cette leçon sont donc à lancer dans **RStudio**. Les résultats affichés sont ceux que vous devez obtenir.

Nous utiliserons les chiffres de population des communes belges au 1er janvier 2026 (source : Statbel), rangés dans des fichiers de formats différents. Ce code les télécharge dans un dossier `donnees` :

```r norun
adresse <- "https://raw.githubusercontent.com/tdelc/atelier_r/dev/modules/communes_py/fichiers/"

dir.create("donnees")

for (f in c("donnees/population_bruxelles_2026.csv",
            "donnees/population_wallonie_2026.txt",
            "donnees/population_flandre_2026.xlsx",
            "donnees/population_provinces_2026.xlsx",
            "donnees/population_2026.txt",
            "donnees/communes_2026.parquet",
            "referentiels/nuts_lau_2027.txt")) {
  download.file(paste0(adresse, f), file.path("donnees", basename(f)), mode = "wb")
}

list.files("donnees")   # les 7 fichiers doivent être là
```

::: piege
Sous Windows, gardez toujours `mode = "wb"` dans `download.file()`. Sans lui, un fichier Excel, Parquet ou zip peut être corrompu au téléchargement.
:::

# Dire à R où se trouve le fichier

`"donnees/population_2026.txt"` est un **chemin** : dans le dossier `donnees`, le fichier `population_2026.txt`. R le cherche à partir du **dossier de travail**.

```r norun
getwd()                # quel est mon dossier de travail ?
list.files("donnees")  # quels fichiers R voit-il dans ce dossier ?
```

::: usage
Le plus simple est de créer un **projet RStudio** (*File > New Project*) et d'y ranger vos données. Le dossier de travail est alors toujours celui du projet : plus besoin de `setwd()`, et le script fonctionne aussi sur l'ordinateur d'une autre personne.
:::

::: piege
**`'…' does not exist in current working directory`** (ou **`path does not exist`** avec un fichier Excel) : R ne trouve pas le fichier. Trois causes fréquentes :

- le dossier de travail n'est pas le bon (vérifiez avec `getwd()`) ;
- le nom est mal écrit, ou Windows masque l'extension (`population.csv.txt`) ;
- le chemin contient des `\` : écrivez `"C:/Documents/fichier.csv"`, avec des `/`.
:::

# Un fichier CSV : read_csv2() ou read_csv()

Un CSV est un simple fichier texte : une ligne par observation, et un séparateur entre les valeurs. Voici le début de `population_bruxelles_2026.csv`, ouvert dans un éditeur de texte :

```
code_ins;commune;annee;sexe;population
21001;Anderlecht;2026;H;64783
21001;Anderlecht;2026;F;64817
```

Le séparateur est un point-virgule, on utilise donc `read_csv2()`.

```r norun
pop_bxl <- read_csv2("donnees/population_bruxelles_2026.csv")
pop_bxl
```

```
# A tibble: 38 × 5
  code_ins commune    annee sexe  population
     <dbl> <chr>      <dbl> <chr>      <dbl>
1    21001 Anderlecht  2026 H          64783
2    21001 Anderlecht  2026 F          64817
3    21002 Auderghem   2026 H          16972
…
```

::: usage
| Fonction | Séparateur | Décimale |
|---|---|---|
| `read_csv2()` | point-virgule `;` | virgule `12,5` |
| `read_csv()` | virgule `,` | point `12.5` |
| `read_tsv()` | tabulation | point `12.5` |
| `read_delim(delim = "…")` | celui que vous indiquez | point, modifiable |

Ces fonctions ont les mêmes options. Évitez `read.csv()` et `read.csv2()` (avec un point), les versions de R de base : plus lentes, et elles modifient certains noms de colonnes.
:::

# Se tromper de séparateur

Avec `read_csv()` sur le même fichier, il n'y a **pas d'erreur**… mais le résultat est inutilisable :

```r norun
read_csv("donnees/population_bruxelles_2026.csv")
```

```
# A tibble: 38 × 1
  `code_ins;commune;annee;sexe;population`
  <chr>
1 21001;Anderlecht;2026;H;64783
2 21001;Anderlecht;2026;F;64817
…
```

Une seule colonne, qui contient tout : c'est le symptôme d'un mauvais séparateur.

::: piege
Plus discret : un fichier séparé par `;` mais avec des décimales à **point** (`12.5`). `read_csv2()` prend le point pour un séparateur de milliers, et `12.5` devient **125**, sans avertissement. Précisez alors tout vous-même :

```
read_delim("fichier.csv", delim = ";", locale = locale(decimal_mark = "."))
```
:::

# Les options d'import

Chaque particularité repérée dans le fichier a son option. Elles sont communes à `read_csv()`, `read_csv2()`, `read_tsv()` et `read_delim()`.

| Particularité du fichier | Option | Exemple |
|---|---|---|
| Un titre ou une source avant le tableau | `skip` | `skip = 3` |
| Pas de noms de colonnes, ou noms à remplacer | `col_names` | `col_names = c("code", "total")` |
| Un code à garder en texte | `col_types` | `col_types = cols(code = col_character())` |
| Des valeurs manquantes notées autrement | `na` | `na = c("", "NA", "s", ":")` |
| Décimales et milliers | `locale` | `locale = locale(decimal_mark = ",", grouping_mark = ".")` |
| Accents illisibles | `locale` | `locale = locale(encoding = "windows-1252")` |
| Des lignes de commentaire | `comment` | `comment = "#"` |
| Très gros fichier : un essai sur 100 lignes | `n_max` | `n_max = 100` |

::: piege
Avec `col_names = c(…)`, vous donnez les noms vous-même : la ligne d'en-têtes du fichier doit alors être **sautée** avec `skip`, sinon elle devient une ligne de données.
:::

# Un cas réel : le fichier de Statbel

`read_lines()` affiche les premières lignes du fichier telles quelles, sans chercher à en faire un tableau. `\t` représente une tabulation.

```r norun
read_lines("donnees/population_2026.txt", n_max = 5)
```

```
[1] " Code INS\tLieu de Résidence\tHommes\tFemmes\tTotal"
[2] "\t\t\t\t"
[3] "\t\t\t\t"
[4] "01000\tBelgique\t5.851.157\t6.016.477\t11.867.634"
[5] "02000\tRégion flamande\t3.416.582\t3.481.768\t6.898.350"
```

Le séparateur est une tabulation, les données commencent à la quatrième ligne, et un point sépare les milliers. Sans précaution, `read_tsv()` lit `Hommes`, `Femmes` et `Total` comme du **texte** (`<chr>`), et aucun calcul n'est possible. Avec les options :

```r norun
pop <- read_tsv(
  "donnees/population_2026.txt",
  skip = 3,                                                        # en-têtes et lignes vides
  col_names = c("code_ins", "lieu", "hommes", "femmes", "total"),  # des noms simples
  col_types = "ccnnn",                                             # 2 textes, 3 nombres
  locale = locale(decimal_mark = ",", grouping_mark = ".")         # 5.851.157
)
pop
```

```
# A tibble: 622 × 5
  code_ins lieu                          hommes  femmes    total
  <chr>    <chr>                          <dbl>   <dbl>    <dbl>
1 01000    Belgique                     5851157 6016477 11867634
2 02000    Région flamande              3416582 3481768  6898350
3 03000    Région wallonne              1819567 1893883  3713450
…
```

::: usage
`col_types` accepte une version courte, une lettre par colonne : `c` texte, `d` nombre, `n` nombre avec séparateur de milliers, `D` date, `l` vrai/faux, `_` ignorer la colonne, `?` laisser R deviner.
:::

::: note
Ce fichier mélange le pays, les régions, les provinces, les arrondissements et les communes. Faire la somme de la colonne `total` compterait chaque personne plusieurs fois. Importer correctement ne dispense pas de se demander **ce qu'est une ligne**.
:::

# Les codes : du texte, pas des nombres

R devine le type de chaque colonne d'après ses valeurs. Un code postal, un code INSEE ou INS, un numéro de téléphone ressemblent à des nombres, mais on ne calcule pas avec.

```r norun
pop_bxl <- read_csv2(
  "donnees/population_bruxelles_2026.csv",
  col_types = cols(code_ins = col_character())   # les autres colonnes sont devinées
)
```

::: piege
`readr` garde en texte les codes qui commencent par un zéro (`02` pour l'Aisne), mais pas les autres : dans un fichier `code_ins` sera du texte, dans l'autre un nombre. Vous ne pourrez alors plus empiler ou joindre les deux tables. **Imposez le type texte à tous les codes.**
:::

# Les accents illisibles : l'encodage

L'encodage est la façon dont les caractères sont enregistrés. R attend de l'**UTF-8**, le standard actuel. Les fichiers produits par d'anciens logiciels sous Windows sont souvent en **Windows-1252** : on obtient alors `Br\xfcssel` ou `R�gion` au lieu de `Brüssel` et `Région`.

```r norun
guess_encoding("donnees/nuts_lau_2027.txt")   # R propose des encodages probables

nuts <- read_delim("donnees/nuts_lau_2027.txt",
                   delim = "|",
                   locale = locale(encoding = "windows-1252"))

nuts |> select(CD_MUNTY_REFNIS, TX_DESCR_FR)
```

```
  CD_MUNTY_REFNIS TX_DESCR_FR
  <chr>           <chr>
1 04000           Région de Bruxelles-Capitale
2 02000           Région flamande
3 03000           Région wallonne
…
```

::: note
`guess_encoding()` donne une probabilité, pas une certitude. Vérifiez toujours sur quelques mots accentués. À l'inverse, si vous lisez `RÃ©gion`, le fichier est en UTF-8 mais a été lu en Windows-1252 : retirez l'option.
:::

# Un fichier Excel : read_excel()

Un fichier Excel peut contenir plusieurs feuilles, des titres, des cellules fusionnées, des notes de bas de tableau. Ouvrez-le d'abord pour repérer où commence le vrai tableau.

```r norun
excel_sheets("donnees/population_provinces_2026.xlsx")   # le nom des feuilles

pop_prov <- read_excel("donnees/population_provinces_2026.xlsx",
                       sheet = 1,   # le numéro ou le nom de la feuille
                       skip = 2)    # deux lignes avant les en-têtes
pop_prov
```

```
# A tibble: 11 × 5
  code_ins province                     hommes femmes   total
  <chr>    <chr>                         <dbl>  <dbl>   <dbl>
1 04000    Région de Bruxelles-Capitale 615008 640826 1255834
2 10000    Province d’Anvers            959323 972568 1931891
…
```

::: usage
- `range = "A3:E14"` lit une zone précise : pratique quand il y a des notes sous le tableau.
- `na = c("", "s")` et `col_names` fonctionnent comme dans `readr`.
- `col_types` s'écrit autrement : `col_types = c("text", "text", "numeric", …)`.
- Pas de `delim`, `locale` ou encodage à préciser : Excel enregistre ces informations.
:::

::: piege
Des colonnes nommées `...2`, `...3`, `...4` signifient que R a pris la ligne de titre pour les noms de colonnes : ajoutez `skip`. Et les **couleurs** ne sont pas lues : si une information n'est donnée que par la couleur d'une cellule, elle est perdue.
:::

# Un fichier Parquet : read_parquet()

Le Parquet est un format récent, conçu pour les données volumineuses. Il enregistre le **type** de chaque colonne : ni séparateur, ni encodage, ni zéro perdu.

```r norun
library(arrow)

communes <- read_parquet("donnees/communes_2026.parquet")
communes
```

```
# A tibble: 565 × 8
  code_ins commune    arrondissement province region  hommes femmes  total
  <chr>    <chr>      <chr>          <chr>    <chr>    <int>  <int>  <int>
1 11001    Aartselaar Anvers         Anvers   Flandre   7531   7554  15085
2 11002    Anvers     Anvers         Anvers   Flandre 283630 281985 565615
…
```

Pour un gros fichier, on peut ne lire que les colonnes utiles :

```r norun
read_parquet("donnees/communes_2026.parquet", col_select = c(commune, total))
```

::: note
La base `db_nais` de la partie 1 pèse environ 70 Mo en CSV, et 7 Mo en Parquet. Seul inconvénient : le fichier ne s'ouvre ni dans un éditeur de texte, ni directement dans Excel.
:::

# Les autres formats

```r norun
# Un fichier R
db <- readRDS("ma_base.rds")

# LibreOffice
library(readODS)
db <- read_ods("ma_base.ods", sheet = 1)

# SPSS, Stata, SAS
library(haven)
db <- read_sav("enquete.sav")
db <- read_dta("enquete.dta")
db <- read_sas("enquete.sas7bdat")

# JSON
library(jsonlite)
db <- fromJSON("reponse.json")
```

::: usage
Dans un fichier SPSS ou Stata, les réponses sont souvent des codes accompagnés d'un libellé (`1 [Homme]`). `as_factor()`, du paquet haven, remplace les codes par les libellés : `db |> mutate(sexe = as_factor(sexe))`.
:::

::: note
Un JSON n'est pas toujours un tableau : `fromJSON()` peut renvoyer une liste, dont il faut extraire la partie utile avec `$`.
:::

# Importer depuis internet

Les fonctions de `readr` acceptent une **adresse** à la place du chemin. `read_excel()` ne le permet pas : il faut d'abord télécharger le fichier. C'est aussi préférable pour les gros fichiers, pour ne pas les télécharger à chaque exécution.

```r norun
# Lecture directe d'un CSV en ligne
pop_bxl <- read_csv2(paste0(adresse, "donnees/population_bruxelles_2026.csv"))

# Télécharger, puis lire : la base des naissances de l'INSEE
download.file("https://www.insee.fr/fr/statistiques/fichier/6652024/FD_NAIS_2021.parquet",
              "donnees/FD_NAIS_2021.parquet", mode = "wb")
db_nais <- read_parquet("donnees/FD_NAIS_2021.parquet")
```

Les gros CSV sont souvent compressés dans un **.zip**. Décompressez-le, puis lisez le fichier qu'il contient :

```r norun
download.file("https://www.insee.fr/fr/statistiques/fichier/6652024/FD_NAIS_2021_csv.zip",
              "donnees/FD_NAIS_2021_csv.zip", mode = "wb")

unzip("donnees/FD_NAIS_2021_csv.zip", list = TRUE)            # que contient l'archive ?
unzip("donnees/FD_NAIS_2021_csv.zip", exdir = "donnees")      # décompresser
```

::: note
**Pourquoi automatiser le téléchargement ?** Pour un rapport régulier, vous êtes sûr·e d'avoir la dernière version, et n'importe qui peut refaire votre calcul à partir de la source. Notez toujours l'adresse et la date de téléchargement en commentaire.
:::

# Toujours vérifier après l'import

Une importation ratée ne provoque pas toujours d'erreur. Prenez l'habitude de faire ces contrôles, ici sur `db_nais` :

```r
dim(db_nais)       # le nombre de lignes et de colonnes est-il celui attendu ?
glimpse(db_nais)   # les types sont-ils bons ? les accents ? les codes ?
```

```r
# Combien de valeurs manquantes par colonne ?
db_nais |>
  summarise(across(everything(), \(x) sum(is.na(x)))) |>
  pivot_longer(everything(), names_to = "COLONNE", values_to = "NB_NA") |>
  filter(NB_NA > 0)
```

```r
summary(db_nais$AGEMERE)   # le minimum et le maximum sont-ils plausibles ?
table(db_nais$MNAIS)       # les modalités sont-elles celles du dictionnaire ?
```

::: etape
1. **La taille** : comparez le nombre de lignes à celui annoncé par le fournisseur.
2. **Le début et la fin** : `head()` et `tail()`, pour repérer un titre ou une note de bas de page pris pour des données.
3. **Les types** : `glimpse()`, les codes en `<chr>`, les quantités en `<dbl>` ou `<int>`.
4. **Les valeurs manquantes** : leur nombre est-il plausible ?
5. **Les valeurs extrêmes** : `summary()` sur les nombres, `table()` sur les catégories.
6. **Un total connu** : retrouvez un chiffre publié par l'institut.
:::

::: note
**Lecture :** sept colonnes ont des valeurs manquantes. La situation professionnelle de la mère (`SITUATMR`) manque pour 121 412 naissances sur 742 052, soit 16 % : il faudra en tenir compte avant de l'analyser. Les âges vont de 17 à 46 ans, car l'INSEE regroupe les âges extrêmes.
:::

# Trouver les erreurs dans un fichier

Après un import, `readr` peut afficher `One or more parsing issues, call problems()`. Cela signifie que certaines valeurs ne correspondaient pas au type demandé et ont été remplacées par `NA`. `problems()` donne la ligne, la colonne et la valeur en cause.

```r norun
problems(pop_bxl)   # aucune ligne : tout s'est bien passé
```

Mais R ne détecte pas les valeurs **fausses**. À vous de jouer : `population_wallonie_2026.txt` contient trois anomalies, ajoutées volontairement pour l'exercice.

```r norun
pop_wal <- read_tsv("donnees/population_wallonie_2026.txt",
                    col_types = cols(code_ins = col_character()))

summary(pop_wal$population)
tail(pop_wal)
```

::: note cache Voir les trois anomalies
- La population des hommes à Daverdisse est **manquante**.
- La population des femmes à Martelange est **négative** (−1 059) : `summary()` le montre avec le minimum.
- La dernière ligne est une « Commune test », avec le code `99999` : `tail()` la montre.

```
pop_wal |> filter(is.na(population) | population < 0 | code_ins == "99999")
```
:::

# Réparer une colonne après l'import

Le mieux est de corriger les options d'import. Si ce n'est pas possible, on répare avec `mutate()`. Prenons un petit tableau mal importé :

```r
taux <- tibble(
  DEP = c(2, 59, 75),
  POPULATION = c("1 200", "3 450", "980"),
  TAUX = c("12,5", "8,25", "s")
)
taux
```

```r
taux |>
  mutate(
    DEP = str_pad(DEP, width = 2, pad = "0"),                 # 2 devient "02"
    POPULATION = as.numeric(str_remove_all(POPULATION, " ")), # sans les espaces
    TAUX = na_if(TAUX, "s"),                                  # "s" devient NA
    TAUX = as.numeric(str_replace(TAUX, ",", "."))            # virgule en point
  )
```

::: piege
`as.numeric("12,5")` donne `NA`, avec un simple avertissement. Comptez les `NA` avant et après une conversion : s'il y en a plus après, des valeurs ont été perdues.
:::

# Importer plusieurs fichiers et les empiler

Une source publie souvent un fichier par année ou par région. Si les colonnes portent les **mêmes noms** et ont les **mêmes types**, `bind_rows()` les met les unes sous les autres.

```r norun
pop_fla <- read_excel("donnees/population_flandre_2026.xlsx", skip = 2)

population <- bind_rows(pop_bxl, pop_wal, pop_fla)
```

Quand les fichiers sont nombreux et de même format, on les lit en une fois :

```r norun
fichiers <- list.files("mes_annees", pattern = "\\.csv$", full.names = TRUE)

db <- read_csv2(fichiers, id = "fichier")   # id : une colonne avec le fichier d'origine
```

::: piege
`Can't combine code_ins <double> and code_ins <character>` : la colonne est un nombre dans un fichier et du texte dans l'autre. C'est la raison pour laquelle nous avons imposé `col_character()` aux codes de Bruxelles et de Wallonie.
:::

# Enregistrer ses données

Une fois la base importée et nettoyée, enregistrez-la dans un **nouveau fichier** pour ne pas tout refaire.

```r norun
dir.create("resultats")

saveRDS(population, "resultats/population.rds")                # pour continuer en R
write_parquet(population, "resultats/population.parquet")      # pour échanger, avec les types
write_excel_csv2(population, "resultats/population.csv")       # CSV à ouvrir dans Excel

library(writexl)                                               # à installer une fois
write_xlsx(population, "resultats/population.xlsx")            # fichier Excel
```

::: usage
`write_excel_csv2()` écrit un CSV avec des points-virgules et des virgules décimales, dont les accents s'affichent bien dans un Excel en français.
:::

::: piege
N'écrivez **jamais par-dessus le fichier d'origine**. Gardez les données brutes dans un dossier, les résultats dans un autre : en cas d'erreur, il suffit de relancer le script.
:::

# Mémo : du symptôme à la solution

| Ce que vous voyez | Cause probable | Solution |
|---|---|---|
| `… does not exist` | mauvais dossier ou nom de fichier | `getwd()`, `list.files()` |
| Une seule colonne | mauvais séparateur | `read_csv2()`, `read_tsv()`, `read_delim(delim = )` |
| Colonnes nommées `...2`, `...3` | un titre avant le tableau | `skip` |
| Première observation prise pour les noms de colonnes | pas d'en-têtes dans le fichier | `col_names = c(…)` ou `col_names = FALSE` |
| Des nombres en `<chr>` | milliers, décimales, ou un texte comme `s` | `locale`, `na` |
| Des nombres 10 ou 100 fois trop grands | point décimal lu comme séparateur de milliers | `read_delim()` avec `decimal_mark = "."` |
| Des zéros disparus au début des codes | code lu comme un nombre | `col_types`, `col_character()` |
| Accents illisibles | encodage | `locale(encoding = "windows-1252")` |
| `Can't combine <double> and <character>` | types différents entre deux fichiers | `col_types` à l'import |

::: note
**Pour débuter**, le bouton *Import Dataset* de RStudio (panneau *Environment*) propose un aperçu et des réglages à la souris. Il affiche aussi le **code** correspondant : copiez-le dans votre script, pour pouvoir refaire l'import sans cliquer.
:::

Dans la leçon suivante, nous verrons un cas où il n'y a plus de fichier à télécharger : le paquet **eurostat** importe les tableaux directement depuis R.
