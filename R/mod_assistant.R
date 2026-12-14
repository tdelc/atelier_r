# ============================================================================
# mod_assistant.R — panneau « Assistant » : discussion avec un agent Copilot
# Studio, appelé côté serveur par l'API Direct Line (httr2).
#
# Activation (les deux sont nécessaires, sinon rien n'apparaît) :
#   1. atelier.txt : « assistant: oui » (option : assistant_nom, assistant_url)
#   2. une variable d'environnement (Posit Connect : Settings > Vars), jamais
#      dans le dépôt :
#        ATELIER_ASSISTANT_SECRET     secret du canal web / Direct Line
#                                     (Copilot Studio : Paramètres > Sécurité >
#                                     Sécurité du canal web)
#      ou ATELIER_ASSISTANT_TOKEN_URL point de terminaison de jeton (agent sans
#                                     authentification : Canaux > Application mobile)
#
# Le secret ne quitte jamais le serveur : le navigateur ne voit que les messages.
# Premier jet : l'appel est synchrone (le processus R attend la réponse de
# l'agent, au plus ASSISTANT_ATTENTE secondes) ; les cartes adaptatives et
# boutons de l'agent ne sont pas affichés, seul le texte l'est.
# ============================================================================

ASSISTANT_ATTENTE <- 30   # secondes d'attente maximale d'une réponse
DIRECTLINE_URL <- "https://europe.directline.botframework.com/v3/directline"

assistant_config <- function(app_dir = ".") {
  f <- file.path(app_dir, "atelier.txt")
  m <- if (file.exists(f)) read_kv(f) else list()
  oui <- tolower(m$assistant %||% "non") %in% c("oui", "ja", "yes", "true", "1")
  secret <- Sys.getenv("ATELIER_ASSISTANT_SECRET")
  token_url <- Sys.getenv("ATELIER_ASSISTANT_TOKEN_URL")
  cle <- nzchar(secret) || nzchar(token_url)
  if (oui && !cle)
    message("assistant: oui dans atelier.txt, mais ni ATELIER_ASSISTANT_SECRET ni ",
            "ATELIER_ASSISTANT_TOKEN_URL n'est défini : l'assistant reste masqué.")
  list(actif = oui && cle,
       nom = m$assistant_nom %||% "",
       url = sub("/+$", "", m$assistant_url %||% DIRECTLINE_URL),
       secret = secret, token_url = token_url)
}

# Réglages gardés ici : Shiny charge R/ dans un environnement qui ne voit pas
# les objets créés dans app.R (d'où assistant_init() plutôt qu'un objet global).
.assistant <- new.env()
assistant_init <- function(app_dir = ".") {
  .assistant$cfg <- assistant_config(app_dir)
  invisible(.assistant$cfg)
}
assistant_cfg <- function() .assistant$cfg %||% list(actif = FALSE)
assistant_actif <- function() isTRUE(assistant_cfg()$actif)

# --- Direct Line ----------------------------------------------------------------
dl_requete <- function(url, jeton) {
  httr2::request(url) |>
    httr2::req_auth_bearer_token(jeton) |>
    httr2::req_timeout(20) |>
    httr2::req_user_agent("atelier-shiny")
}

# Jeton de conversation : à partir du secret, ou du point de terminaison public
dl_jeton <- function(cfg = assistant_cfg()) {
  if (nzchar(cfg$secret)) {
    r <- dl_requete(paste0(cfg$url, "/tokens/generate"), cfg$secret) |>
      httr2::req_method("POST") |> httr2::req_perform()
  } else {
    r <- httr2::request(cfg$token_url) |> httr2::req_timeout(20) |> httr2::req_perform()
  }
  httr2::resp_body_json(r)$token
}

dl_ouvrir <- function(cfg = assistant_cfg()) {
  jeton <- dl_jeton(cfg)
  r <- dl_requete(paste0(cfg$url, "/conversations"), jeton) |>
    httr2::req_method("POST") |> httr2::req_perform()
  b <- httr2::resp_body_json(r)
  list(id = b$conversationId, jeton = b$token %||% jeton, watermark = NULL,
       utilisateur = paste0("atelier-", substr(digest::digest(Sys.time()), 1, 12)))
}

# Envoie un message et renvoie les réponses texte de l'agent (vecteur, peut être vide)
dl_envoyer <- function(conv, texte, langue = "fr", contexte = list(), cfg = assistant_cfg()) {
  base <- paste0(cfg$url, "/conversations/", conv$id)
  activite <- list(type = "message", text = texte, locale = langue,
                   from = list(id = conv$utilisateur), channelData = contexte)
  dl_requete(paste0(base, "/activities"), conv$jeton) |>
    httr2::req_body_json(activite, auto_unbox = TRUE) |> httr2::req_perform()

  fin <- Sys.time() + ASSISTANT_ATTENTE
  repeat {
    Sys.sleep(1)
    req <- dl_requete(paste0(base, "/activities"), conv$jeton)
    if (!is.null(conv$watermark)) req <- httr2::req_url_query(req, watermark = conv$watermark)
    b <- httr2::resp_body_json(httr2::req_perform(req))
    conv$watermark <- b$watermark %||% conv$watermark
    acts <- Filter(function(a) identical(a$type, "message") &&
                     !identical(a$from$id, conv$utilisateur) && nzchar(a$text %||% ""),
                   b$activities %||% list())
    if (length(acts) || Sys.time() > fin)
      return(list(conv = conv, reponses = vapply(acts, `[[`, "", "text")))
  }
}

# --- Interface ------------------------------------------------------------------
assistant_bouton <- function() {
  if (!assistant_actif()) return(NULL)
  shiny::tags$button(type = "button", class = "btn btn-sm btn-nav", title = tr("assistant.titre"),
                     onclick = "document.getElementById('assistant-panneau').classList.toggle('ouvert')",
                     shiny::icon("comments"), htmltools::span(class = "btn-nav-txt", tr("assistant.bouton")))
}

mod_assistant_ui <- function(id) {
  if (!assistant_actif()) return(NULL)
  ns <- shiny::NS(id)
  nom <- if (nzchar(assistant_cfg()$nom)) assistant_cfg()$nom else tr("assistant.titre")
  shiny::div(id = "assistant-panneau", class = "assistant-panneau", role = "dialog",
    shiny::div(class = "assistant-entete",
      shiny::span(shiny::icon("comments"), nom),
      shiny::div(
        shiny::actionButton(ns("nouvelle"), NULL, icon = shiny::icon("rotate-left"),
                            class = "btn-sm btn-link", title = tr("assistant.nouvelle")),
        shiny::tags$button(type = "button", class = "btn btn-sm btn-link", title = tr("assistant.fermer"),
                           onclick = "document.getElementById('assistant-panneau').classList.remove('ouvert')",
                           shiny::icon("xmark")))),
    shiny::div(class = "assistant-fil", id = ns("fil"), shiny::uiOutput(ns("messages"))),
    shiny::div(class = "assistant-saisie",
      shiny::textAreaInput(ns("texte"), NULL, rows = 2, placeholder = tr("assistant.placeholder")),
      shiny::actionButton(ns("envoyer"), NULL, icon = shiny::icon("paper-plane"),
                          class = "btn-primary btn-sm", title = tr("assistant.envoyer"))),
    shiny::p(class = "assistant-avert", tr("assistant.avertissement")),
    # Ctrl/Cmd + Entrée envoie ; le fil défile vers le bas à chaque message
    shiny::tags$script(shiny::HTML(sprintf(
      "$(function () {
       document.addEventListener('keydown', function (e) {
         if (e.target.id === '%s' && e.key === 'Enter' && (e.ctrlKey || e.metaKey))
           document.getElementById('%s').click();
       });
       Shiny.addCustomMessageHandler('assistant_bas', function () {
         var f = document.getElementById('%s'); if (f) setTimeout(function () { f.scrollTop = f.scrollHeight; }, 50);
       });
       });", ns("texte"), ns("envoyer"), ns("fil")))))
}

# Texte de l'agent : HTML échappé (commonmark laisse passer le HTML brut), puis
# markdown (gras, listes, liens, code). Dans le code, commonmark ré-échappe « & » :
# on défait ce double échappement, le résultat reste du texte échappé.
assistant_html <- function(x) {
  h <- commonmark::markdown_html(htmltools::htmlEscape(x), extensions = TRUE)
  shiny::HTML(gsub("&amp;(lt|gt|amp);", "&\\1;", h))
}

mod_assistant_server <- function(id, module, main_session) {
  if (!assistant_actif()) return(invisible(NULL))
  shiny::moduleServer(id, function(input, output, session) {
    fil <- shiny::reactiveVal(list())
    conv <- NULL

    ajouter <- function(role, texte) {
      fil(c(fil(), list(list(role = role, texte = texte))))
      session$sendCustomMessage("assistant_bas", list())
    }

    shiny::observeEvent(input$nouvelle, { conv <<- NULL; fil(list()) })

    shiny::observeEvent(input$envoyer, {
      texte <- trimws(input$texte %||% "")
      if (!nzchar(texte)) return()
      shiny::updateTextAreaInput(session, "texte", value = "")
      ajouter("moi", texte)
      contexte <- list(atelier_module = module(),
                       atelier_onglet = main_session$input$onglets %||% "")
      res <- tryCatch(shiny::withProgress(message = tr("assistant.attente"), value = 0.5, {
        if (is.null(conv)) conv <<- dl_ouvrir()
        dl_envoyer(conv, texte, langue(), contexte)
      }), error = function(e) { message("Assistant : ", conditionMessage(e)); NULL })
      if (is.null(res)) { conv <<- NULL; return(ajouter("erreur", tr("assistant.erreur"))) }
      conv <<- res$conv
      if (!length(res$reponses)) return(ajouter("erreur", tr("assistant.sans_reponse")))
      for (r in res$reponses) ajouter("agent", r)
    })

    output$messages <- shiny::renderUI({
      m <- fil()
      if (!length(m)) return(shiny::p(class = "text-muted small", tr("assistant.accueil")))
      shiny::tagList(lapply(m, function(x)
        shiny::div(class = paste0("assistant-msg assistant-", x$role),
                   if (x$role == "agent") assistant_html(x$texte) else x$texte)))
    })
  })
}
