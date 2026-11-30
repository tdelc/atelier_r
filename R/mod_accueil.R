# ============================================================================
# mod_accueil.R — page d'accueil
# ============================================================================

mod_accueil_ui <- function(id) {
  ns <- NS(id)
  volet <- function(onglet, ic, titre, texte) {
    tags$button(
      type = "button", class = "volet",
      onclick = sprintf("Shiny.setInputValue('%s', '%s', {priority: 'event'})", ns("aller"), onglet),
      div(class = "volet-icon", icon(ic)),
      div(class = "volet-titre", titre),
      div(class = "volet-texte", texte)
    )
  }
  bslib::nav_panel(
    title = tagList(icon("house"), tr("onglet.accueil")), value = "accueil",
    div(class = "accueil",
        div(class = "hero",
            div(class = "hero-kicker", tr(switch(paste(sort(langages_actifs()), collapse = "+"),
                                                python = "accueil.kicker_python", r = "accueil.kicker_r",
                                                "accueil.kicker"))),
            h1(atelier_reglages()$titre),
            p(class = "hero-lead", tr("accueil.lead")),
            div(class = "d-flex flex-wrap gap-2",
                actionButton(ns("tour"), tagList(icon("compass"), tr("accueil.visite")),
                             class = "btn-primary"),
                actionButton(ns("go_cours"), tagList(tr("accueil.commencer"), icon("arrow-right")),
                             class = "btn-outline-primary"))),

        h3(class = "section-title", tr(if (a_des_dashboards()) "accueil.quatre_facons" else "accueil.trois_facons")),
        div(class = "volets",
            volet("cours", "book-open", tr("onglet.cours"), tr("accueil.volet_cours")),
            volet("decouverte", "flask", tr("onglet.decouverte"), tr("accueil.volet_decouverte")),
            volet("exercices", "pen-to-square", tr("onglet.exercices"), tr("accueil.volet_exercices")),
            if (a_des_dashboards())
              volet("dashboard", "chart-line", tr("onglet.dashboard"), tr("accueil.volet_dashboard"))),

        h3(class = "section-title", nombre_modules_titre()),
        p(class = "text-muted", tr("accueil.choisir_module")),
        uiOutput(ns("modules")),

        h3(class = "section-title", tr("accueil.bon_a_savoir")),
        div(class = "savoir",
            div(icon("shield-halved"),
                div(tags$strong(tr("accueil.protege_titre"), " "), tr("accueil.protege_texte"))),
            div(icon("floppy-disk"),
                div(tags$strong(tr("accueil.progression_titre"), " "), tr("accueil.progression_texte"))),
            div(icon("laptop-code"),
                div(tags$strong(tr("accueil.rstudio_titre"), " "), HTML(tr(if (identical(langages_actifs(), "python")) "accueil.poste_python"
                                                       else "accueil.rstudio_texte")))))
    )
  )
}

mod_accueil_server <- function(id, main_session, module_input_id = "module") {
  moduleServer(id, function(input, output, session) {
    observeEvent(input$aller, bslib::nav_select("onglets", input$aller, session = main_session))
    observeEvent(input$go_cours, bslib::nav_select("onglets", "cours", session = main_session))

    output$modules <- renderUI({
      cur <- main_session$input[[module_input_id]]
      carte_module <- function(b) {
        B <- info(b); D <- B$data; actif <- identical(cur, b)
        contenu <- c(lecons = length(cours_de(b)), pistes = length(pistes_de(b)),
                     exercices = length(exercices_de(b)))
        icones <- c(lecons = "book-open", pistes = "flask", exercices = "pen-to-square")
        tags$button(
          type = "button", class = paste("module-card", if (actif) "active"),
          onclick = sprintf("Shiny.setInputValue('%s', '%s', {priority: 'event'})", session$ns("choisir"), b),
          div(class = "module-top",
              div(class = "module-icon", icon(B$icone)),
              div(class = "module-kicker",
                  span(class = paste("module-lang", B$langage), if (est_python(b)) "Python" else "R"),
                  B$libelle),
              if (actif) span(class = "module-active", icon("check"), tr("accueil.selectionnee"))),
          div(class = "module-head", B$titre),
          if (nzchar(B$description)) div(class = "module-desc", B$description),
          div(class = "module-contenu",
              lapply(names(contenu)[contenu > 0], function(k)
                span(icon(icones[[k]]), tags$b(contenu[[k]]), tr(paste0("accueil.n_", k)))),
              if (!is.null(B$dash_env))
                span(icon("chart-line"), tr("onglet.dashboard"))),
          div(class = "module-donnees",
              div(icon("table"), tags$code(B$objet), " ",
                  format(nrow(D), big.mark = " "), " ", B$nom_lignes, " × ",
                  ncol(D), " ", tr("accueil.variables")),
              if (nzchar(B$source)) div(class = "module-source", tr("accueil.source"), " ", B$source))
        )
      }
      div(class = "modules", lapply(names(MODULES), carte_module))
    })
    observeEvent(input$choisir, {
      if (length(MODULES) <= 3)
        updateRadioButtons(main_session, module_input_id, selected = input$choisir)
      else
        updateSelectInput(main_session, module_input_id, selected = input$choisir)
    })
    reactive(input$tour)
  })
}

nombre_modules_titre <- function(n = length(MODULES)) {
  if (n == 1) tr("accueil.modules1") else tr("accueil.modulesN", n = n)
}
