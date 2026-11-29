# Atelier R — branche Python

> **Cette branche (`python`) évolue en parallèle de `main`** et se consacre aux cours Python. Les bases R (naissances, météo) y sont présentes mais **désactivées** (`actif: non` dans leur `base.txt`), et l'application s'appelle « Atelier Python » (fichier `atelier.txt`). Quatre cours Python y sont actifs :
>
> | Base | Cours | Données |
> |---|---|---|
> | `communes_py` | Communes : Python « par la table », 16 leçons, 26 exercices (FR, NL) | Statbel, réelles |
> | `entreprises_py` | Entreprises : chiffre d'affaires, emploi, NACE, région ; TVA trimestrielle, ONSS, NACE selon les sources, NACE 2025 ; 16 leçons, 25 exercices | **fictives** (communes et NACE réelles) |
> | `citoyens_py` | Citoyens : pauvreté, chômage, revenus, pondérations d'enquête ; couplage au Registre national, ONEM, SPF Finances, CPAS ; 16 leçons, 24 exercices | **fictives** (communes, NUTS et fusions de 2025 réelles) |
> | `communes_be` | Communes (support d'origine) : cinq demi-journées en partant des bases du langage (FR, NL) | Statbel, réelles |
>
> Les données fictives sont produites par `data-raw/preparer_entreprises_py.py` et `data-raw/preparer_citoyens_py.py` (graines aléatoires fixes : les fichiers se régénèrent à l'identique).

Application Shiny (bslib) pour apprendre l'analyse de bases de données avec R et le tidyverse. Elle comporte quatre volets, disponibles pour chaque base du cours (aujourd'hui : naissances INSEE 2021, météo Meteostat 2010-2026 ; on peut en ajouter autant qu'on veut, voir plus bas) :

| Volet | Contenu |
|---|---|
| **Cours** | 17 leçons par base, découpées en cartes (explication → code → résultat réellement calculé → commentaire), des premières commandes jusqu'à une étude de cas complète, puis des compléments (pourcentages d'un tableau croisé, ggplot2, gt, jointures, cartes, boucles et fonctions, Eurostat) |
| **Découverte** | 10 pistes guidées par base (code de départ + idées à tester) et un bac à sable libre. Chaque carte du cours peut y être envoyée pour être modifiée |
| **Exercices** | 28 exercices (naissances) et 25 (météo) en 5 niveaux, avec indice, vérification automatique du résultat et correction commentée |
| **Dashboard** | Un tableau de bord interactif par base. Chaque graphique a un bouton « Voir le code » qui affiche le code R exact qui le produit |

Comme dans RStudio, les tableaux **gt** s'affichent dans un **Viewer**, sous le code, partout où du code s'exécute (voir `R/viewer.R` et le guide).

On y trouve aussi une visite guidée (même principe que vizsurvey), un dictionnaire des variables et un sélecteur de base dans la barre du haut.

## Lancer l'application

```r
install.packages(c("shiny", "bslib", "dplyr", "tidyr", "ggplot2", "lubridate",
                   "stringr", "forcats", "scales", "plotly", "shinyAce", "gt",
                   "evaluate", "commonmark", "jsonlite", "htmltools"))
shiny::runApp("atelier_r")
```

Les données sont déjà prêtes dans `bases/<base>/` et `data/` (fichiers `.rds`). Pour les régénérer à partir des CSV :

```
Rscript data-raw/preparer_donnees.R FD_NAIS_2021.csv meteo_2010_2026.csv
```

## Ajouter une base (sans toucher au code)

Chaque base est **un dossier** dans `bases/`, décrit par un fichier texte `base.txt` (guide détaillé : `docs/GUIDE_CONTENUS.md`, section A) :

```
bases/
  naissances/
    base.txt          description : nom de l'objet R, fichier, titre, source…
    BDD_NAIS.rds      les données (.rds ou .csv)
    dictionnaire.csv  dictionnaire des variables          (facultatif)
    cours/01-….md     une leçon par fichier                (facultatif)
    decouverte.md     les pistes de découverte             (facultatif)
    exercices.md      les exercices                        (facultatif)
    dashboard.R       le tableau de bord                   (facultatif)
  meteo/
    …
data/                 tables partagées entre bases (CARTE_DEP, INFO_DEPARTEMENTS…)
content/tour_fr.md    la visite guidée
```

Pour ajouter une base, il suffit d'un dossier avec un `base.txt` et un fichier de données :

```
# bases/chomage/base.txt
objet: BDD_CHOMAGE
fichier: chomage.csv
libelle: Chômage
titre: Taux de chômage par région, 2000-2024
```

Une base peut aussi avoir un cours en **Python** (`langage: python`) : le code s'exécute alors dans le navigateur de l'étudiant (Pyodide), avec pandas, NumPy, PyArrow, DuckDB, Matplotlib et Seaborn. Deux cours Python existent, sur la population des communes belges (Statbel) :

- `bases/communes_py/` (**Python**) : un cours « par la table », pour passer de SAS à Python sans être programmeur. On part tout de suite de la table des communes, déjà chargée, comme le cours R part du tidyverse : 16 leçons (filtrer, compter, regrouper, créer des variables, croiser, graphiques, étude de cas, puis importer, fusionner, nettoyer ses fichiers, SQL avec DuckDB, boucles et fonctions), 8 pistes, 26 exercices ;
- `bases/communes_be/` (**Python, support d'origine**) : le même public, mais en partant des bases du langage (types, listes, boucles) : cinq demi-journées. Voir le guide, section « Une base en Python ».

**Désactiver une base sans la supprimer** : `actif: non` dans son `base.txt`. Ses fichiers restent en place, mais elle n'est ni chargée ni proposée. Le titre et l'icône de l'application se règlent dans `atelier.txt` à la racine (`titre: Atelier Python`, `icone: python` ; sans ce fichier : « Atelier R »). Sans aucune base active ayant un `dashboard.R`, l'onglet Dashboard disparaît.

Au redémarrage, la base apparaît sur l'accueil et dans le sélecteur du haut (boutons jusqu'à trois bases, liste déroulante au-delà), utilisable dans le bac à sable. Les leçons, pistes, exercices et dashboard s'ajoutent ensuite, quand on veut.

## Modifier le contenu (sans toucher au code)

Tout le contenu pédagogique est en markdown, dans le dossier de chaque base :

- **Leçons** (`bases/<base>/cours/`). Le texte est en markdown. Les blocs de code s'écrivent ```` ```r ```` (exécuté et affiché), ```` ```r norun ```` (affiché seulement, par exemple pour `setwd`) ou ```` ```r setup ```` (exécuté sans être affiché). Les encadrés du mémo s'écrivent `::: usage`, `::: piege`, `::: note` ou `::: etape`, et se ferment par `:::`. Les cartes d'une leçon s'exécutent dans l'ordre : une variable créée dans une carte est disponible dans les suivantes. Une carte peut aussi être un **diaporama** : `format: slide` sous son titre, une ligne `---` entre deux diapositives (voir le guide, « Des cartes en diapositives »)
- **Exercices** (`bases/<base>/exercices.md`). Chaque exercice commence par des métadonnées (`niveau: 1` à 5, `theme:`, et `verif: aucune` pour un graphique), puis comporte les sous-sections `## Énoncé`, `## Indice`, `## Code de départ` (facultatif), `## Préparation` (facultatif, exécutée avant le code de l'étudiant), `## Correction` et `## Commentaire`.
- Le format est décrit en détail en tête de `R/content.R`.

**Après toute modification**, lancez le test qui exécute tout le contenu dans le bac à sable :

```
Rscript tests/test_bases.R             # description des bases, dashboards, ajout d'une base
Rscript tests/test_contenus.R          # toutes les cartes, pistes et corrections (ou : … meteo)
Rscript tests/test_verification.R      # vérification automatique des exercices
Rscript tests/test_sandbox.R           # sécurité du bac à sable (113 tests)
python tests/test_python.py            # contenu des bases en Python (Python du poste)
node tests/test_python_navigateur.js   # le même, dans un navigateur avec Pyodide (application lancée)
python tests/test_traductions.py        # traductions : textes manquants, structure, fichiers périmés
```

## Langues

L'interface existe en français, néerlandais et anglais (sélecteur en haut à droite, ou `?lang=nl` / `?lang=en` dans l'adresse). Les textes de l'interface sont dans `i18n/interface.csv` ; le contenu traduit d'une base est dans `bases/<base>/<langue>/` (mêmes noms de fichiers que le français, tout fichier absent est pris en français). Les deux cours Python sont traduits en néerlandais. Voir le guide, section « Traduire l'atelier », et `python tests/test_traductions.py`.

## Sécurité du code exécuté

Le code des étudiants s'exécute sur le serveur. Il est protégé par quatre barrières (voir `R/sandbox.R`) :

1. **Liste blanche, avant exécution.** Le code est analysé avant d'être lancé : chaque fonction appelée doit faire partie des fonctions du cours (verbes du tidyverse, calculs, ggplot2…). Tout le reste est refusé : `system()`, la lecture et l'écriture de fichiers, `eval`, `get`, `library`, `::`, `<<-`, les boucles `while` et `repeat`, les fonctions récursives, les noms de fonctions passés en texte (`"system"`), etc. Les boucles `for` et les fonctions créées par l'étudiant sont permises, et leur corps est contrôlé de la même façon. Les jointures passent par des versions protégées : la base de droite est limitée à 50 000 lignes et doit avoir une seule ligne par clé.
2. **Environnement isolé.** Le code tourne dans un environnement dont le parent est vide : il ne voit que les fonctions autorisées et les bases. Chaque session a son propre environnement, et les bases d'origine ne sont jamais modifiées.
3. **Limites.** Le calcul est coupé à 15 secondes. La longueur du code, la taille des nombres écrits en dur, le nombre de variables dans `table()` et la longueur de l'affichage sont aussi plafonnés.
4. **Affichage échappé.** Aucun HTML ni JavaScript ne peut être injecté dans la page. Les tableaux gt (Viewer) sont affichés dans un cadre isolé (`iframe` sans script, sans ressource externe).

Les étudiants voient la liste des fonctions autorisées (bouton « Fonctions autorisées » dans Découverte). Pour en ajouter une, complétez `SANDBOX_ALLOWED` dans `R/sandbox.R`.

**Recommandations de déploiement**, en défense supplémentaire :

- faire tourner l'application sous un utilisateur système sans droits ;
- limiter sa mémoire (par exemple `MemoryMax=2G` dans systemd, ou `--memory` avec Docker) ;
- prévoir plusieurs processus pour une classe entière, car un processus R exécute un calcul à la fois. Sur Posit Connect ou shinyapps.io, réglez le nombre de processus par instance ; sur Shiny Server Pro, utilisez plusieurs workers.

Comptez environ 1 Go de mémoire par processus : la base des naissances occupe à elle seule 180 Mo.

## Déploiement

- **shinyapps.io / Posit Connect** : `rsconnect::deployApp("atelier_r")`.
- **Shiny Server** : copiez le dossier dans `/srv/shiny-server/`. Le serveur doit utiliser une locale UTF-8 (`LANG=fr_FR.UTF-8` ou `C.UTF-8`), sinon les accents s'affichent mal dans les résultats.
- Le fond de carte du dashboard est fourni dans `www/topojson/` : l'application ne dépend d'aucun CDN extérieur pour ses cartes.

## Organisation du code

```
app.R                 assemblage de l'interface et du serveur
R/sandbox.R           exécution sécurisée
R/render.R            coloration syntaxique, rendu des résultats, markdown
R/viewer.R            le Viewer : tableaux gt affichés dans un cadre isolé
R/content.R           lecture des fichiers de contenu
R/compare.R           vérification automatique des exercices
R/i18n.R              langues : tr(), choix de la langue
i18n/                 textes de l'interface (interface.csv) et glossaire
R/mod_*.R             un module par volet (accueil, cours, découverte, exercices, dashboard, visite)
R/dash_code.R         le code R des graphiques du dashboard (exécuté ET affiché)
www/                  CSS, JavaScript, fonds de carte
```

La progression des exercices est enregistrée dans le navigateur de l'étudiant (localStorage). Rien n'est stocké sur le serveur.
