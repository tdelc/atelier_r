# ============================================================================
# Atelier — cours, découverte, exercices et tableau de bord, par module.
# Lancement : shiny::runApp(). Les fichiers de R/ sont chargés par Shiny.
# Contenus : modules/ (voir docs/GUIDE_CONTENUS.md).
# ============================================================================

suppressPackageStartupMessages({
  library(shiny)
  library(bslib)
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(lubridate)
  library(stringr)
  library(forcats)
  library(plotly)
  library(shinyAce)
  library(gt)
  library(eurostat)
})

options(shiny.maxRequestSize = 1e6)

# --- Chargé une fois, partagé par toutes les sessions ---------------------------
load_i18n()
sandbox_init()
load_modules()
REGLAGES <- atelier_reglages()
ASSISTANT <- assistant_config()   # agent Copilot (R/mod_assistant.R), masqué si inactif
register_python()
register_images()
load_dashboards()
load_cours()
load_pistes()
load_exercices()

# --- Interface : construite à chaque page, dans la langue demandée ---------------
ui <- function(req) {
 lang <- langue_requete(req$QUERY_STRING)
 avec_langue(lang, {
 json <- function(x) jsonlite::toJSON(x, auto_unbox = TRUE)
 py_conf <- py_config(lang)
 atelier_page_navbar(
  title = span(class = "brand", icon(REGLAGES$icone), REGLAGES$titre),
  window_title = REGLAGES$titre,
  id = "onglets",
  theme = atelier_theme(),
  lang = lang,
  header = tagList(
    tags$head(
      tags$link(rel = "stylesheet", href = asset("atelier.css")),
      tags$script(HTML(paste0("window.ATELIER_LANG = '", lang, "'; window.ATELIER_TXT = ",
                              json(tr_prefixe("js.")), ";"))),
      tags$script(src = asset("atelier.js")),
      if (length(py_conf)) tagList(
        tags$script(HTML(paste0("window.ATELIER_PY = ", json(py_conf), "; window.ATELIER_PYTXT = ",
                                json(tr_prefixe("py.")), ";"))),
        tags$script(src = asset("python/atelier_py.js"))),
      tags$meta(name = "description", content = tr("app.description"))
    ),
    tour_assets(),
    mod_assistant_ui("assistant")   # panneau flottant, NULL si inactif
  ),
  mod_accueil_ui("accueil"),
  mod_cours_ui("cours"),
  mod_decouverte_ui("decouverte"),
  mod_exercices_ui("exercices"),
  if (a_des_dashboards()) mod_dashboard_ui("dashboard"),
  bslib::nav_spacer(),
  bslib::nav_item(module_selector("module")),
  bslib::nav_item(bouton_nav("btn_dico", "table-list", tr("commun.dictionnaire"))),
  bslib::nav_item(bouton_nav("btn_syllabus", "file-arrow-down", tr("syllabus.bouton"), tr("syllabus.titre_bouton"))),
  if (assistant_actif()) bslib::nav_item(assistant_bouton()),
  bslib::nav_item(bouton_nav("btn_tour", "compass", tr("nav.visite"))),
  bslib::nav_item(langue_selecteur(lang))
 )
 })
}

# --- Serveur ---------------------------------------------------------------------
server <- function(input, output, session) {
  session$userData$lang <- langue_requete(isolate(session$clientData$url_search))

  module <- reactive({
    b <- input$module
    if (is.null(b) || !b %in% names(MODULES)) names(MODULES)[1] else b
  })

  # « Modifier ce code dans Découverte » : du cours vers la découverte
  bus <- reactiveValues(decouverte = NULL)

  tour_from_home <- mod_accueil_server("accueil", session)
  mod_cours_server("cours", module, bus, session)
  mod_decouverte_server("decouverte", module, bus, session)
  mod_exercices_server("exercices", module, session)
  if (a_des_dashboards()) mod_dashboard_server("dashboard", module)
  mod_assistant_server("assistant", module, session)

  observeEvent(input$btn_dico, showModal(dico_modal(module())))

  # Syllabus : construit ici, complété (Python, images) et téléchargé par le navigateur
  observeEvent(input$btn_syllabus, {
    doc <- withProgress(message = tr("syllabus.prepare"), value = 0.5, syllabus_document(module()))
    session$sendCustomMessage("atelier_syllabus", doc)
  })

  # Python se charge dans le navigateur dès qu'un module Python est choisi
  observeEvent(module(), {
    if (est_python(module())) session$sendCustomMessage("py_init", list(module = module()))
  })

  tour_start <- reactiveVal(0)
  observeEvent(input$btn_tour, tour_start(tour_start() + 1))
  observeEvent(tour_from_home(), tour_start(tour_start() + 1), ignoreInit = TRUE)
  mod_tour_server(reactive(req(tour_start() > 0) && tour_start()), module, session)
}

shinyApp(ui, server)
