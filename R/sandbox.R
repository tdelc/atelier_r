# ============================================================================
# sandbox.R — exécution sécurisée du code R des étudiants
#
# 1. liste blanche, vérifiée avant l'exécution (SANDBOX_ALLOWED) ;
# 2. environnement dont le parent est vide : seules les fonctions autorisées
#    et les données sont visibles ;
# 3. limites de taille et de temps (SANDBOX_LIMITS) ;
# 4. affichage échappé (render.R).
# Détails et déploiement : README, section « Sécurité du code exécuté ».
# ============================================================================

SANDBOX_LIMITS <- list(
  max_chars       = 8000,   # longueur du code
  max_exprs       = 80,     # nombre de commandes
  max_number      = 1e6,    # plus grand nombre écrit dans une fonction de SANDBOX_TAILLE
  max_seconds     = 15,     # temps de calcul
  max_lines       = 400,    # lignes affichées
  max_out_chars   = 60000,  # caractères affichés
  max_table_vars  = 2,      # variables dans table()
  max_plots       = 6,      # graphiques par exécution
  max_join_rows   = 50000,  # lignes de la base « de droite » d'une jointure
  max_viewer      = 4,      # résultats affichés dans le Viewer par exécution
  max_html_chars  = 400000  # taille du HTML d'un résultat du Viewer
)

# Fonctions dont un argument fixe une taille ou un nombre de tirages
SANDBOX_TAILLE <- c(":", "seq", "seq_len", "rep", "rep_len", "sample", "slice_sample", "sample_n",
                    "numeric", "integer", "character", "logical", "vector", "matrix", "array",
                    "replicate", "runif", "rnorm", "rbinom", "rpois", "expand_grid", "crossing")

# --- 1. Fonctions autorisées -----------------------------------------------------
# Le premier paquet l'emporte : `filter` et `lag` viennent de dplyr, pas de stats.

SANDBOX_ALLOWED <- list(
  dplyr = c(
    "filter", "select", "mutate", "transmute", "summarise", "summarize",
    "group_by", "ungroup", "count", "tally", "add_count", "n", "n_distinct",
    "arrange", "desc", "distinct", "rename", "relocate", "pull",
    "slice", "slice_head", "slice_tail", "slice_sample", "slice_min",
    "slice_max", "sample_n", "if_else", "case_when", "between", "lag", "lead",
    "row_number", "first", "last", "nth", "across", "everything",
    "starts_with", "ends_with", "contains", "matches", "where", "all_of",
    "any_of", "last_col", "coalesce", "na_if", "glimpse", "reframe",
    "cummean", "min_rank", "dense_rank", "percent_rank", "ntile", "near",
    "n_groups", "group_vars", "consecutive_id", "bind_rows", "join_by"
  ),
  tidyr     = c("pivot_wider", "pivot_longer", "replace_na", "drop_na", "fill",
                "separate", "unite"),
  tibble    = c("tibble", "as_tibble", "add_row"),
  lubridate = c("year", "month", "day", "wday", "yday", "week", "isoweek",
                "quarter", "ymd", "dmy", "make_date", "floor_date", "as_date", "now"),
  stringr   = c("str_detect", "str_sub", "str_replace", "str_replace_all",
                "str_to_upper", "str_to_lower", "str_length", "str_pad",
                "str_c", "str_starts", "str_ends", "str_to_title", "str_remove",
                "str_remove_all", "str_trim", "str_squish", "str_extract"),
  purrr     = c("map", "map_df", "map_dfr", "map_chr", "map_dbl", "map_int", "map_lgl"),
  # webscraping : read_html() lit les copies des pages (voir sandbox_read_html)
  rvest     = c("html_element", "html_elements", "html_text", "html_text2", "html_attr",
                "html_attrs", "html_table", "html_name", "html_children"),
  forcats   = c("fct_reorder", "fct_infreq", "fct_rev", "fct_relevel",
                "fct_recode", "fct_lump_n"),
  scales    = c("percent", "comma", "label_percent", "label_number",
                "label_comma"),
  magrittr  = c("%>%"),
  base = c(
    # opérateurs et syntaxe
    "(", "{", "+", "-", "*", "/", "^", "%%", "%/%", "==", "!=", "<", ">",
    "<=", ">=", "&", "|", "!", "&&", "||", "%in%", ":", "$", "[", "[[", "~",
    "<-", "=", "if",
    # boucles et fonctions (les boucles sont bornées par la limite de temps)
    "for", "function", "return", "break", "next",
    # calculs
    "c", "list", "mean", "min", "max", "sum", "prod", "range", "round",
    "signif", "floor", "ceiling", "trunc", "abs", "sqrt", "log", "log10",
    "log2", "exp", "cumsum", "cummax", "cummin", "diff", "rev", "sort",
    "order", "rank", "unique", "length", "nrow", "ncol", "dim", "names",
    "colnames", "table", "prop.table", "summary", "print",
    "is.na", "ifelse", "cut", "which", "which.max", "which.min", "any", "all",
    "is.numeric", "is.character", "is.logical", "is.factor", "is.null",
    "isTRUE", "isFALSE", "class", "nchar", "paste", "paste0", "toupper",
    "tolower", "substr", "trimws", "as.numeric", "as.integer",
    "as.character", "as.factor", "as.logical", "factor", "levels", "nlevels",
    "as.Date", "format", "colSums", "colMeans", "rowSums", "rowMeans",
    "seq_len", "seq_along", "setdiff", "intersect", "union", "unlist",
    "identity", "invisible", "set.seed", "sample", "tabulate", "character", "numeric"
  ),
  stats    = c("median", "sd", "var", "quantile", "weighted.mean", "cor",
               "IQR", "mad", "chisq.test", "t.test", "addmargins", "reorder"),
  utils    = c("head", "tail", "str"),
  graphics = c("hist", "barplot", "boxplot", "plot", "pie", "abline", "lines",
               "points", "legend", "title", "text", "par"),
  # affichés dans le Viewer ; ni gtsave() (fichier), ni html(), web_image(), local_image()
  gt       = c("gt", "tab_header", "tab_spanner", "tab_footnote",
               "tab_source_note", "tab_stubhead", "tab_row_group",
               "tab_options", "tab_style", "cols_label", "cols_align",
               "cols_hide", "cols_move", "cols_move_to_start", "cols_move_to_end",
               "cols_width", "cols_merge", "fmt_number", "fmt_integer",
               "fmt_percent", "fmt_currency", "fmt_date", "fmt_scientific",
               "sub_missing", "sub_zero", "data_color", "cell_text", "cell_fill",
               "cell_borders", "cells_body", "cells_column_labels",
               "cells_column_spanners", "cells_title", "cells_stub",
               "cells_row_groups", "md", "px", "pct", "opt_stylize",
               "opt_row_striping", "opt_align_table_header", "summary_rows",
               "grand_summary_rows", "row_group_order"),
  eurostat = c("search_eurostat", "label_eurostat", "get_eurostat"),
  giscoR   = c("gisco_get_nuts", "gisco_get_countries", "gisco_attributions"),
  grDevices= c("hcl.colors")
)

# ggplot2 : les fonctions exportées qui suivent ces motifs…
SANDBOX_GGPLOT_PATTERN <- paste0(
  "^(ggplot|aes|after_stat|after_scale|vars|labs|xlab|ylab|ggtitle|lims|",
  "xlim|ylim|annotate|margin|guides|geom_[a-z0-9_]+|stat_[a-z0-9_]+|",
  "scale_[a-z0-9_]+|theme(_[a-z]+)?|element_[a-z]+|facet_[a-z]+|",
  "unit|rel|",
  "coord_[a-z]+|position_[a-z]+|guide_[a-z]+)$"
)
# … sauf celles qui modifient l'état global ou écrivent des fichiers
SANDBOX_GGPLOT_EXCLUDE <- c("ggsave", "theme_set", "theme_update",
                            "theme_replace", "theme_get")

# Jointures protégées : table de droite limitée en taille, une ligne par clé
# (ou, avec relationship = "one-to-many", une ligne par clé à gauche)
sandbox_join <- function(fun, mutating = TRUE) {
  force(fun)
  function(x, y, ...) {
    if (is.data.frame(y) && nrow(y) > SANDBOX_LIMITS$max_join_rows)
      stop(sprintf("Dans l'atelier, la base de droite d'une jointure est limitée à %s lignes : elle doit être une petite table d'informations (une ligne par clé).",
                   format(SANDBOX_LIMITS$max_join_rows, big.mark = " ")), call. = FALSE)
    args <- list(...)
    if (mutating && !identical(args$relationship, "one-to-many")) {
      args$relationship <- NULL; args$relationship <- "many-to-one"
    }
    do.call(fun, c(list(x, y), args))
  }
}
# Webscraping sans Internet : read_html() lit les copies des pages d'un module
# (modules/<id>/pages/index.csv : url, fichier, capture) ou du HTML écrit dans
# le code. Toute autre adresse est refusée.
SANDBOX_PAGES <- new.env()

sandbox_pages_register <- function(dir) {
  idx <- utils::read.csv(file.path(dir, "index.csv"), stringsAsFactors = FALSE, encoding = "UTF-8")
  for (i in seq_len(nrow(idx)))
    assign(sub("/+$", "", idx$url[i]), list(url = idx$url[i], capture = idx$capture[i],
                                            fichier = normalizePath(file.path(dir, idx$fichier[i]))),
           envir = SANDBOX_PAGES)
}

sandbox_read_html <- function(x, ...) {
  if (inherits(x, "xml_node")) return(x)
  if (!is.character(x) || length(x) != 1 || is.na(x))
    stop("read_html() attend une adresse (un texte) ou du code HTML.", call. = FALSE)
  if (grepl("<", x, fixed = TRUE)) return(xml2::read_html(x))
  p <- SANDBOX_PAGES[[sub("/+$", "", trimws(x))]]
  if (is.null(p))
    stop(sprintf(paste("L'atelier n'a pas accès à Internet : read_html() y lit des copies des pages du cours,",
                       "et « %s » n'en fait pas partie. La liste : pages_disponibles()."), x), call. = FALSE)
  xml2::read_html(p$fichier, encoding = "UTF-8")
}

sandbox_pages_disponibles <- function() {
  p <- as.list(SANDBOX_PAGES)
  tibble::tibble(url = vapply(p, `[[`, "", "url"), capture = vapply(p, `[[`, "", "capture")) |>
    dplyr::distinct() |> dplyr::arrange(url)
}

SANDBOX_WRAPPERS <- list(
  read_html  = sandbox_read_html,
  pages_disponibles = sandbox_pages_disponibles,
  # pas d'attente : les pages sont des copies, et le calcul est limité à 15 s
  Sys.sleep  = function(time) invisible(NULL),
  left_join  = sandbox_join(dplyr::left_join),
  inner_join = sandbox_join(dplyr::inner_join),
  right_join = sandbox_join(dplyr::right_join),
  full_join  = sandbox_join(dplyr::full_join),
  semi_join  = sandbox_join(dplyr::semi_join, mutating = FALSE),
  anti_join  = sandbox_join(dplyr::anti_join, mutating = FALSE)
)

# Présentes pour le fonctionnement interne de R (t.test() appelle
# stats::model.frame), mais refusées dans le code de l'étudiant
SANDBOX_INTERNAL <- c("::")

# Valeurs disponibles (pas des fonctions)
SANDBOX_VALUES <- list(T = TRUE, F = FALSE, pi = pi, LETTERS = LETTERS,
                       letters = letters, month.name = month.name,
                       month.abb = month.abb)

# Un texte qui nomme une fonction non autorisée est refusé
# (stat_summary(fun = "system") appellerait la fonction)
SANDBOX_STRING_NAMESPACES <- c("base", "utils", "stats", "methods", "tools",
                               "parallel", "grDevices")
# … sauf ces valeurs courantes d'arguments (position = "stack", method = "lm"…)
SANDBOX_BENIGN_STRINGS <- c(
  "identity", "date", "t", "c", "stack", "jitter", "density", "smooth", "lm",
  "loess", "glm", "mode", "rank", "order", "sort", "rev", "scale", "split",
  "merge", "unique", "table", "sample", "character", "numeric", "integer",
  "logical", "double", "list", "factor", "complex", "gray", "grey", "rgb",
  "hcl", "rainbow", "colors", "colours", "dimnames", "names", "levels",
  "row", "col", "max", "min", "mean", "median", "sum", "sd", "var", "range",
  "summary", "trunc", "round", "nlevels", "weekdays", "months", "quarters",
  "julian", "match", "within", "subset", "transform", "replace", "rev",
  "append", "D", "I", "pi", "nlm", "step", "time", "start", "end",
  "frequency", "window", "update", "offset", "weights", "fitted", "terms",
  "formula", "family", "power", "poly", "spline", "line", "plot", "text",
  "box", "title", "points", "lines", "legend", "image", "contour", "abline",
  "polygon", "segments", "arrows", "rect", "symbols", "grid", "axis",
  "barplot", "boxplot", "hist", "pie", "cm"
)
# … et ceux-là sont toujours refusés
SANDBOX_FORBIDDEN_STRINGS <- c(
  "system", "system2", "shell", "shell.exec", "eval", "evalq", "parse",
  "deparse", "get", "get0", "mget", "assign", "source", "sys.source",
  "do.call", "match.fun", "Recall", "readRDS", "saveRDS", "load", "save",
  "unlink", "file.remove", "file", "url", "readLines", "writeLines",
  "readline", "scan", "sink", "setwd", "library", "require",
  "loadNamespace", "requireNamespace", "attach", "environment",
  "as.environment", "globalenv", "emptyenv", "new.env", "sys.call",
  "sys.function", "parent.frame", "parent.env", "body", "formals", "rm",
  "q", "quit", "Sys.setenv", "Sys.getenv", "Sys.time", "pdf", "png",
  "jpeg", "svg", "bmp", "tiff", "dev.off", "options", "on.exit",
  "getNamespace", "asNamespace", "dyn.load", "browseURL", "download.file",
  "pipe", "fifo", "socketConnection", "gzfile", "bzfile", "xzfile",
  "write.csv", "write.table", "read.csv", "read.table", "list.files",
  "dir", "file.exists", "Sys.chmod", "invokeRestart", "reg.finalizer",
  "trace", "untrace", "debug", "browser", "lockBinding", "unlockBinding",
  "makeActiveBinding", "ggsave", "theme_set", "theme_update"
)

# --- Environnement des fonctions (construit une fois, verrouillé) ------------------

sandbox_ggplot_names <- function() {
  gg <- getNamespaceExports("ggplot2")
  setdiff(gg[grepl(SANDBOX_GGPLOT_PATTERN, gg)], SANDBOX_GGPLOT_EXCLUDE)
}

sandbox_function_names <- function() {
  sort(unique(c(unlist(SANDBOX_ALLOWED, use.names = FALSE), sandbox_ggplot_names(),
                names(SANDBOX_WRAPPERS))))
}

sandbox_build_funs_env <- function() {
  env <- new.env(parent = emptyenv())
  lst <- c(SANDBOX_ALLOWED, list(ggplot2 = sandbox_ggplot_names()))
  manquantes <- character()   # fonction -> paquet absent ou trop ancien

  for (pkg in names(lst)) {
    for (fn in lst[[pkg]]) {
      if (exists(fn, envir = env, inherits = FALSE)) next
      obj <- tryCatch(getExportedValue(pkg, fn), error = function(e) NULL)
      if (is.null(obj) && pkg == "base") obj <- get0(fn, envir = baseenv())
      if (is.null(obj)) {
        manquantes[fn] <- pkg
        next
      }
      assign(fn, obj, envir = env)
    }
  }
  for (fn in names(SANDBOX_WRAPPERS)) assign(fn, SANDBOX_WRAPPERS[[fn]], envir = env)
  for (fn in SANDBOX_INTERNAL) assign(fn, get(fn, envir = baseenv()), envir = env)
  for (nm in names(SANDBOX_VALUES)) assign(nm, SANDBOX_VALUES[[nm]], envir = env)

  lockEnvironment(env, bindings = TRUE)
  if (length(manquantes)) {
    paquets <- unique(manquantes)
    warning("Bac à sable : paquet(s) absent(s) ou trop ancien(s) : ", paste(paquets, collapse = ", "),
            " (", paste(names(manquantes), collapse = ", "), "). Installez-les : install.packages(c(",
            paste0('"', paquets, '"', collapse = ", "), ")), puis relancez l'application.", call. = FALSE)
  }
  attr(env, "manquantes") <- manquantes
  env
}

# Noms de fonctions dont l'apparition dans un texte est refusée
sandbox_suspicious_strings <- function(allowed) {
  nms <- unlist(lapply(SANDBOX_STRING_NAMESPACES, function(ns) {
    e <- asNamespace(ns)
    n <- ls(e, all.names = FALSE)
    n[vapply(n, function(x) is.function(get(x, envir = e)), logical(1))]
  }), use.names = FALSE)
  susp <- setdiff(unique(nms), c(allowed, SANDBOX_BENIGN_STRINGS))
  unique(c(susp, SANDBOX_FORBIDDEN_STRINGS))
}

SANDBOX <- new.env()
sandbox_init <- function() {
  SANDBOX$funs_env   <- sandbox_build_funs_env()
  SANDBOX$allowed    <- sandbox_function_names()
  SANDBOX$suspicious <- sandbox_suspicious_strings(SANDBOX$allowed)
  invisible(SANDBOX)
}

# --- 2. Analyse du code avant exécution ---------------------------------------

# Arguments d'un appel, sans les arguments vides (« f(x, ) », « x[, 1] ») :
# une variable qui en reçoit un ne peut pas être lue
call_args <- function(e) {
  l <- as.list(e)[-1]
  l[!vapply(seq_along(l), function(i) identical(l[[i]], quote(expr = )), TRUE)]
}

# Fonctions créées par l'étudiant (dans le code ou déjà dans son
# environnement) : autorisées, leur corps étant lui-même contrôlé
sandbox_user_functions <- function(exprs, env = NULL) {
  found <- character()
  look <- function(e) {
    if (!is.call(e)) return(invisible())
    if (is.symbol(e[[1]]) && as.character(e[[1]]) %in% c("<-", "=") &&
        length(e) == 3 && is.symbol(e[[2]]) && is.call(e[[3]]) &&
        identical(e[[3]][[1]], as.symbol("function")))
      found <<- c(found, as.character(e[[2]]))
    for (a in call_args(e)) if (is.call(a)) look(a)
  }
  for (ex in exprs) look(ex)
  if (!is.null(env)) {
    for (n in ls(env)) {
      obj <- get(n, envir = env)
      if (is.function(obj) && !is.primitive(obj) && identical(environment(obj), env))
        found <- c(found, n)
    }
  }
  unique(found)
}

# Nom d'une fonction récursive (directement ou non), ou NULL : une récursion
# infinie ferait planter l'affichage des erreurs
sandbox_recursive <- function(exprs, env = NULL) {
  bodies <- list()
  grab <- function(e) {
    if (!is.call(e)) return(invisible())
    if (is.symbol(e[[1]]) && as.character(e[[1]]) %in% c("<-", "=") && length(e) == 3 &&
        is.symbol(e[[2]]) && is.call(e[[3]]) && identical(e[[3]][[1]], as.symbol("function")))
      bodies[[as.character(e[[2]])]] <<- e[[3]][[3]]
    for (a in call_args(e)) if (is.call(a)) grab(a)
  }
  for (ex in exprs) grab(ex)
  if (!is.null(env)) for (n in setdiff(sandbox_user_functions(list(), env), names(bodies)))
    bodies[[n]] <- body(get(n, envir = env))
  if (!length(bodies)) return(NULL)
  calls_in <- function(e) {
    if (is.call(e)) {
      h <- if (is.symbol(e[[1]])) as.character(e[[1]]) else character()
      c(h, unlist(lapply(call_args(e), calls_in)))
    } else character()
  }
  graph <- lapply(bodies, function(b) intersect(unique(calls_in(b)), names(bodies)))
  for (start in names(graph)) {
    seen <- character(); todo <- graph[[start]]
    while (length(todo)) {
      n <- todo[1]; todo <- todo[-1]
      if (n == start) return(start)
      if (!n %in% seen) { seen <- c(seen, n); todo <- c(todo, graph[[n]]) }
    }
  }
  NULL
}

# Messages de refus (vide : code accepté)
sandbox_check <- function(code, env = NULL) {
  lim <- SANDBOX_LIMITS
  if (!is.character(code) || length(code) != 1) return("Code invalide.")
  if (nchar(code) > lim$max_chars)
    return(sprintf("Le code est trop long (%d caractères, maximum %d).",
                   nchar(code), lim$max_chars))

  exprs <- tryCatch(parse(text = code, keep.source = FALSE),
                    error = function(e) e)
  if (inherits(exprs, "error"))
    return(paste0("Erreur de syntaxe : ", sandbox_syntax_message(exprs)))
  if (length(exprs) > lim$max_exprs)
    return(sprintf("Trop de commandes (%d, maximum %d).",
                   length(exprs), lim$max_exprs))

  problems <- character()
  add <- function(msg) problems <<- c(problems, msg)
  allowed <- c(SANDBOX$allowed, sandbox_user_functions(exprs, env))
  is_empty <- function(x) identical(x, quote(expr = ))

  walk <- function(e, taille = FALSE) {
    if (is.call(e)) {
      head <- e[[1]]
      if (!is.symbol(head)) {
        add("Forme d'appel non autorisée : appelez les fonctions directement par leur nom.")
      } else {
        fn <- as.character(head)
        if (fn %in% c("::", ":::")) {
          add(sprintf("L'opérateur %s n'est pas utilisé dans l'atelier : les paquets sont déjà chargés, écrivez directement le nom de la fonction.", fn))
        } else if (fn %in% c("<<-", "->>")) {
          add("L'opérateur <<- n'est pas autorisé : utilisez <-.")
        } else if (fn %in% c("library", "require", "install.packages")) {
          add(sprintf("%s() n'est pas nécessaire ici : tous les paquets du cours (tidyverse, ggplot2) sont déjà chargés.", fn))
        } else if (fn %in% c("setwd", "read_csv", "read_csv2", "read.csv", "read_delim")) {
          add(sprintf("%s() n'est pas utilisable dans l'atelier : les données (%s) sont déjà chargées.", fn,
                      if (exists("MODULES") && length(MODULES)) paste(modules_objets(), collapse = ", ") else "BDD_…"))
        } else if (fn %in% c("while", "repeat")) {
          add(sprintf("La boucle %s n'est pas autorisée dans l'atelier : utilisez une boucle for, dont le nombre de tours est connu.", fn))
        } else if (fn %in% names(attr(SANDBOX$funs_env, "manquantes"))) {
          pkg <- attr(SANDBOX$funs_env, "manquantes")[[fn]]
          add(sprintf(paste("%s() vient du paquet %s, qui n'est pas installé (ou est trop ancien) sur le serveur de",
                            "l'atelier. À installer par l'administrateur·rice : install.packages(\"%s\")."), fn, pkg, pkg))
        } else if (!fn %in% allowed) {
          add(sprintf("La fonction %s() n'est pas disponible dans l'atelier (voir la liste des fonctions autorisées).", fn))
        } else {
          # règles particulières
          if (fn %in% c("<-", "=") && length(e) == 3 && !is.symbol(e[[2]]))
            add("Seule l'écriture NOM <- valeur est autorisée. Pour modifier une colonne, utilisez mutate().")
          if (fn == "table") {
            nm <- names(e); if (is.null(nm)) nm <- rep("", length(e))
            n_vars <- sum(nm[-1] == "")
            if (n_vars > SANDBOX_LIMITS$max_table_vars)
              add(sprintf("table() est limité à %d variables dans l'atelier : utilisez group_by() + count().",
                          SANDBOX_LIMITS$max_table_vars))
          }
        }
      }
      taille <- taille || (is.symbol(head) && as.character(head) %in% SANDBOX_TAILLE)
      args <- as.list(e)[-1]
      for (i in seq_along(args)) {
        if (is_empty(args[[i]])) next
        walk(args[[i]], taille)
      }
    } else if (is.character(e)) {
      bad <- e[e %in% SANDBOX$suspicious | grepl("::", e, fixed = TRUE)]
      if (length(bad))
        add(sprintf("Le texte \"%s\" désigne une fonction non autorisée.", bad[1]))
    } else if (is.numeric(e) && taille) {
      if (any(abs(e) > SANDBOX_LIMITS$max_number, na.rm = TRUE))
        add(sprintf("Les tailles et nombres de tirages supérieurs à %s ne sont pas autorisés dans l'atelier.",
                    format(SANDBOX_LIMITS$max_number, big.mark = " ", scientific = FALSE)))
    } else if (is.pairlist(e)) {
      for (i in seq_along(e)) if (!is_empty(e[[i]])) walk(e[[i]])
    }
    invisible(NULL)
  }
  for (ex in exprs) walk(ex)
  rec <- sandbox_recursive(exprs, env)
  if (!is.null(rec))
    add(sprintf("La fonction %s() s'appelle elle-même (récursion) : ce n'est pas autorisé dans l'atelier. Utilisez une boucle for.", rec))
  unique(problems)
}

sandbox_syntax_message <- function(err) {
  msg <- conditionMessage(err)
  msg <- sub("^<text>:", "ligne ", msg)
  hint <- ""
  if (grepl("unexpected end of input", msg))
    hint <- " — il manque probablement une parenthèse fermante ) ou un guillemet."
  else if (grepl("unexpected symbol", msg))
    hint <- " — il manque peut-être une virgule, un |> ou un opérateur entre deux mots."
  else if (grepl("unexpected '\\)'", msg))
    hint <- " — il y a une parenthèse fermante en trop."
  else if (grepl("unexpected '='", msg))
    hint <- " — pour tester une égalité, écrivez == (deux signes égal)."
  else if (grepl("unexpected string constant", msg))
    hint <- " — il manque peut-être une virgule avant ce texte."
  else if (grepl("unexpected input", msg))
    hint <- " — un caractère n'est pas reconnu (guillemets typographiques « » ou ’ ?)."
  paste0(msg, hint)
}

# --- 3. Exécution ---------------------------------------------------------------

# Nouvel environnement de travail, avec les données demandées
sandbox_new_env <- function(datasets = list()) {
  env <- new.env(parent = SANDBOX$funs_env)
  for (nm in names(datasets)) assign(nm, datasets[[nm]], envir = env)
  env
}

# Traduction des erreurs les plus fréquentes
sandbox_error_hint <- function(msg) {
  if (grepl("reached (elapsed|CPU) time limit", msg))
    return(sprintf("Calcul interrompu : il a dépassé %d secondes.", SANDBOX_LIMITS$max_seconds))
  m <- regmatches(msg, regexec("object '([^']+)' not found", msg))[[1]]
  if (length(m) == 2)
    return(sprintf("L'objet ou la colonne « %s » est introuvable. Vérifiez l'orthographe (R distingue majuscules et minuscules) et que la variable a bien été créée (avec <- pour la conserver).", m[2]))
  m <- regmatches(msg, regexec("could not find function \"([^\"]+)\"", msg))[[1]]
  if (length(m) == 2)
    return(sprintf("La fonction %s() n'existe pas ou n'est pas disponible dans l'atelier.", m[2]))
  if (grepl("non-numeric argument", msg))
    return("Un calcul porte sur du texte : vérifiez le type de la colonne (glimpse) et les guillemets.")
  if (grepl("Column `([^`]+)` doesn't exist", msg) || grepl("doesn't exist", msg))
    return("Une colonne citée n'existe pas dans le tableau à cette étape. Vérifiez son nom, et qu'elle n'a pas disparu après un summarise() ou un select().")
  if (grepl("must be size", msg))
    return("Le résultat d'un calcul n'a pas la bonne longueur : dans mutate(), le calcul doit donner une valeur par ligne ; dans summarise(), une valeur par groupe.")
  if (grepl("Values from .* are not uniquely identified", msg))
    return("pivot_wider() trouve plusieurs valeurs pour une même case : gardez seulement trois colonnes avant de pivoter (select), ou résumez d'abord avec summarise().")
  if (grepl("must match at most 1 row in `y`", msg))
    return("La base de droite contient plusieurs lignes pour une même clé de jointure. Elle doit avoir une seule ligne par clé : vérifiez avec count(CLE) |> filter(n > 1). Si c'est la base de gauche qui a une seule ligne par clé, ajoutez relationship = \"one-to-many\".")
  if (grepl("unused argument", msg))
    return("Un argument n'est pas reconnu par la fonction : vérifiez son nom et la position des parenthèses.")
  if (grepl("argument is not numeric or logical", msg))
    return("La fonction attend des nombres : la colonne est peut-être du texte.")
  ""
}

clip_text <- function(x, max_lines, max_chars) {
  lines <- strsplit(x, "\n", fixed = TRUE)[[1]]
  cut <- FALSE
  if (length(lines) > max_lines) { lines <- lines[seq_len(max_lines)]; cut <- TRUE }
  out <- paste(lines, collapse = "\n")
  if (nchar(out) > max_chars) { out <- substr(out, 1, max_chars); cut <- TRUE }
  list(text = out, cut = cut)
}

# Exécute du code dans `env` : list(ok, blocked (refus, rien n'est exécuté),
# items (source, output, plot, html, message, warning, error), value (dernière
# valeur), seconds)
sandbox_run <- function(code, env, check = TRUE, plot_width = 7,
                        plot_height = 4.2) {
  code <- gsub("\r\n?", "\n", code)
  # guillemets typographiques collés depuis un traitement de texte
  code <- chartr("“”‘’", "\"\"''", code)

  if (check) {
    probs <- sandbox_check(code, env)
    if (length(probs))
      return(list(ok = FALSE, blocked = probs, items = list(), value = NULL,
                  seconds = 0, code = code))
  }
  if (!nzchar(trimws(code)))
    return(list(ok = TRUE, blocked = character(), items = list(),
                value = NULL, seconds = 0))

  last <- new.env()
  last$value <- NULL
  last$n_plots <- 0L
  handler <- evaluate::new_output_handler(
    value = function(x, visible) {
      last$value <- x
      if (!visible) return(invisible(NULL))
      # objet du Viewer (tableau gt) : son HTML prend place parmi les sorties
      html <- viewer_html(x)
      if (!is.null(html)) return(structure(list(html = html), class = "atelier_html"))
      print(x)
    }
  )

  old_opt <- options(width = 92, cli.num_colors = 1, crayon.enabled = FALSE,
                     pillar.subtle = FALSE, dplyr.summarise.inform = FALSE,
                     warn = 1, digits = 7, OutDec = ".")
  on.exit(options(old_opt), add = TRUE)

  t0 <- Sys.time()
  setTimeLimit(cpu = SANDBOX_LIMITS$max_seconds,
               elapsed = SANDBOX_LIMITS$max_seconds, transient = TRUE)
  on.exit(setTimeLimit(cpu = Inf, elapsed = Inf, transient = FALSE), add = TRUE)

  res <- tryCatch(
    evaluate::evaluate(code, envir = env, stop_on_error = 1L,
                       new_device = TRUE, output_handler = handler,
                       keep_warning = TRUE, keep_message = TRUE),
    error = function(e) list(e)
  )
  setTimeLimit(cpu = Inf, elapsed = Inf, transient = FALSE)
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))

  items <- list()
  n_lines <- 0; n_chars <- 0; clipped <- FALSE; ok <- TRUE; n_plots <- 0
  n_viewer <- 0
  for (r in res) {
    if (inherits(r, "source")) {
      items[[length(items) + 1]] <- list(type = "source", text = sub("\n$", "", r$src))
    } else if (is.character(r)) {
      if (clipped) next
      cl <- clip_text(r, SANDBOX_LIMITS$max_lines - n_lines,
                      SANDBOX_LIMITS$max_out_chars - n_chars)
      n_lines <- n_lines + length(strsplit(cl$text, "\n")[[1]])
      n_chars <- n_chars + nchar(cl$text)
      items[[length(items) + 1]] <- list(type = "output", text = sub("\n$", "", cl$text))
      if (cl$cut) {
        clipped <- TRUE
        items[[length(items) + 1]] <- list(type = "message",
          text = "Affichage tronqué : le résultat est trop long. Utilisez head(), print(n = …) ou un filtre.")
      }
    } else if (inherits(r, "atelier_html")) {
      n_viewer <- n_viewer + 1
      if (n_viewer > SANDBOX_LIMITS$max_viewer) next
      if (nchar(r$html) > SANDBOX_LIMITS$max_html_chars) {
        items[[length(items) + 1]] <- list(type = "message",
          text = "Le tableau est trop grand pour être affiché : gardez moins de lignes (head(), filter()) avant gt().")
      } else {
        items[[length(items) + 1]] <- list(type = "html", html = r$html)
      }
    } else if (inherits(r, "recordedplot")) {
      n_plots <- n_plots + 1
      if (n_plots > SANDBOX_LIMITS$max_plots) next
      img <- tryCatch(plot_to_base64(r, plot_width, plot_height),
                      error = function(e) NULL)
      if (!is.null(img)) items[[length(items) + 1]] <- list(type = "plot", src = img)
    } else if (inherits(r, "error")) {
      ok <- FALSE
      msg <- conditionMessage(r)
      items[[length(items) + 1]] <- list(type = "error", text = clean_condition(msg),
                                         hint = sandbox_error_hint(msg))
    } else if (inherits(r, "warning")) {
      items[[length(items) + 1]] <- list(type = "warning",
                                         text = clean_condition(conditionMessage(r)))
    } else if (inherits(r, "message")) {
      items[[length(items) + 1]] <- list(type = "message",
                                         text = sub("\n$", "", clean_condition(conditionMessage(r))))
    }
  }
  list(ok = ok, blocked = character(), items = items, value = last$value,
       seconds = secs)
}

clean_condition <- function(x) {
  x <- gsub("\033\\[[0-9;]*m", "", x)   # codes couleur
  x <- gsub("ℹ", "i", x)
  x
}

plot_to_base64 <- function(rec, width = 7, height = 4.2, res = 110) {
  f <- tempfile(fileext = ".png")
  on.exit(unlink(f), add = TRUE)
  type <- if (capabilities("cairo")) "cairo" else NULL
  args <- list(filename = f, width = width, height = height, units = "in",
               res = res, bg = "white")
  if (!is.null(type)) args$type <- type
  do.call(grDevices::png, args)
  ok <- tryCatch({ grDevices::replayPlot(rec); TRUE },
                 error = function(e) FALSE, finally = grDevices::dev.off())
  if (!ok) return(NULL)
  paste0("data:image/png;base64,",
         jsonlite::base64_enc(readBin(f, "raw", file.info(f)$size)))
}
