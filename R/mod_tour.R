# ============================================================================
# mod_tour.R — visite guidée. Étapes : content/tour_<langue>.md (format dans
# docs/GUIDE_CONTENUS.md), relu à chaque lancement de la visite.
# ============================================================================

tour_assets <- function() {
  tags$script(HTML("
  (function() {
    var box = null, target = null;
    function T(k) { return (window.ATELIER_TXT || {})[k] || k; }
    function send(a) { Shiny.setInputValue('atelier_tour_action', {action: a, ts: Date.now()}, {priority: 'event'}); }
    function build() {
      box = document.createElement('div');
      box.className = 'tour-box';
      document.body.appendChild(box);
      box.addEventListener('click', function(e) {
        var b = e.target.closest('[data-tour]'); if (b) send(b.dataset.tour);
      });
      document.addEventListener('keydown', function(e) {
        if (!box || box.style.display !== 'block') return;
        if (e.key === 'Escape') send('quit');
        if (e.key === 'ArrowRight') { e.stopPropagation(); send('next'); }
        if (e.key === 'ArrowLeft') { e.stopPropagation(); send('prev'); }
      }, true);
    }
    function unhighlight() { if (target) { target.classList.remove('tour-target'); target = null; } }
    function position(el) {
      var m = 12, w = box.offsetWidth, h = box.offsetHeight, top, left;
      if (el) {
        var r = el.getBoundingClientRect();
        top = r.bottom + m; left = r.left;
        if (top + h > window.innerHeight - m) top = Math.max(m, r.top - h - m);
        if (left + w > window.innerWidth - m) left = Math.max(m, window.innerWidth - w - m);
      } else {
        top = Math.max(m, (window.innerHeight - h) / 2); left = (window.innerWidth - w) / 2;
      }
      box.style.top = top + 'px'; box.style.left = Math.max(m, left) + 'px';
    }
    $(document).on('shiny:connected', function() {
      Shiny.addCustomMessageHandler('atelier_tour', function(msg) {
        if (!box) build();
        if (msg.action === 'stop') { unhighlight(); box.style.display = 'none'; return; }
        unhighlight();
        setTimeout(function() {
          var el = msg.selector ? document.querySelector(msg.selector) : null;
          if (el && el.offsetParent === null) el = null;
          if (el) { el.classList.add('tour-target'); target = el; el.scrollIntoView({behavior: 'smooth', block: 'center'}); }
          var last = msg.step >= msg.total;
          box.innerHTML = (msg.title ? '<h5>' + msg.title + '</h5>' : '') + msg.html +
            '<div class=\"tour-foot\"><span class=\"tour-step\">' + T('js.tour_etape') + ' ' + msg.step + ' / ' + msg.total + '</span>' +
            '<button class=\"btn btn-sm btn-link\" data-tour=\"quit\">' + T('js.tour_quitter') + '</button>' +
            (msg.step > 1 ? '<button class=\"btn btn-sm btn-outline-secondary\" data-tour=\"prev\">' + T('js.tour_precedent') + '</button>' : '') +
            '<button class=\"btn btn-sm btn-primary\" data-tour=\"next\">' + (last ? T('js.tour_terminer') : T('js.tour_suivant')) + '</button></div>';
          box.style.display = 'block';
          position(el);
          setTimeout(function() { position(el); }, 450);
        }, msg.delay || 200);
      });
    });
  })();
  "))
}

mod_tour_server <- function(start, module, main_session) {
  rv <- reactiveValues(steps = list(), i = 0)
  session <- main_session

  stop_tour <- function() {
    rv$i <- 0
    session$sendCustomMessage("atelier_tour", list(action = "stop"))
  }
  show_step <- function(i) {
    s <- rv$steps[[i]]
    if (!is.null(s$tab) && nzchar(s$tab)) bslib::nav_select("onglets", s$tab, session = session)
    B <- info(module())
    infos <- lapply(names(MODULES), info)
    vals <- list(module = if (est_python(module())) B$libelle else B$objet, titre_module = B$titre,
                 nb_modules = length(MODULES), titre_app = atelier_reglages()$titre,
                 liste_modules = paste0("**", vapply(infos, `[[`, "", "libelle"), "** (",
                                      vapply(infos, `[[`, "", "titre"), ")", collapse = ", "))
    fill <- function(x) { for (k in names(vals)) x <- gsub(paste0("{", k, "}"), vals[[k]], x, fixed = TRUE); x }
    session$sendCustomMessage("atelier_tour", list(
      action = "show",
      selector = s$target %||% "",
      title = fill(s$title %||% ""),
      html = as.character(md_to_html(fill(s$body))),
      step = i, total = length(rv$steps),
      delay = if (is.null(s$tab)) 150 else 550
    ))
  }
  observeEvent(start(), {
    f <- file.path("content", paste0("tour_", langue(), ".md"))
    if (!file.exists(f)) f <- "content/tour_fr.md"
    # sans tableau de bord, son étape est sautée
    rv$steps <- Filter(function(s) !identical(s$tab, "dashboard") || a_des_dashboards(), read_tour(f))
    if (!length(rv$steps)) return()
    rv$i <- 1; show_step(1)
  })
  observeEvent(session$input$atelier_tour_action, {
    req(rv$i > 0)
    a <- session$input$atelier_tour_action$action
    if (identical(a, "quit")) return(stop_tour())
    i <- rv$i + if (identical(a, "prev")) -1 else 1
    if (i < 1 || i > length(rv$steps)) return(stop_tour())
    rv$i <- i; show_step(i)
  })
}
