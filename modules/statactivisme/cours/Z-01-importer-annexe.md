---
titre: Importer des données
resume: Les autres formats, l'encodage, les fichiers à réparer ou à empiler, et un mémo des problèmes courants.
partie: Annexe
---

# À quoi sert cette annexe

Cette annexe complète la leçon « Importer des données », pour traiter bien plus de cas complexes.

Comme dans la leçon, les codes d'import sont à lancer dans **RStudio**. Ils utilisent ces fichiers :

```r norun
library(tidyverse)
library(readxl)

adresse <- "https://raw.githubusercontent.com/tdelc/atelier_r/dev/modules/communes_py/fichiers/"

dir.create("donnees")   # un simple avertissement si le dossier existe déjà

for (f in c("donnees/population_bruxelles_2026.csv",
            "donnees/population_wallonie_2026.txt",
            "donnees/population_flandre_2026.xlsx",
            "donnees/communes_2026.parquet",
            "referentiels/nuts_lau_2027.txt")) {
  download.file(paste0(adresse, f), file.path("donnees", basename(f)), mode = "wb")
}
```

# Tous les formats et leurs fonctions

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
codes_texte <- cols(code_ins = col_character())

pop_bxl <- read_csv2("donnees/population_bruxelles_2026.csv", col_types = codes_texte)
pop_wal <- read_tsv("donnees/population_wallonie_2026.txt", col_types = codes_texte)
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

Quand les colonnes, les formats ou les codes changent d'un fichier à l'autre, voyez la leçon suivante, « Empiler des bases » : elle réunit dix années de naissances de l'INSEE.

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
