# ============================================================================
# ui_helpers.R — éléments d'interface partagés
# ============================================================================

# page_navbar() pour bslib < 0.9 (bg, inverse) et >= 0.9 (navbar_options)
atelier_page_navbar <- function(..., title, id, theme, header, window_title, lang = "fr") {
  args <- list(..., title = title, id = id, theme = theme, header = header,
               window_title = window_title, fillable = FALSE, lang = lang)
  if (utils::packageVersion("bslib") >= "0.9.0") {
    args$navbar_options <- bslib::navbar_options(bg = "#1f3a5f", theme = "dark",
                                                 underline = TRUE)
  } else {
    args$bg <- "#1f3a5f"
    args$inverse <- TRUE
  }
  do.call(bslib::page_navbar, args)
}

atelier_theme <- function() {
  bslib::bs_theme(
    version = 5,
    bg = "#fbfaf7",
    fg = "#1d2433",
    primary = "#1f3a5f",
    secondary = "#5d6b7e",
    success = "#3f7d4f",
    info = "#3b6ea5",
    warning = "#d9822b",
    danger = "#b5443b",
    base_font = bslib::font_collection("-apple-system", "BlinkMacSystemFont",
                                       "Segoe UI", "Roboto", "Helvetica Neue",
                                       "Arial", "sans-serif"),
    heading_font = bslib::font_collection("Charter", "Bitstream Charter",
                                          "Sitka Text", "Cambria", "Georgia",
                                          "serif"),
    code_font = bslib::font_collection("JetBrains Mono", "Cascadia Code",
                                       "Fira Code", "Consolas", "Menlo",
                                       "monospace"),
    "border-radius" = "0.5rem",
    "card-border-color" = "#e4e1d8",
    "card-cap-bg" = "#f4f2ec"
  )
}

# Bouton qui envoie le contenu de l'éditeur avec le clic : input[[id]]$code
ace_button <- function(id, editor_id, label, class = "btn-primary btn-sm") {
  tags$button(type = "button", id = id, class = paste("btn ace-send", class),
              `data-editor` = editor_id, `data-input` = id, label)
}

# Liste latérale (leçons, pistes, exercices) ; items : data.frame(id, num,
# label, sub, group[, status]). Chaque groupe est un thème rétractable : seul
# celui de l'entrée active est ouvert au départ, avec ceux de « ouverts ». Le
# navigateur retient ensuite, par « cle », ce qui est ouvert (atelier.js).
side_list <- function(input_id, items, active = NULL, cle = input_id, ouverts = character()) {
  bouton <- function(it) htmltools::tags$button(
    type = "button",
    class = paste("side-item", if (identical(it$id, active)) "active",
                  if ("status" %in% names(it)) paste0("st-", it$status)),
    onclick = sprintf("Shiny.setInputValue('%s', '%s', {priority: 'event'})", input_id, it$id),
    htmltools::span(class = "side-num", it$num),
    htmltools::span(class = "side-txt",
                    htmltools::span(class = "side-label", it$label),
                    if (nzchar(it$sub %||% "")) htmltools::span(class = "side-sub", it$sub)))
  htmltools::div(
    class = "side-list", `data-liste` = cle, `data-actif` = active,
    lapply(unique(items$group), function(g) {
      it <- items[items$group == g, , drop = FALSE]
      boutons <- lapply(seq_len(nrow(it)), function(i) bouton(it[i, , drop = FALSE]))
      if (!nzchar(g)) return(htmltools::tagList(boutons))
      htmltools::tags$details(
        class = "side-group", `data-groupe` = g,
        open = if (g %in% ouverts || any(it$id %in% active)) NA,
        htmltools::tags$summary(htmltools::span(class = "side-group-titre", g),
                                htmltools::span(class = "side-group-n", nrow(it))),
        boutons)
    })
  )
}

# Fenêtre « Dictionnaire des variables »
dico_modal <- function(module) {
  ds <- module_dicos(module)
  shiny::modalDialog(
    title = if (length(ds) == 1) tr("dico.titre", objet = ds[[1]]$nom) else tr("dico.titre_n", n = length(ds)),
    size = "l", easyClose = TRUE, footer = shiny::modalButton(tr("commun.fermer")),
    if (length(ds) == 1) dico_bloc(ds[[1]])
    else do.call(bslib::navset_pill, unname(lapply(ds, function(x)
      bslib::nav_panel(htmltools::tags$code(x$nom), htmltools::div(class = "pt-3", dico_bloc(x))))))
  )
}

# Description d'une table et tableau de ses variables
dico_bloc <- function(x) htmltools::tagList(
  if (nzchar(x$description)) htmltools::p(class = "text-muted", x$description),
  dico_table(x$dico))

# Tableau des variables (fenêtre « Dictionnaire » et syllabus)
dico_table <- function(d) {
  htmltools::tags$table(
    class = "table table-sm dico-table",
    htmltools::tags$thead(htmltools::tags$tr(
      htmltools::tags$th(tr("dico.variable")), htmltools::tags$th(tr("dico.contenu")),
      htmltools::tags$th(tr("dico.type")), htmltools::tags$th(tr("dico.modalites")))),
    htmltools::tags$tbody(lapply(seq_len(nrow(d)), function(i) {
      htmltools::tags$tr(
        htmltools::tags$td(htmltools::tags$code(d$variable[i])),
        htmltools::tags$td(d$libelle[i]),
        htmltools::tags$td(class = "text-muted", d$type[i]),
        htmltools::tags$td(d$modalites[i]))
    }))
  )
}

# Fenêtre « Fonctions autorisées »
fonctions_modal <- function() {
  boucles <- c("for", "function", "return", "break", "next")
  groupes <- stats::setNames(list(
    c(SANDBOX_ALLOWED$dplyr, SANDBOX_ALLOWED$tidyr),
    names(SANDBOX_WRAPPERS),
    boucles,
    SANDBOX_ALLOWED$lubridate,
    c(SANDBOX_ALLOWED$stringr, SANDBOX_ALLOWED$forcats),
    setdiff(c(SANDBOX_ALLOWED$base, SANDBOX_ALLOWED$stats, SANDBOX_ALLOWED$utils),
            c("(", "{", "<-", "=", "if", "[", "[[", "$", boucles)),
    SANDBOX_ALLOWED$graphics,
    c("ggplot", "aes", "geom_*", "stat_*", "scale_*", "labs",
      "theme_*", "facet_wrap", "facet_grid", "coord_*", "..."),
    SANDBOX_ALLOWED$scales,
    SANDBOX_ALLOWED$gt
  ), c(tr("fn.g_verbes"), tr("fn.g_jointures"), tr("fn.g_boucles"), tr("fn.g_dates"),
       tr("fn.g_texte"), tr("fn.g_base"), tr("fn.g_graphiques"), "ggplot2",
       tr("fn.g_echelles"), tr("fn.g_gt")))
  shiny::modalDialog(
    title = tr("fn.titre"),
    size = "l", easyClose = TRUE, footer = shiny::modalButton(tr("commun.fermer")),
    htmltools::p(htmltools::HTML(tr("fn.intro"))),
    lapply(names(groupes), function(g) {
      htmltools::tagList(
        htmltools::h6(class = "mt-3", g),
        htmltools::div(class = "fn-list",
                       lapply(sort(unique(groupes[[g]])), function(f) htmltools::tags$code(f)))
      )
    }),
    htmltools::div(class = "callout callout-piege mt-3",
                   htmltools::HTML(tr("fn.interdits")))
  )
}

# Tableau des objets d'un environnement de travail
env_objects_ui <- function(env) {
  nms <- sort(ls(env))
  if (!length(nms)) return(htmltools::p(class = "text-muted small", tr("objets.aucun")))
  htmltools::tags$table(
    class = "table table-sm env-table",
    htmltools::tags$tbody(lapply(nms, function(n) {
      obj <- get(n, envir = env)
      desc <- if (is.data.frame(obj)) {
        tr("objets.tableau", l = format(nrow(obj), big.mark = " "), c = ncol(obj))
      } else if (inherits(obj, "ggplot")) {
        tr("objets.ggplot")
      } else if (is.atomic(obj)) {
        sprintf("%s [%s]", class(obj)[1], format(length(obj), big.mark = " "))
      } else class(obj)[1]
      htmltools::tags$tr(htmltools::tags$td(htmltools::tags$code(n)),
                         htmltools::tags$td(class = "text-muted", desc))
    }))
  )
}

# Message « pas de contenu » (module sans cours, sans exercices…)
aucun_contenu <- function(titre, texte = NULL) {
  htmltools::div(class = "lesson-head",
                 htmltools::h2(titre),
                 if (!is.null(texte)) htmltools::p(class = "lead-sub", texte))
}

# Sélecteur de module : boutons jusqu'à trois modules, liste déroulante au-delà
module_selector <- function(input_id = "module") {
  ids <- names(MODULES)
  if (length(ids) <= 3) {
    shiny::radioButtons(
      input_id, NULL, inline = TRUE,
      choiceNames = lapply(ids, function(b) htmltools::tagList(shiny::icon(MODULES[[b]]$icone),
                                                               info(b)$libelle)),
      choiceValues = as.list(ids))
  } else {
    htmltools::div(class = "module-select",
                   shiny::selectInput(input_id, NULL, width = "200px",
                                      choices = stats::setNames(ids, vapply(ids, function(b) info(b)$libelle, ""))))
  }
}

# Fenêtre « Python dans l'atelier » (pendant de « Fonctions autorisées »)
python_modal <- function() {
  shiny::modalDialog(
    title = tr("py.titre"),
    size = "l", easyClose = TRUE, footer = shiny::modalButton(tr("commun.fermer")),
    htmltools::p(htmltools::HTML(tr("py.intro"))),
    htmltools::h6(class = "mt-3", tr("py.paquets")),
    htmltools::div(class = "fn-list", lapply(c("pandas", "numpy", "pyarrow", "duckdb", "matplotlib",
                                               "seaborn", "openpyxl", "datetime", "math", "pathlib"),
                                             htmltools::tags$code)),
    htmltools::h6(class = "mt-3", tr("py.fichiers")),
    htmltools::p(htmltools::HTML(tr("py.fichiers_texte"))),
    htmltools::div(class = "callout callout-piege mt-3",
                   htmltools::HTML(paste0("<p>", tr("py.attention"), "</p>")))
  )
}

# Adresse d'un fichier de www/ suivie d'une empreinte du code client : après
# une mise à jour, les navigateurs rechargent CSS et JS au lieu de leur cache.
ASSETS_VERSION <- local({
  f <- sort(list.files("www", pattern = "\\.(css|js|py)$", recursive = TRUE, full.names = TRUE))
  tmp <- tempfile(); writeLines(tools::md5sum(f), tmp)
  on.exit(unlink(tmp))
  substr(unname(tools::md5sum(tmp)), 1, 8)
})
asset <- function(f) paste0(f, "?v=", ASSETS_VERSION)

# Bouton de la barre du haut : icône et libellé (libellé masqué sur écran moyen)
bouton_nav <- function(id, ic, libelle, titre = libelle)
  shiny::actionButton(id, htmltools::tagList(shiny::icon(ic), htmltools::span(class = "btn-nav-txt", libelle)),
                      class = "btn-sm btn-nav", title = titre)
