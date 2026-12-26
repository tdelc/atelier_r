---
titre: Importer des données
resume: Lire un fichier CSV ou Excel, régler les options et vérifier le résultat.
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

# Le format du fichier et sa fonction

L'extension du fichier indique la famille, et donc la fonction à utiliser. Voici les plus courants :

| Format | Où le rencontre-t-on ? | Fonction | Paquet |
|---|---|---|---|
| `.csv`, séparé par `;` | INSEE, administrations françaises et belges | `read_csv2()` | readr |
| `.csv`, séparé par `,` | sources internationales et anglophones | `read_csv()` | readr |
| `.txt`, `.tsv`, séparé par une tabulation | Statbel, Eurostat | `read_tsv()` | readr |
| `.xlsx`, `.xls` | partout | `read_excel()` | readxl |

`readr` est chargé avec le tidyverse. `readxl` s'installe une fois, puis se charge en haut du script.

```r norun
install.packages("readxl")   # une seule fois

library(tidyverse)   # contient readr
library(readxl)      # pour les fichiers Excel
```

::: note
Quand un site propose le même tableau en Excel et en CSV, prenez le **CSV** : il contient un seul tableau, sans titre ni mise en page. Les autres formats (Parquet, SPSS, LibreOffice…) sont présentés dans l'annexe « Importer des données : aller plus loin ».
:::

# Les fichiers d'exemple

Les fonctions d'import lisent des fichiers sur votre ordinateur. Dans l'atelier, elles sont **désactivées** : les codes de cette leçon sont donc à lancer dans **RStudio**. Les résultats affichés sont ceux que vous devez obtenir.

Nous utiliserons les chiffres de population des communes belges au 1er janvier 2026 (source : Statbel), rangés dans des fichiers de formats différents. Ce code les télécharge dans un dossier `donnees` :

```r norun
adresse <- "https://raw.githubusercontent.com/tdelc/atelier_r/dev/modules/communes_py/fichiers/donnees/"

dir.create("donnees")

for (f in c("population_bruxelles_2026.csv",
            "population_2026.txt",
            "population_provinces_2026.xlsx")) {
  download.file(paste0(adresse, f), file.path("donnees", f), mode = "wb")
}

list.files("donnees")   # les 3 fichiers doivent être là
```

::: piege
Sous Windows, gardez toujours `mode = "wb"` dans `download.file()`. Sans lui, un fichier Excel peut être corrompu au téléchargement.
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
| Accents illisibles (voir l'annexe) | `locale` | `locale = locale(encoding = "windows-1252")` |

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
- Pas de `delim`, `locale` ou encodage à préciser : Excel enregistre ces informations.
:::

::: piege
Des colonnes nommées `...2`, `...3`, `...4` signifient que R a pris la ligne de titre pour les noms de colonnes : ajoutez `skip`. Et les **couleurs** ne sont pas lues : si une information n'est donnée que par la couleur d'une cellule, elle est perdue.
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

Deux fonctions aident à vérifier une colonne, désignée avec `$` : `summary()` résume une variable numérique (minimum, moyenne, maximum…), `table()` compte les lignes de chaque modalité d'une variable catégorielle.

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

# Pour la suite

::: note
**Pour débuter**, le bouton *Import Dataset* de RStudio (panneau *Environment*) propose un aperçu et des réglages à la souris. Il affiche aussi le **code** correspondant : copiez-le dans votre script, pour pouvoir refaire l'import sans cliquer.
:::

Si votre fichier résiste, l'annexe « Importer des données : aller plus loin » contient un mémo des problèmes courants, avec leur solution.

Dans la leçon suivante, nous verrons un cas où il n'y a plus de fichier à télécharger : le paquet **eurostat** importe les tableaux directement depuis R.
