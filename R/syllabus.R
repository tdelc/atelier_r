# ============================================================================
# syllabus.R — tout un module dans un seul fichier HTML imprimable :
# leçons (diapositives comprises), exercices, pistes, puis en annexe les
# corrections et le dictionnaire. Les résultats R sont calculés ici ; les
# résultats Python sont des emplacements py-out que le navigateur remplit
# avant le téléchargement (www/atelier.js, « atelier_syllabus »).
# ============================================================================

syllabus_document <- function(module, lang = langue()) {
  B <- info(module, lang)
  python <- est_python(module)
  langage <- module_lang(module)
  lessons <- cours_de(module, lang)
  exs <- exercices_de(module, lang)
  pistes <- pistes_de(module, lang)
  py <- list()
  T <- htmltools::tags

  # Un bloc de code et son résultat (R : calculé ; Python : emplacement)
  code_resultat <- function(code, prep, cle, run_r) {
    if (python) {
      py[[length(py) + 1]] <<- list(module = module, key = cle,
                                    chunks = list(list(code = prep, mode = "setup"),
                                                  list(code = code, mode = "run")))
      return(htmltools::div(class = "chunk", code_block(code, copy = FALSE, lang = "python"),
                            htmltools::div(class = "py-out", `data-key` = cle, `data-idx` = 1)))
    }
    htmltools::div(class = "chunk", render_run(run_r(), show_source = TRUE, copy = FALSE))
  }
  cle <- function(...) paste("syllabus", lang, module, ..., sep = "/")
  md <- function(x) md_to_html(x, module, lang)

  # --- Leçons -------------------------------------------------------------------
  parties <- vapply(lessons, `[[`, "", "partie")
  sec_lecons <- lapply(seq_along(lessons), function(i) {
    L <- lessons[[i]]
    if (python) py[[length(py) + 1]] <<- list(module = module, key = py_lesson_key(module, L, lang),
                                              chunks = py_lesson_chunks(L))
    cartes <- render_lesson(module, L, lang)
    htmltools::tagList(
      if (nzchar(parties[i]) && (i == 1 || parties[i] != parties[i - 1]))
        htmltools::div(class = "sy-partie", parties[i]),
      T$section(class = "sy-lecon", id = paste0("lecon-", L$id),
        htmltools::div(class = "sy-kicker", tr("syllabus.lecon", n = i)),
        T$h1(L$titre),
        if (nzchar(L$resume)) T$p(class = "sy-resume", L$resume),
        if (nzchar(L$fil_rouge %||% ""))
          T$p(class = "sy-fil-rouge", T$strong(tr("cours.fil_rouge")), " ", L$fil_rouge),
        lapply(seq_along(L$cards), function(k) T$article(class = "sy-carte",
          T$h2(T$span(class = "sy-num", sprintf("%d.%d", i, k)), L$cards[[k]]$title),
          htmltools::HTML(cartes[[k]]))))
    )
  })

  # --- Exercices ----------------------------------------------------------------
  titre_groupe <- function(e) if (nzchar(e$groupe)) e$groupe else niveau_titre(e$niveau)
  groupes <- vapply(exs, titre_groupe, "")
  sec_exercices <- if (length(exs)) T$section(class = "sy-section", id = "exercices",
    T$h1(tr("onglet.exercices")),
    lapply(seq_along(exs), function(j) {
      e <- exs[[j]]
      htmltools::tagList(
        if (j == 1 || groupes[j] != groupes[j - 1]) T$h2(class = "sy-groupe", groupes[j]),
        T$article(class = "sy-exercice", id = paste0("ex-", e$id),
          T$h3(T$span(class = "sy-num", j), e$title,
               T$span(class = paste0("badge niveau niveau-", e$niveau), tr("ex.niveau", n = e$niveau))),
          md(e$enonce),
          if (nzchar(e$preparation)) htmltools::div(class = "sy-bloc",
            htmltools::div(class = "sy-etiquette", tr("ex.preparation")),
            code_block(e$preparation, copy = FALSE, lang = langage)),
          if (nzchar(e$depart)) htmltools::div(class = "sy-bloc",
            htmltools::div(class = "sy-etiquette", tr("syllabus.depart")),
            code_block(e$depart, copy = FALSE, lang = langage)),
          if (nzchar(e$indice)) htmltools::div(class = "callout callout-usage",
            T$strong(tr("ex.indice"), " "), md(e$indice)))
      )
    }))

  # --- Pistes de découverte -----------------------------------------------------
  themes <- vapply(pistes, piste_groupe, "")
  a_themes <- any(nzchar(vapply(pistes, `[[`, "", "groupe")))
  ordre <- order(match(themes, themes))   # thème par thème, comme dans la liste
  sec_pistes <- if (length(pistes)) T$section(class = "sy-section", id = "pistes",
    T$h1(tr("onglet.decouverte")),
    lapply(ordre, function(j) {
      p <- pistes[[j]]
      htmltools::tagList(
        if (a_themes && j == match(themes[j], themes)) T$h2(class = "sy-groupe", themes[j]),
        T$article(class = "sy-piste",
          T$h2(T$span(class = "sy-num", j), p$title),
          md(p$description),
          if (nzchar(p$code)) code_resultat(p$code, p$setup, cle("piste", j), function() {
            env <- sandbox_new_env(module_datasets(module))
            if (nzchar(p$setup)) sandbox_run(p$setup, env)
            sandbox_run(p$code, env)
          }),
          if (nzchar(trimws(p$idees))) htmltools::div(class = "callout callout-note",
            T$strong(tr("dec.a_essayer")), md(sub("^\\s*##[^\n]*\n", "", p$idees)))))
    }))

  # --- Annexes : corrections, dictionnaire --------------------------------------
  sec_corrections <- if (length(exs)) T$section(class = "sy-section", id = "corrections",
    T$h1(tr("syllabus.corrections")),
    lapply(seq_along(exs), function(j) {
      e <- exs[[j]]
      T$article(class = "sy-exercice",
        T$h3(T$span(class = "sy-num", j), e$title),
        if (nzchar(e$correction)) code_resultat(e$correction, e$preparation, cle("ex", e$id),
                                                function() solution_of(module, e, lang)),
        if (nzchar(e$commentaire)) md(e$commentaire))
    }))
  sec_dico <- T$section(class = "sy-section", id = "dictionnaire",
    T$h1(tr("syllabus.dictionnaire")),
    lapply(module_dicos(module, lang), function(x) htmltools::div(class = "sy-dico",
      T$h2(T$code(x$nom)), dico_bloc(x))))

  # --- Page de titre et sommaire ------------------------------------------------
  lien <- function(id, txt) T$li(T$a(href = paste0("#", id), txt))
  sommaire <- T$nav(class = "sy-sommaire",
    T$h2(tr("syllabus.sommaire")),
    T$ol(lapply(seq_along(lessons), function(i) lien(paste0("lecon-", lessons[[i]]$id),
                                                     paste0(tr("syllabus.lecon", n = i), " · ", lessons[[i]]$titre)))),
    T$ul(class = "sy-sommaire-fin",
      if (length(exs)) lien("exercices", tr("onglet.exercices")),
      if (length(pistes)) lien("pistes", tr("onglet.decouverte")),
      if (length(exs)) lien("corrections", tr("syllabus.corrections")),
      lien("dictionnaire", tr("syllabus.dictionnaire"))))
  titre <- T$header(class = "sy-titre",
    htmltools::div(class = "sy-kicker", module_kicker(module)),
    T$h1(B$titre),
    if (nzchar(B$description)) T$p(class = "sy-description", B$description),
    if (nzchar(B$source)) T$p(class = "sy-meta", tr("accueil.source"), " ", B$source),
    T$p(class = "sy-meta", atelier_reglages()$titre, " · ",
        tr("syllabus.genere", date = format(Sys.Date(), "%d/%m/%Y"))),
    T$p(class = "sy-aide", tr("syllabus.imprimer")))

  corps <- htmltools::tagList(titre, sommaire, sec_lecons, sec_exercices, sec_pistes,
                              sec_corrections, sec_dico)
  css <- paste(c(read_utf8(file.path("www", "atelier.css")), syllabus_css()), collapse = "\n")
  html <- paste0(
    "<!DOCTYPE html>\n<html lang=\"", lang, "\"><head><meta charset=\"utf-8\">",
    "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">",
    "<title>", htmltools::htmlEscape(paste(tr("syllabus.bouton"), "·", B$titre)), "</title>",
    "<style>", css, "</style></head><body class=\"syllabus\">",
    as.character(corps),
    # à l'impression, les encadrés masqués (::: cache) s'ouvrent, puis se referment
    "<script>(function(){var f=[];addEventListener('beforeprint',function(){",
    "f=[].slice.call(document.querySelectorAll('details.encadre-cache:not([open])'));",
    "f.forEach(function(d){d.open=true;});});addEventListener('afterprint',function(){",
    "f.forEach(function(d){d.open=false;});f=[];});})();</script>",
    "</body></html>")
  list(html = html, py = py,
       fichier = paste0("syllabus_", module, "_", lang, ".html"))
}

# Mise en page du syllabus : à l'écran et à l'impression
syllabus_css <- function() paste0('
body.syllabus { max-width: 980px; margin: 0 auto; padding: 2rem 1.5rem 4rem; background: #fff; color: var(--ink-text, #1d2433);
  font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; line-height: 1.55; }
.syllabus h1, .syllabus h2, .syllabus h3 { color: var(--ink); line-height: 1.25; }
.sy-titre { padding: 3rem 0 2rem; border-bottom: 3px solid var(--ink); margin-bottom: 2rem; }
.sy-titre h1 { font-size: 2.4rem; margin: .3rem 0 1rem; }
.sy-kicker { font-size: .8rem; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; color: var(--amber); }
.sy-description { font-size: 1.15rem; max-width: 46rem; }
.sy-meta { color: var(--muted); font-size: .9rem; margin: .2rem 0; }
.sy-aide { margin-top: 1.5rem; padding: .6rem .9rem; background: var(--paper-2); border-radius: .5rem; font-size: .9rem; }
.sy-sommaire ol, .sy-sommaire ul { padding-left: 1.4rem; }
.sy-sommaire li { margin: .2rem 0; }
.sy-sommaire a { color: var(--ink); text-decoration: none; }
.sy-sommaire-fin { list-style: none; padding-left: 0 !important; margin-top: 1rem; font-weight: 600; }
.sy-partie { margin: 3rem 0 0; padding: .4rem 0; border-bottom: 1px solid var(--line); font-size: .85rem; font-weight: 700;
  letter-spacing: .06em; text-transform: uppercase; color: var(--muted); }
.sy-lecon, .sy-section { margin-top: 2.5rem; }
.sy-lecon > h1, .sy-section > h1 { font-size: 1.9rem; margin: .2rem 0 .4rem; }
.sy-resume { color: var(--muted); font-size: 1.05rem; }
.sy-fil-rouge { border-left: 3px solid #b03a2e; padding: .3rem .8rem; background: #fbf3f2; }
.sy-carte, .sy-exercice, .sy-piste { margin: 1.6rem 0; }
.sy-carte > h2, .sy-piste > h2 { font-size: 1.3rem; border-bottom: 1px solid var(--line); padding-bottom: .3rem; }
.sy-groupe { font-size: 1.15rem; margin-top: 2rem; color: var(--ink-2) !important; }
.sy-exercice > h3 { font-size: 1.1rem; display: flex; flex-wrap: wrap; gap: .5rem; align-items: center; }
.sy-num { display: inline-block; min-width: 2.2rem; margin-right: .4rem; color: var(--amber); font-variant-numeric: tabular-nums; }
.sy-bloc { margin: .7rem 0; }
.sy-etiquette { font-size: .8rem; font-weight: 600; color: var(--muted); margin-bottom: .2rem; }
.syllabus .badge { font-size: .72rem; font-weight: 600; padding: .15rem .5rem; border-radius: 999px; background: var(--paper-2); color: var(--ink); }
.syllabus table { border-collapse: collapse; margin: .6rem 0; font-size: .9rem; }
.syllabus th, .syllabus td { border-bottom: 1px solid var(--line); padding: .3rem .6rem; text-align: left; vertical-align: top; }
.syllabus .card-text { max-width: none; }
.syllabus .btn-copier, .syllabus .chunk-badge, .syllabus .slide-controls { display: none !important; }
/* Diapositives : toutes visibles, l une sous l autre */
.syllabus .slide-deck { counter-reset: diapo; }
.syllabus .slide-stage { aspect-ratio: auto; overflow: visible; box-shadow: none; border: 0; background: none; max-width: none; }
.syllabus .slide-frame { position: static; display: block !important; animation: none; overflow: visible; font-size: 15px;
  padding: 1.2rem 1.6rem; margin: 0 0 1rem; border: 1px solid var(--line); border-radius: .5rem; background: #fff;
  counter-increment: diapo; }
.syllabus .slide-frame::before { content: "', tr("syllabus.diapo"), ' " counter(diapo);
  display: block; font-size: .72rem; font-weight: 700; letter-spacing: .06em; text-transform: uppercase; color: var(--muted); margin-bottom: .6rem; }
.syllabus .slide-frame .fragment { opacity: 1 !important; transform: none !important; }
.syllabus .callout-notes { display: block !important; font-size: .85rem !important; }
.syllabus .code-viewer-inline { overflow-x: auto; margin: .5rem 0; }
@media print {
  body.syllabus { max-width: none; padding: 0; font-size: 10.5pt; }
  .sy-aide { display: none; }
  .sy-titre { min-height: 40vh; }
  .sy-sommaire, .sy-lecon, .sy-section { break-before: page; }
  .sy-partie + .sy-lecon { break-before: avoid; }
  .sy-partie { break-before: page; break-after: avoid; }
  h1, h2, h3, .sy-etiquette { break-after: avoid; }
  .slide-frame, .callout, pre, .code-plot, .code-viewer-inline, tr, .sy-exercice > h3 { break-inside: avoid; }
  pre { white-space: pre-wrap; word-break: break-word; }
  a { color: inherit; text-decoration: none; }
}
')
