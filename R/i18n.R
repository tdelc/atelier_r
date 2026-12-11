# ============================================================================
# i18n.R — langues de l'interface (i18n/interface.csv : cle,fr,nl,en).
# tr("cours.n_cartes", n = 3) remplace {n} ; un texte manquant s'affiche en français.
# La langue vient de l'adresse (?lang=nl). Contenus traduits : voir data.R.
# ============================================================================

LANGUES <- c(fr = "Français", nl = "Nederlands", en = "English")
LANGUE_SOURCE <- "fr"

.i18n <- new.env()
.i18n$lang <- LANGUE_SOURCE        # langue de l'interface en construction
.i18n$table <- NULL

load_i18n <- function(path = "i18n/interface.csv") {
  t <- utils::read.csv(path, stringsAsFactors = FALSE, encoding = "UTF-8",
                       fileEncoding = "UTF-8", check.names = FALSE, na.strings = character())
  dup <- t$cle[duplicated(t$cle)]
  if (length(dup)) stop("Clés en double dans ", path, " : ", paste(dup, collapse = ", "))
  .i18n$table <- lapply(stats::setNames(names(LANGUES), names(LANGUES)), function(l)
    if (l %in% names(t)) stats::setNames(t[[l]], t$cle) else character())
  invisible(t)
}

langue_valide <- function(x) {
  x <- tolower(x %||% "")
  if (length(x) && x %in% names(LANGUES)) x else LANGUE_SOURCE
}

# Langue d'une adresse (« ?lang=nl »)
langue_requete <- function(query_string) {
  langue_valide(shiny::parseQueryString(query_string %||% "")$lang)
}

# Langue de la session, sinon de l'interface en construction
langue <- function() {
  s <- shiny::getDefaultReactiveDomain()
  l <- if (!is.null(s)) s$userData$lang else NULL
  l %||% .i18n$lang
}

avec_langue <- function(lang, expr) {
  ancien <- .i18n$lang
  .i18n$lang <- lang
  on.exit(.i18n$lang <- ancien)
  force(expr)
}

# Texte d'une clé ; {nom} est remplacé par l'argument nom
# .cle : un argument nommé c ou cl (« {c} ») ne doit pas être pris pour la clé
tr <- function(.cle, ..., lang = langue()) {
  cle <- .cle
  if (is.null(.i18n$table)) load_i18n()
  txt <- .i18n$table[[lang]][cle]
  if (is.null(txt) || is.na(txt) || !nzchar(txt)) txt <- .i18n$table[[LANGUE_SOURCE]][cle]
  if (is.null(txt) || is.na(txt)) {
    warning("Texte d'interface inconnu : ", cle)
    return(cle)
  }
  vals <- list(...)
  for (n in names(vals)) txt <- gsub(paste0("{", n, "}"), vals[[n]], txt, fixed = TRUE)
  unname(txt)
}

# Textes des clés « js.* » ou « py.* », envoyés au navigateur
tr_prefixe <- function(prefixe, lang = langue()) {
  if (is.null(.i18n$table)) load_i18n()
  cles <- names(.i18n$table[[LANGUE_SOURCE]])
  cles <- cles[startsWith(cles, prefixe)]
  stats::setNames(lapply(cles, tr, lang = lang), cles)
}

# Liens « ?lang=xx » de la barre du haut
langue_selecteur <- function(lang = langue()) {
  htmltools::div(
    class = "lang-select",
    lapply(names(LANGUES), function(l)
      htmltools::tags$a(href = paste0("?lang=", l), class = paste("lang-link", if (l == lang) "active"),
                        title = LANGUES[[l]], hreflang = l, `data-lang` = l, toupper(l))))
}
