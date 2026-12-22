# ============================================================================
# mod_cours.R — volet COURS : les leçons, carte par carte
#
# Le code R d'une leçon est exécuté une fois (bac à sable), à la première
# ouverture, puis le rendu est gardé pour toutes les sessions. Le code Python
# s'exécute dans le navigateur, qui remplit les emplacements <div class="py-out">.
# ============================================================================

COURS <- new.env()       # leçons lues, par module et langue
COURS_CACHE <- new.env() # HTML des cartes, par langue, module et leçon

# Leçons d'un module dans une langue : une leçon traduite remplace la leçon
# française du même nom ($traduit) ; l'ordre est celui des fichiers français.
cours_de <- function(module, lang = langue()) {
  key <- paste(module, lang)
  if (is.null(COURS[[key]])) {
    fr <- read_course(module_path(module, "cours"))
    for (id in names(fr)) fr[[id]]$traduit <- identical(lang, LANGUE_SOURCE)
    d <- module_path(module, lang, "cours")
    if (!identical(lang, LANGUE_SOURCE) && dir.exists(d)) {
      trad <- read_course(d)
      for (id in intersect(names(fr), names(trad))) {
        fr[[id]] <- trad[[id]]
        fr[[id]]$traduit <- TRUE
      }
    }
    COURS[[key]] <- fr
  }
  COURS[[key]]
}

load_cours <- function() {
  for (b in names(MODULES)) for (l in names(LANGUES)) cours_de(b, l)
}

py_lesson_key <- function(module, lesson, lang = langue()) paste("cours", lang, module, lesson$id, sep = "/")

# Blocs Python à exécuter, dans l'ordre des emplacements py-out
py_lesson_chunks <- function(lesson) {
  segs <- unlist(lapply(lesson$cards, `[[`, "segments"), recursive = FALSE)
  segs <- Filter(function(s) s$type == "code" && s$mode != "norun", segs)
  lapply(segs, function(s) list(code = s$code, mode = s$mode))
}

# --- Diapositives : « format: slide » (carte) ou « format: slides » (leçon) ----
est_diaporama <- function(card, lesson) {
  f <- tolower(card$meta$format %||% lesson$format %||% "")
  f %in% c("slide", "slides", "diapo", "diapos")
}

# Segments d'une carte répartis en diapositives (séparateur : ligne « --- »)
slide_frames <- function(segments) {
  frames <- list(list()); cur <- 1
  for (s in segments) {
    if (s$type != "text") { frames[[cur]][[length(frames[[cur]]) + 1]] <- s; next }
    lines <- strsplit(s$md, "\n", fixed = TRUE)[[1]]
    sep <- grepl("^---\\s*$", lines)
    morceaux <- split(lines[!sep], cumsum(sep)[!sep])
    for (k in seq_len(max(cumsum(sep)) + 1) - 1) {
      if (k > 0) { cur <- cur + 1; frames[[cur]] <- list() }
      md <- paste(morceaux[[as.character(k)]] %||% character(), collapse = "\n")
      if (nzchar(trimws(md)))
        frames[[cur]][[length(frames[[cur]]) + 1]] <- list(type = "text", md = md)
    }
  }
  Filter(length, frames)
}

render_slides <- function(frames, render_segment) {
  n <- length(frames)
  sections <- lapply(seq_len(n), function(i)
    htmltools::tags$section(class = paste("slide-frame", if (i == 1) "active"),
                            htmltools::div(class = "slide-inner", lapply(frames[[i]], render_segment))))
  btn <- function(action, ic, titre, ...) htmltools::tags$button(
    type = "button", class = "btn btn-sm slide-btn", `data-slide` = action, title = titre,
    shiny::icon(ic), ...)
  htmltools::div(
    class = "slide-deck", tabindex = "-1",
    htmltools::div(class = "slide-stage", sections),
    htmltools::div(class = "slide-controls",
                   btn("prev", "chevron-left", tr("diapo.precedente")),
                   htmltools::span(class = "slide-count", sprintf("1 / %d", n)),
                   btn("next", "chevron-right", tr("diapo.suivante")),
                   htmltools::div(class = "slide-bar", htmltools::div(class = "slide-bar-fill",
                                                                      style = sprintf("width:%.1f%%", 100 / n))),
                   btn("notes", "comment", tr("diapo.notes_aide"), " ", tr("diapo.notes")),
                   btn("plein", "expand", tr("diapo.plein_ecran"))))
}

# HTML de chaque carte d'une leçon
render_lesson <- function(module, lesson, lang = langue()) {
  key <- paste(lang, module, lesson$id, sep = "/")
  if (!is.null(COURS_CACHE[[key]])) return(COURS_CACHE[[key]])
  python <- est_python(module)
  langage <- module_lang(module)
  env <- if (!python) sandbox_new_env(module_datasets(module))
  py_key <- py_lesson_key(module, lesson, lang)
  py_idx <- -1L
  render_segment <- function(s) {
    if (s$type == "text") return(htmltools::div(class = "card-text", md_to_html(s$md, module, lang)))
    if (s$mode == "norun")
      return(htmltools::div(class = "chunk chunk-norun", code_block(s$code, lang = langage),
                            htmltools::div(class = "chunk-badge", tr("cours.non_execute"))))
    if (python) {
      py_idx <<- py_idx + 1L
      if (s$mode == "setup") return(NULL)
      return(htmltools::div(class = "chunk", code_block(s$code, copy = TRUE, lang = "python"),
                            htmltools::div(class = "py-out", `data-key` = py_key, `data-idx` = py_idx)))
    }
    run <- sandbox_run(s$code, env)
    if (s$mode == "setup") return(NULL)
    htmltools::div(class = "chunk", render_run(run, show_source = TRUE, copy = TRUE))
  }
  COURS_CACHE[[key]] <- lapply(lesson$cards, function(card) {
    as.character(if (est_diaporama(card, lesson))
      render_slides(slide_frames(card$segments), render_segment)
    else htmltools::tagList(lapply(card$segments, render_segment)))
  })
}

mod_cours_ui <- function(id) {
  ns <- NS(id)
  bslib::nav_panel(
    title = tagList(icon("book-open"), tr("onglet.cours")), value = "cours",
    bslib::layout_sidebar(
      fillable = FALSE,
      sidebar = bslib::sidebar(
        id = ns("sb"), width = 300, title = tr("cours.lecons"), open = "desktop",
        uiOutput(ns("lessons"))
      ),
      div(id = ns("zone"), class = "cours-zone",
          uiOutput(ns("head")),
          uiOutput(ns("card")))
    )
  )
}

mod_cours_server <- function(id, module, bus, main_session) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    rv <- reactiveValues(lesson = NULL, card = 1)

    lessons <- reactive(cours_de(module()))

    observeEvent(module(), {
      rv$lesson <- names(lessons())[1]
      rv$card <- 1
    })
    observeEvent(input$lesson, {
      rv$lesson <- input$lesson
      rv$card <- 1
    })

    current <- reactive({
      req(length(lessons()) > 0, rv$lesson, rv$lesson %in% names(lessons()))
      lessons()[[rv$lesson]]
    })
    n_cards <- reactive(length(current()$cards))

    # Python : le navigateur exécute la leçon dès qu'elle s'ouvre
    observeEvent(current(), {
      if (est_python(module()))
        main_session$sendCustomMessage("py_chunks", list(
          module = module(), key = py_lesson_key(module(), current()),
          chunks = py_lesson_chunks(current())))
    })

    rendered <- reactive({
      L <- current()
      if (est_python(module())) return(render_lesson(module(), L))
      shiny::withProgress(message = tr("cours.execution"), value = 0.5,
                          render_lesson(module(), L))
    })

    output$lessons <- renderUI({
      L <- lessons()
      if (!length(L)) return(p(class = "text-muted small", tr("cours.aucune_lecon")))
      items <- data.frame(
        id = names(L),
        num = sprintf("%02d", seq_along(L)),
        label = vapply(L, `[[`, "", "titre"),
        sub = vapply(L, function(x) tr("cours.n_cartes", n = length(x$cards)), ""),
        group = vapply(L, `[[`, "", "partie"),
        stringsAsFactors = FALSE
      )
      side_list(ns("lesson"), items, active = rv$lesson, cle = paste("cours", module()))
    })

    output$head <- renderUI({
      if (!length(lessons()))
        return(aucun_contenu(tr("cours.vide_titre"),
                             tr("cours.vide_texte", dossier = module_path(module(), "cours"))))
      L <- current(); k <- rv$card; n <- n_cards()
      idx <- which(names(lessons()) == rv$lesson)
      div(class = "lesson-head",
          div(class = "lesson-kicker",
              tr("cours.kicker", i = idx, n = length(lessons()), module = module_kicker(module()))),
          h2(L$titre),
          if (!isTRUE(L$traduit)) div(class = "non-traduit", icon("language"), " ", tr("contenu.non_traduit")),
          p(class = "lead-sub", L$resume),
          if (nzchar(L$fil_rouge %||% ""))
            div(class = "fil-rouge", icon("compass"), " ", strong(tr("cours.fil_rouge")), " ", L$fil_rouge),
          div(class = "card-dots",
              lapply(seq_len(n), function(i) {
                tags$button(type = "button",
                            class = paste("dot", if (i == k) "active", if (i < k) "done"),
                            title = L$cards[[i]]$title,
                            onclick = sprintf("Shiny.setInputValue('%s', %d, {priority: 'event'})",
                                              ns("goto"), i))
              })))
    })

    observeEvent(input$goto, rv$card <- as.integer(input$goto))
    observeEvent(input$prev, rv$card <- max(1, rv$card - 1))
    observeEvent(input[["next"]], {
      if (rv$card < n_cards()) {
        rv$card <- rv$card + 1
      } else {
        ids <- names(lessons()); i <- which(ids == rv$lesson)
        if (i < length(ids)) { rv$lesson <- ids[i + 1]; rv$card <- 1 }
      }
    })
    # flèches du clavier (atelier.js)
    observeEvent(main_session$input$cours_key, {
      if (identical(main_session$input$cours_key$dir, "next")) {
        if (rv$card < n_cards()) rv$card <- rv$card + 1
      } else rv$card <- max(1, rv$card - 1)
    })

    output$card <- renderUI({
      L <- current(); k <- min(rv$card, n_cards()); n <- n_cards()
      html <- rendered()[[k]]
      card <- L$cards[[k]]
      has_code <- length(card_code(card, "run")) > 0
      ids <- names(lessons()); last_lesson <- which(ids == rv$lesson) == length(ids)
      bslib::card(
        class = "lesson-card",
        bslib::card_header(
          div(class = "d-flex align-items-baseline gap-3",
              span(class = "card-count", sprintf("%d / %d", k, n)),
              h4(class = "m-0", card$title))
        ),
        bslib::card_body(class = "lesson-body", HTML(html)),
        bslib::card_footer(
          div(class = "d-flex flex-wrap gap-2 align-items-center",
              actionButton(ns("prev"), tagList(icon("arrow-left"), tr("cours.precedente")),
                           class = "btn-outline-secondary btn-sm",
                           disabled = if (k == 1) "disabled"),
              if (has_code)
                actionButton(ns("try"), tagList(icon("flask"), tr("cours.essayer")),
                             class = "btn-outline-primary btn-sm"),
              div(class = "ms-auto"),
              if (k < n)
                actionButton(ns("next"), tagList(tr("cours.suivante"), icon("arrow-right")),
                             class = "btn-primary btn-sm")
              else if (!last_lesson)
                actionButton(ns("next"), tagList(tr("cours.lecon_suivante"), icon("arrow-right")),
                             class = "btn-success btn-sm")
              else span(class = "text-success small fw-semibold",
                        icon("flag-checkered"), " ", tr("cours.fin"))
          )
        )
      )
    })

    # Vers Découverte : le code de la carte, et celui des cartes précédentes
    # rejoué en silence pour reconstituer l'environnement
    observeEvent(input$try, {
      L <- current(); k <- rv$card
      prev <- unlist(lapply(L$cards[seq_len(k - 1)], card_code), use.names = FALSE)
      bus$decouverte <- list(
        titre = paste0(L$titre, " — ", L$cards[[k]]$title),
        code = paste(card_code(L$cards[[k]], "run"), collapse = "\n\n"),
        setup = paste(prev, collapse = "\n"),
        ts = Sys.time()
      )
      bslib::nav_select("onglets", "decouverte", session = main_session)
    })
  })
}
