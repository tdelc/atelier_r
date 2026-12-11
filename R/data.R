# ============================================================================
# data.R — les modules de l'atelier
#
# Un module = un dossier de modules/, décrit par son module.txt (clés :
# docs/GUIDE_CONTENUS.md, section A). Traductions : modules/<id>/<langue>/.
# ============================================================================

MODULES_DIR <- "modules"
MODULES <- list()

# Fichier « clé: valeur » (lignes # ignorées)
read_kv <- function(path) {
  meta <- list()
  for (l in read_utf8(path)) {
    if (!grepl("^\\s*[A-Za-z_][A-Za-z0-9_]*\\s*:", l)) next
    meta[[trimws(sub(":.*$", "", l))]] <- trimws(sub("^[^:]*:", "", l))
  }
  meta
}

# « a = x, b = y » -> c(a = "x", b = "y") ; « x, y » -> c(x = "x", y = "y")
parse_named_list <- function(x) {
  if (is.null(x) || !nzchar(trimws(x))) return(character())
  parts <- trimws(strsplit(x, "[,;]")[[1]])
  parts <- parts[nzchar(parts)]
  nm <- ifelse(grepl("=", parts), trimws(sub("=.*$", "", parts)), parts)
  val <- ifelse(grepl("=", parts), trimws(sub("^[^=]*=", "", parts)), parts)
  stats::setNames(val, nm)
}

# .rds ou .csv (séparateur deviné sur la première ligne s'il n'est pas donné)
read_data_file <- function(path, separateur = NULL) {
  ext <- tolower(tools::file_ext(path))
  if (ext == "rds") return(readRDS(path))
  if (!ext %in% c("csv", "txt")) stop("Format de données non reconnu : ", path, " (attendu : .rds ou .csv)")
  sep <- separateur %||% ""
  if (!nzchar(sep)) {
    first <- readLines(path, n = 1, warn = FALSE, encoding = "UTF-8")
    compte <- function(ch) lengths(regmatches(first, gregexpr(ch, first, fixed = TRUE)))
    sep <- if (compte(";") > compte(",")) ";" else ","
  }
  if (sep == ";") return(suppressMessages(readr::read_csv2(path, show_col_types = FALSE, progress = FALSE)))
  readr::read_csv(path, show_col_types = FALSE, progress = FALSE, name_repair = "unique_quiet")
}

# Dans le dossier du module, puis dans data/, puis à la racine
find_module_file <- function(dir, name, app_dir = ".") {
  cands <- c(file.path(dir, name), file.path(app_dir, "data", name), file.path(app_dir, name))
  if (!nzchar(tools::file_ext(name)))
    cands <- c(paste0(cands, ".rds"), paste0(cands, ".csv"), cands)
  hit <- cands[file.exists(cands)]
  if (!length(hit)) stop("Fichier introuvable : ", name, " (cherché dans ", dir, " et data/)")
  hit[1]
}

read_module_info <- function(dir, app_dir = ".") {
  id <- basename(dir)
  m <- read_kv(file.path(dir, "module.txt"))
  objet <- m$objet %||% paste0("BDD_", toupper(gsub("[^A-Za-z0-9]", "_", id)))
  list(
    id          = id,
    dir         = dir,
    objet       = objet,
    fichier     = find_module_file(dir, m$fichier %||% objet, app_dir),
    separateur  = m$separateur,
    libelle     = m$libelle %||% id,
    titre       = m$titre %||% m$libelle %||% id,
    source      = m$source %||% "",
    ligne       = m$ligne %||% "une observation",
    icone       = m$icone %||% "database",
    ordre       = suppressWarnings(as.numeric(m$ordre %||% NA)),
    description = m$description %||% "",
    nom_lignes  = m$nom_lignes %||% "lignes",
    extras      = vapply(parse_named_list(m$extras), function(f) find_module_file(dir, f, app_dir), ""),
    code_libre  = gsub("\\n", "\n", m$code_libre %||% paste0(objet, " |>\n  glimpse()"), fixed = TRUE),
    dashboard_titre = m$dashboard_titre %||% m$titre %||% id,
    langage     = tolower(m$langage %||% "r"),
    dossier_python = m$dossier_python %||% "fichiers",
    meta        = m,
    dash_env    = NULL
  )
}

# « actif: non » : le module reste sur le disque mais n'est pas chargé
module_actif <- function(dir) {
  a <- tolower(trimws(read_kv(file.path(dir, "module.txt"))$actif %||% "oui"))
  !a %in% c("non", "no", "false", "faux", "0", "nee")
}

module_langage <- function(dir) tolower(trimws(read_kv(file.path(dir, "module.txt"))$langage %||% "r"))

# Modules chargés : actifs, et du langage choisi dans atelier.txt (« langages: »).
# options(atelier.tous_modules = TRUE) les charge tous (tests).
list_modules <- function(app_dir = ".", inactifs = getOption("atelier.tous_modules", FALSE)) {
  dirs <- list.dirs(file.path(app_dir, MODULES_DIR), recursive = FALSE, full.names = TRUE)
  dirs <- dirs[file.exists(file.path(dirs, "module.txt"))]
  if (isTRUE(inactifs)) return(dirs)
  dirs <- dirs[vapply(dirs, module_actif, TRUE)]
  langages <- atelier_reglages(app_dir)$langages
  if (length(langages)) dirs <- dirs[vapply(dirs, module_langage, "") %in% langages]
  dirs
}

# Chargés une fois au démarrage, partagés en lecture par toutes les sessions
load_modules <- function(app_dir = ".") {
  infos <- lapply(list_modules(app_dir), read_module_info, app_dir = app_dir)
  if (!length(infos)) stop("Aucun module dans ", file.path(app_dir, MODULES_DIR),
                           " (un module est un dossier contenant un fichier module.txt).")
  ord <- order(vapply(infos, function(b) if (is.na(b$ordre)) Inf else b$ordre, 0),
               vapply(infos, `[[`, "", "id"))
  infos <- infos[ord]
  names(infos) <- vapply(infos, `[[`, "", "id")
  dup <- duplicated(vapply(infos, `[[`, "", "objet"))
  if (any(dup)) stop("Deux modules utilisent le même nom d'objet : ",
                     paste(vapply(infos[dup], `[[`, "", "objet"), collapse = ", "))
  for (b in names(infos)) {
    B <- infos[[b]]
    B$data <- read_data_file(B$fichier, B$separateur)
    B$extras_data <- lapply(B$extras, read_data_file)
    dico <- file.path(B$dir, "dictionnaire.csv")
    B$dico <- if (file.exists(dico)) read_dictionary(dico) else auto_dictionary(B$data)
    B$dicos <- read_dictionaries(file.path(B$dir, "dictionnaires"))
    B$dicos_auto <- lapply(B$extras_data, auto_dictionary)
    if (file.exists(file.path(B$dir, "pages", "index.csv"))) sandbox_pages_register(file.path(B$dir, "pages"))
    B$langs <- read_module_langs(B, app_dir)
    infos[[b]] <- B
  }
  MODULES <<- infos
  invisible(MODULES)
}

# --- Langues ------------------------------------------------------------------
# Seules ces clés sont lues dans modules/<id>/<langue>/module.txt ; tout
# fichier absent de modules/<id>/<langue>/ reste en français.
CLES_TRADUISIBLES <- c("objet", "libelle", "titre", "source", "ligne", "description",
                       "nom_lignes", "code_libre", "dashboard_titre",
                       "demarrage_python", "fichier", "separateur")

read_module_langs <- function(B, app_dir = ".") {
  out <- list()
  for (l in setdiff(names(LANGUES), LANGUE_SOURCE)) {
    d <- file.path(B$dir, l)
    if (!dir.exists(d)) next
    f <- file.path(d, "module.txt")
    m <- if (file.exists(f)) read_kv(f) else list()
    L <- list(meta = m)
    if (!is.null(m$fichier))
      L$data <- read_data_file(find_module_file(B$dir, m$fichier, app_dir), m$separateur)
    dico <- file.path(d, "dictionnaire.csv")
    if (file.exists(dico)) L$dico <- read_dictionary(dico)
    else if (!is.null(L$data)) L$dico <- auto_dictionary(L$data)
    if (dir.exists(file.path(d, "dictionnaires")))
      L$dicos <- read_dictionaries(file.path(d, "dictionnaires"))
    out[[l]] <- L
  }
  out
}

# Description d'un module dans une langue ; $traduit : la langue existe pour ce module
info <- function(module, lang = langue()) {
  B <- MODULES[[module]]
  L <- B$langs[[lang]]
  B$traduit <- identical(lang, LANGUE_SOURCE) || !is.null(L)
  if (is.null(L)) return(B)
  m <- L$meta
  for (k in intersect(names(m), CLES_TRADUISIBLES)) {
    B[[k]] <- if (k == "code_libre") gsub("\\n", "\n", m$code_libre, fixed = TRUE) else m[[k]]
  }
  if (!is.null(m$demarrage_python)) B$meta$demarrage_python <- m$demarrage_python
  if (!is.null(L$data)) B$data <- L$data
  if (!is.null(L$dico)) B$dico <- L$dico
  if (!is.null(L$dicos)) B$dicos <- L$dicos
  B
}

# Dictionnaires des autres tables du module : dictionnaires/<table>.csv, les
# lignes « # » du début décrivent la table. Liste nommée par table.
read_dictionaries <- function(dir) {
  fs <- sort(list.files(dir, pattern = "\\.csv$", full.names = TRUE))
  stats::setNames(lapply(fs, function(f) {
    lignes <- read_utf8(f)
    n <- match(FALSE, startsWith(lignes, "#"), nomatch = length(lignes) + 1) - 1
    list(nom = tools::file_path_sans_ext(basename(f)),
         description = paste(trimws(sub("^#", "", lignes[seq_len(n)])), collapse = " "),
         dico = read_dictionary(text = if (n) lignes[-seq_len(n)] else lignes))
  }), tools::file_path_sans_ext(basename(fs)))
}

# Tous les dictionnaires d'un module : la table principale, puis les tables
# complémentaires (extras:, sans fichier : noms et types des colonnes), puis
# les autres fichiers de dictionnaires/
module_dicos <- function(module, lang = langue()) {
  B <- info(module, lang)
  principal <- list(nom = B$objet, dico = B$dico,
                    description = tr("dico.intro", titre = B$titre, source = B$source, ligne = B$ligne))
  autres <- B$dicos
  for (x in names(B$dicos_auto)) if (is.null(autres[[x]]))
    autres[[x]] <- list(nom = x, description = "", dico = B$dicos_auto[[x]])
  ordre <- c(intersect(names(B$dicos_auto), names(autres)), setdiff(names(autres), names(B$dicos_auto)))
  c(stats::setNames(list(principal), B$objet), autres[setdiff(ordre, B$objet)])
}

# Fichier de contenu traduit, sinon français : list(path, traduit)
content_file <- function(module, rel, lang = langue()) {
  if (!identical(lang, LANGUE_SOURCE)) {
    p <- file.path(MODULES[[module]]$dir, lang, rel)
    if (file.exists(p)) return(list(path = p, traduit = TRUE))
  }
  list(path = file.path(MODULES[[module]]$dir, rel), traduit = identical(lang, LANGUE_SOURCE))
}

auto_dictionary <- function(d) {
  type <- vapply(d, function(x) {
    if (inherits(x, "Date")) "Date"
    else if (is.numeric(x)) "Numérique"
    else if (is.logical(x)) "Logique"
    else "Texte"
  }, "")
  data.frame(variable = names(d), libelle = "", type = unname(type),
             modalites = "", stringsAsFactors = FALSE, check.names = FALSE)
}

module_path <- function(module, ...) file.path(MODULES[[module]]$dir, ...)

# Objets R d'un module (nom = données), pour le bac à sable
module_datasets <- function(module) {
  c(stats::setNames(list(MODULES[[module]]$data), MODULES[[module]]$objet),
    MODULES[[module]]$extras_data)
}

modules_objets <- function() vapply(MODULES, `[[`, "", "objet")

# --- Réglages généraux (atelier.txt) -----------------------------------------
atelier_reglages <- function(app_dir = ".") {
  f <- file.path(app_dir, "atelier.txt")
  m <- if (file.exists(f)) read_kv(f) else list()
  langages <- tolower(trimws(strsplit(m$langages %||% "", ",")[[1]]))
  list(titre = m$titre %||% "Atelier R", icone = m$icone %||% "r-project",
       langages = langages[nzchar(langages)])
}

langages_actifs <- function() unique(vapply(MODULES, `[[`, "", "langage"))

# --- Tableaux de bord -----------------------------------------------------------
# modules/<id>/dashboard.R définit dashboard_ui(id) et dashboard_server(id) ;
# il est évalué dans un environnement propre, où MODULE décrit le module.
a_des_dashboards <- function() any(vapply(MODULES, function(B) !is.null(B$dash_env), TRUE))

load_dashboards <- function() {
  for (b in names(MODULES)) {
    f <- module_path(b, "dashboard.R")
    if (!file.exists(f)) next
    env <- new.env(parent = environment(load_dashboards))   # voit les fonctions de R/
    env$MODULE <- MODULES[[b]]
    for (e in parse(f, encoding = "UTF-8", keep.source = FALSE)) eval(e, envir = env)
    if (!is.function(env$dashboard_ui) || !is.function(env$dashboard_server))
      stop(f, " doit définir les fonctions dashboard_ui(id) et dashboard_server(id).")
    MODULES[[b]]$dash_env <<- env
  }
  invisible(NULL)
}

# --- Modules Python (exécutés dans le navigateur : www/python/) ----------------
est_python <- function(module) identical(MODULES[[module]]$langage, "python")
module_lang <- function(module) if (est_python(module)) "python" else "r"

# Libellé en tête des pages : l'objet R (BDD_NAIS) ou « Python · … »
module_kicker <- function(module) {
  if (!est_python(module)) return(info(module)$objet)
  lib <- info(module)$libelle
  if (grepl("python", lib, ignore.case = TRUE)) lib else paste("Python ·", lib)
}

py_resource <- function(module) paste0("pyfiles-", module)

# Sert au navigateur le dossier dossier_python de chaque module Python
register_python <- function() {
  for (b in names(MODULES)) {
    if (!est_python(b)) next
    dir <- module_path(b, MODULES[[b]]$dossier_python)
    if (dir.exists(dir)) shiny::addResourcePath(py_resource(b), normalizePath(dir))
  }
}

# Sert les dossiers images/ de chaque module (et de ses traductions)
images_resource <- function(module, lang = NULL) paste(c("images", module, lang), collapse = "-")

register_images <- function() {
  for (b in names(MODULES)) for (lang in c(list(NULL), as.list(names(LANGUES)))) {
    dir <- do.call(module_path, as.list(c(b, lang, "images")))
    if (dir.exists(dir)) shiny::addResourcePath(images_resource(b, lang), normalizePath(dir))
  }
}

# Adresse d'une image citée « images/x.png » dans un module : la version de la
# langue si elle existe, sinon la version française
image_url <- function(module, f, lang = langue()) {
  traduite <- !identical(lang, LANGUE_SOURCE) && file.exists(module_path(module, lang, "images", f))
  paste0(images_resource(module, if (traduite) lang), "/", utils::URLencode(f))
}

# Configuration lue par www/python/atelier_py.js : fichiers à copier et
# script de démarrage, par module
py_config <- function(lang = langue()) {
  conf <- list()
  for (b in names(MODULES)) {
    if (!est_python(b)) next
    dir <- module_path(b, MODULES[[b]]$dossier_python)
    files <- if (dir.exists(dir)) list.files(dir, recursive = TRUE) else character()
    conf[[b]] <- list(files = lapply(files, function(f)
      list(path = f, url = paste0(py_resource(b), "/", utils::URLencode(f)))),
      demarrage = info(b, lang)$meta$demarrage_python %||% "")
  }
  conf
}
