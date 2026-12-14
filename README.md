# Atelier

Application Shiny (bslib) pour apprendre l'analyse de données avec R ou Python, sans rien installer. Le contenu est organisé en **modules** : chacun regroupe ses données et quatre volets.

| Volet | Contenu |
|---|---|
| **Cours** | Des leçons découpées en cartes (explication, code, résultat réellement calculé, commentaire) ; une carte peut aussi être un diaporama |
| **Découverte** | Des pistes guidées (code de départ et idées à tester) et un bac à sable libre ; chaque carte du cours peut y être envoyée |
| **Exercices** | Des questions en cinq niveaux, avec indice, vérification automatique du résultat et correction commentée |
| **Dashboard** | Un tableau de bord interactif dont chaque graphique montre son code (facultatif) |

S'y ajoutent une visite guidée, un dictionnaire des variables, un sélecteur de module, trois langues (français, néerlandais, anglais) et un **syllabus** : le bouton du même nom télécharge tout le module dans un fichier HTML autonome (leçons et diapositives avec leurs résultats, exercices, pistes, corrections et dictionnaire en annexe), à imprimer en PDF depuis le navigateur.

Modules livrés :

| Module | Langage | Contenu | Données |
|---|---|---|---|
| `communes_py` | Python | Python « par la table » pour les habitués de SAS : 16 leçons, 28 exercices (FR, NL) | Statbel |
| `entreprises_py` | Python | Chiffre d'affaires, emploi, NACE, région ; TVA trimestrielle, ONSS, NACE selon les sources | fictives |
| `citoyens_py` | Python | Pauvreté, chômage, pondérations ; couplage aux fichiers administratifs pseudonymisés | fictives |
| `communes_be` | Python | Support d'origine, en cinq demi-journées (FR, NL) | Statbel |
| `naissances`, `meteo` | R | Le cours tidyverse | INSEE, Meteostat |
| `statactivisme` | R | Lire et produire des statistiques pour l'action militante (en cours d'écriture) | Eurostat |
| `webscraping` | R | Le webscraping avec rvest : 12 leçons, 19 exercices, d'après le cours RPubs (2026) | Statbel, Wikipédia (copies des pages) |

Les données fictives sont produites par `data-raw/preparer_entreprises_py.py` et `data-raw/preparer_citoyens_py.py` (graines fixes : elles se régénèrent à l'identique).

## Lancer l'application

```r
install.packages(c("shiny", "bslib", "dplyr", "tidyr", "readr", "ggplot2", "lubridate",
                   "stringr", "forcats", "scales", "plotly", "shinyAce", "gt", "eurostat",
                   "evaluate", "commonmark", "jsonlite", "htmltools", "rvest", "purrr"))
shiny::runApp("atelier_r")
```

Le code Python s'exécute dans le navigateur de l'étudiant (Pyodide, chargé depuis le CDN jsdelivr) : rien à installer côté serveur.

Les données R (`.rds`) se régénèrent à partir des CSV d'origine :

```
Rscript data-raw/preparer_donnees.R FD_NAIS_2021.csv meteo_2010_2026.csv
```

## Ajouter un module

Un module est **un dossier** de `modules/`, décrit par un fichier `module.txt` ; aucune ligne de code n'est à modifier.

```
modules/
  naissances/
    module.txt        description : objet R, fichier, titre, source…
    BDD_NAIS.rds      les données (.rds ou .csv)
    dictionnaire.csv  dictionnaire des variables     (facultatif)
    dictionnaires/    un dictionnaire par autre table (facultatif)
    cours/01-….md     une leçon par fichier           (facultatif)
    decouverte.md     les pistes de découverte        (facultatif)
    exercices.md      les exercices                   (facultatif)
    dashboard.R       le tableau de bord              (facultatif)
    images/           images citées dans les textes   (facultatif)
    nl/               les traductions                 (facultatif)
data/                 tables partagées entre modules
content/tour_*.md     la visite guidée
atelier.txt           titre, icône, langages chargés
```

Le minimum :

```
# modules/chomage/module.txt
objet: BDD_CHOMAGE
fichier: chomage.csv
titre: Taux de chômage par région, 2000-2024
```

- **Module Python** : `langage: python` ; voir le guide, « Un module Python ».
- **Désactiver** un module sans le supprimer : `actif: non`. Pour n'afficher que les modules R ou Python : `langages:` dans `atelier.txt` (voir « Branches et déploiement »).
- Sans `dashboard.R` dans aucun module actif, l'onglet Dashboard disparaît.

Toutes les clés de `module.txt`, et le format des leçons, diapositives, pistes, exercices, tableaux de bord et traductions : **`docs/GUIDE_CONTENUS.md`**.

## Tester

```
Rscript tests/test_modules.R            # modules, dashboards, ajout d'un module
Rscript tests/test_contenus.R           # tout le contenu R (ou : … meteo ; --hors-ligne : sans Eurostat)
Rscript tests/test_verification.R       # vérification automatique des exercices R
Rscript tests/test_sandbox.R            # sécurité du bac à sable
python tests/test_python.py             # tout le contenu Python (Python du poste)
node tests/test_python_navigateur.js    # le même, dans un navigateur (application lancée)
python tests/test_traductions.py        # textes manquants, structure, traductions périmées
```

Ces tests tournent sur GitHub à chaque push ou merge sur `main` et `dev`, et sur chaque pull request (`.github/workflows/tests.yml`, onglet **Actions** du dépôt). Seules les leçons Eurostat, qui dépendent du réseau, peuvent échouer sans bloquer.

## Langues

`?lang=nl` ou `?lang=en` dans l'adresse, ou le sélecteur en haut à droite. Les textes de l'interface sont dans `i18n/interface.csv` ; le contenu traduit d'un module est dans `modules/<id>/<langue>/` (tout fichier absent est pris en français). Voir le guide, « Traduire l'atelier ».

## Sécurité du code exécuté

Le code **R** des étudiants s'exécute sur le serveur, derrière quatre barrières (`R/sandbox.R`) :

1. **Liste blanche, avant exécution.** Chaque fonction appelée doit faire partie des fonctions du cours. Sont refusés : `system()`, la lecture et l'écriture de fichiers, `eval`, `get`, `library`, `::`, `<<-`, `while` et `repeat`, la récursion, les noms de fonctions passés en texte (`"system"`). Les boucles `for` et les fonctions de l'étudiant sont permises, leur corps étant contrôlé de la même façon. Les jointures sont protégées : table de droite limitée à 50 000 lignes, une ligne par clé à droite (ou à gauche, avec `relationship = "one-to-many"`) ; jamais de plusieurs-à-plusieurs.
2. **Environnement isolé.** Le parent de l'environnement est vide : seuls les fonctions autorisées et les données sont visibles. Chaque session a le sien ; les données d'origine ne sont jamais modifiées.
3. **Limites.** 15 secondes de calcul ; longueur du code, tailles demandées (`1:1e9`, `slice_sample(n = 1e9)`), variables de `table()` et taille de l'affichage plafonnés.
4. **Affichage échappé.** Aucun HTML ni JavaScript injectable ; les tableaux gt s'affichent dans un `iframe` sans script ni ressource externe.

Les étudiants voient la liste des fonctions autorisées (« Fonctions autorisées », dans Découverte) ; pour en ajouter une : `SANDBOX_ALLOWED`. Le code **Python** s'exécute dans le navigateur de l'étudiant et n'atteint jamais le serveur.

**Déploiement**, en défense supplémentaire : utilisateur système sans droits, mémoire limitée (`MemoryMax=2G` dans systemd, `--memory` avec Docker), plusieurs processus pour une classe (un processus R exécute un calcul à la fois). Comptez environ 1 Go par processus.

## Assistant IA (branche `statbel`, expérimental)

Un panneau « Assistant » relie l'atelier à un agent Copilot Studio par l'API Direct Line, appelée **côté serveur** (`R/mod_assistant.R`, package `httr2`). Le secret ne passe jamais par le navigateur ni par le dépôt.

1. Dans Copilot Studio, publier l'agent, puis récupérer soit un **secret** (Paramètres > Sécurité > Sécurité du canal web), soit le **point de terminaison de jeton** (Canaux > Application mobile, agent sans authentification).
2. Sur Posit Connect (Settings > Vars), définir `ATELIER_ASSISTANT_SECRET` (ou `ATELIER_ASSISTANT_TOKEN_URL`). En local : `Sys.setenv(ATELIER_ASSISTANT_SECRET = "…")` avant `shiny::runApp()`, ou un `.Renviron` non commité.
3. Dans `atelier.txt` : `assistant: oui` (et, au besoin, `assistant_nom:` et `assistant_url:` pour une autre région Direct Line que l'Europe).

Sans l'une de ces deux conditions, rien n'apparaît. Le module, la langue et l'onglet courants sont transmis à l'agent dans `channelData`. Limites du premier jet : appel synchrone (au plus 30 s), texte seulement (pas de cartes adaptatives), et un agent qui exige la connexion Microsoft (Entra ID) n'est pas joignable ainsi.

## Branches et déploiement

| Branche | Rôle | `atelier.txt` |
|---|---|---|
| `dev` | version de travail, aussi déployée : tous les modules, toutes les nouveautés | pas de `langages:` (tout est chargé) |
| `python` | déploiement des cours Python | `langages: python` |
| `r` | déploiement des cours R | `langages: r` |
| `statbel` | essai de l'assistant IA (agent Copilot interne) | `assistant: oui` |
| `main` | ancienne version, conservée telle quelle | |

On travaille **toujours sur `dev`**. Pour publier, on reporte `dev` sur la branche de déploiement, puis on régénère le manifest :

```
git checkout python
git merge dev
Rscript deploiement/manifest.R
git commit -am "manifest" && git push
```

Seuls `atelier.txt` et `manifest.json` diffèrent d'une branche à l'autre. `deploiement/manifest.R` ne liste que les fichiers des modules chargés, avec les paquets et la version de R **de votre poste** : lancez-le là où l'application fonctionne, **après chaque ajout de fichier ou de paquet**. Sur `dev`, `python` et `r`, les tests GitHub échouent si le manifest n'est plus à jour. Lors d'un report de `dev`, `manifest.json` peut entrer en conflit : gardez celui de la branche (`git checkout --ours manifest.json`), puis régénérez-le.

Un paquet utilisé sans `library()` ni `paquet::fonction()` (par exemple via la liste du bac à sable) n'est pas détecté par le manifest : déclarez-le dans un fichier `dependances.R` du module (voir `modules/statactivisme/`).

## Déploiement

- **Posit Connect** : déploiement depuis GitHub (branche `python` ou `r`, fichier `manifest.json`), ou `rsconnect::deployApp("atelier_r")`.
- **Shiny Server** : copier le dossier dans `/srv/shiny-server/`, avec une locale UTF-8 (`LANG=C.UTF-8`).
- Les fonds de carte sont dans `www/topojson/` ; seul Python dépend d'un CDN (Pyodide).

## Organisation du code

```
app.R               interface et serveur
R/data.R            modules : lecture, langues, tableaux de bord, configuration Python
R/content.R         lecture des contenus markdown
R/mod_*.R           un module Shiny par volet (accueil, cours, découverte, exercices, dashboard, visite)
R/sandbox.R         exécution sécurisée du code R
R/compare.R         vérification automatique des exercices R
R/render.R          coloration syntaxique, résultats, markdown et encadrés
R/syllabus.R        le syllabus d'un module (fichier HTML imprimable)
R/viewer.R          le Viewer (tableaux gt)
R/i18n.R            langues de l'interface
R/ui_helpers.R      éléments d'interface partagés
www/atelier.*       CSS et JavaScript (diapositives, clavier, progression)
www/python/         Python dans le navigateur (Pyodide)
i18n/               textes de l'interface et glossaire
```

La progression des exercices est gardée dans le navigateur de l'étudiant (localStorage) ; rien n'est stocké sur le serveur.
