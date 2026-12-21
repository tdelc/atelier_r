# ============================================================================
# render.R — affichage : code R coloré, résultats, markdown avec encadrés
# ============================================================================

esc <- function(x) htmltools::htmlEscape(x)

# --- Coloration syntaxique R (getParseData) -------------------------------------

TOKEN_CLASS <- c(
  SYMBOL_FUNCTION_CALL = "tk-fn", STR_CONST = "tk-str", NUM_CONST = "tk-num",
  COMMENT = "tk-com", SYMBOL_SUB = "tk-arg", SYMBOL = "tk-sym",
  LEFT_ASSIGN = "tk-op", RIGHT_ASSIGN = "tk-op", EQ_ASSIGN = "tk-op",
  PIPE = "tk-op", SPECIAL = "tk-op", EQ = "tk-op", NE = "tk-op", GT = "tk-op",
  GE = "tk-op", LT = "tk-op", LE = "tk-op", AND = "tk-op", OR = "tk-op",
  AND2 = "tk-op", OR2 = "tk-op", "'!'" = "tk-op", "'~'" = "tk-op",
  "'+'" = "tk-op", "'-'" = "tk-op", "'*'" = "tk-op", "'/'" = "tk-op",
  "'^'" = "tk-op", "'$'" = "tk-op", "':'" = "tk-op", "'?'" = "tk-op",
  IF = "tk-kw", ELSE = "tk-kw", FOR = "tk-kw", WHILE = "tk-kw",
  FUNCTION = "tk-kw", IN = "tk-kw", NULL_CONST = "tk-num", EQ_SUB = "tk-op"
)

highlight_r <- function(code) {
  pd <- tryCatch({
    p <- parse(text = code, keep.source = TRUE)
    utils::getParseData(p)
  }, error = function(e) NULL)
  if (is.null(pd) || !nrow(pd)) return(esc(code))
  pd <- pd[pd$terminal, , drop = FALSE]
  pd <- pd[order(pd$line1, pd$col1), , drop = FALSE]

  out <- character()
  pos <- 1L
  n <- nchar(code)
  for (i in seq_len(nrow(pd))) {
    txt <- pd$text[i]
    if (!nzchar(txt)) next
    at <- regexpr(txt, substr(code, pos, n), fixed = TRUE)
    if (at < 0) next
    start <- pos + at - 1L
    if (start > pos) out <- c(out, esc(substr(code, pos, start - 1L)))
    cls <- TOKEN_CLASS[pd$token[i]]
    if (pd$token[i] == "NUM_CONST" && txt %in% c("TRUE", "FALSE", "NA", "NULL"))
      cls <- "tk-num"
    piece <- esc(txt)
    out <- c(out, if (is.na(cls)) piece else sprintf('<span class="%s">%s</span>', cls, piece))
    pos <- start + nchar(txt)
  }
  if (pos <= n) out <- c(out, esc(substr(code, pos, n)))
  paste(out, collapse = "")
}

# Coloration Python, par expressions régulières
PY_KEYWORDS <- c("and", "as", "assert", "async", "await", "break", "class", "continue",
                 "def", "del", "elif", "else", "except", "finally", "for", "from",
                 "global", "if", "import", "in", "is", "lambda", "nonlocal", "not",
                 "or", "pass", "raise", "return", "try", "while", "with", "yield")

PY_TOKEN_RE <- paste0(
  "(#[^\\n]*)",                                                   # 1 commentaire
  "|((?:[rRbBfFuU]{1,2})?(?:\"\"\"[\\s\\S]*?\"\"\"|'''[\\s\\S]*?'''",
  "|\"(?:\\\\.|[^\"\\\\\\n])*\"|'(?:\\\\.|[^'\\\\\\n])*'))",        # 2 texte
  "|(\\b\\d[\\d_]*(?:\\.\\d+)?(?:[eE][+-]?\\d+)?\\b)",            # 3 nombre
  "|([A-Za-z_][A-Za-z0-9_]*)"                                     # 4 nom
)

highlight_python <- function(code) {
  m <- gregexpr(PY_TOKEN_RE, code, perl = TRUE)[[1]]
  if (m[1] < 0) return(esc(code))
  cs <- attr(m, "capture.start"); len <- attr(m, "match.length")
  out <- character(); pos <- 1L
  for (i in seq_along(m)) {
    start <- m[i]; stop <- start + len[i] - 1L
    txt <- substr(code, start, stop)
    if (start > pos) out <- c(out, esc(substr(code, pos, start - 1L)))
    grp <- unname(which(cs[i, ] == start & attr(m, "capture.length")[i, ] > 0))[1]
    cls <- if (identical(grp, 1L)) "tk-com"
      else if (identical(grp, 2L)) "tk-str"
      else if (identical(grp, 3L)) "tk-num"
      else if (txt %in% c("True", "False", "None")) "tk-num"
      else if (txt %in% PY_KEYWORDS) "tk-kw"
      else if (grepl("^\\(", substr(code, stop + 1L, stop + 1L))) "tk-fn"
      else NA_character_
    out <- c(out, if (is.na(cls)) esc(txt) else sprintf('<span class="%s">%s</span>', cls, esc(txt)))
    pos <- stop + 1L
  }
  if (pos <= nchar(code)) out <- c(out, esc(substr(code, pos, nchar(code))))
  paste(out, collapse = "")
}

code_block <- function(code, copy = TRUE, lang = "r") {
  htmltools::div(
    class = "code-wrap",
    if (copy) htmltools::tags$button(
      type = "button", class = "btn-copier", title = tr("code.copier_titre"),
      `data-code` = code, htmltools::HTML(tr("code.copier"))
    ),
    htmltools::tags$pre(class = paste("code-r", if (identical(lang, "python")) "code-py"),
                        .noWS = c("inside", "outside"),
                        htmltools::tags$code(.noWS = c("inside", "outside"),
                                             htmltools::HTML(if (identical(lang, "python"))
                                               highlight_python(code) else highlight_r(code))))
  )
}

# --- Résultats d'exécution : commandes et sorties intercalées --------------------

render_run <- function(run, show_source = TRUE, copy = FALSE) {
  if (length(run$blocked)) {
    return(htmltools::tagList(
      if (show_source && nzchar(trimws(run$code %||% ""))) code_block(run$code, copy = copy),
      htmltools::div(
        class = "res-blocked",
        htmltools::tags$strong(tr("code.non_execute")),
        htmltools::tags$ul(lapply(run$blocked, htmltools::tags$li))
      )
    ))
  }
  pieces <- list()
  buf_src <- character()
  flush_src <- function() {
    if (length(buf_src) && show_source)
      pieces[[length(pieces) + 1]] <<- code_block(paste(buf_src, collapse = "\n"), copy = copy)
    buf_src <<- character()
  }
  for (it in run$items) {
    if (it$type == "source") { buf_src <- c(buf_src, it$text); next }
    flush_src()
    pieces[[length(pieces) + 1]] <- switch(
      it$type,
      output  = htmltools::tags$pre(class = "code-out", .noWS = "inside", prefix_lines(it$text)),
      plot    = htmltools::div(class = "code-plot", htmltools::tags$img(src = it$src, alt = tr("code.graphique"))),
      html    = viewer_frame(it$html),
      message = htmltools::HTML(sprintf('<div class="res-message">%s</div>', esc(it$text))),
      warning = htmltools::HTML(sprintf('<div class="res-warning"><strong>%s </strong>%s</div>', tr("code.avertissement"), esc(it$text))),
      error   = htmltools::div(
        class = "res-error",
        htmltools::HTML(sprintf('<div class="res-msg"><strong>%s </strong>%s</div>', tr("code.erreur"), esc(it$text))),
        if (nzchar(it$hint %||% "")) htmltools::div(class = "res-hint", it$hint)
      )
    )
  }
  flush_src()
  htmltools::tagList(pieces)
}

prefix_lines <- function(x) {
  lines <- strsplit(x, "\n", fixed = TRUE)[[1]]
  paste0("#> ", lines, collapse = "\n")
}

`%||%` <- function(a, b) if (is.null(a)) b else a

# --- Markdown avec encadrés « ::: nom … ::: » ------------------------------------
# usage, piege, note, etape, et pour les diapositives : incremental, centre,
# notes, colonnes (colonnes séparées par une ligne « ||| »).
# Contenu masqué jusqu'au clic : « ::: cache Titre », ou « cache » après le nom
# d'un encadré (« ::: piege cache Titre »). Titre facultatif.

# « ::: piege cache Titre » -> list(nom, cache, titre)
md_box_ouverture <- function(l) {
  reste <- trimws(sub("^:::\\s*", "", sub("cach\u00e9", "cache", l, fixed = TRUE)))
  nom <- sub("^([a-z]+).*$", "\\1", reste)
  reste <- trimws(substring(reste, nchar(nom) + 1L))
  cache <- identical(nom, "cache")
  if (!cache && grepl("^cache(\\s|$)", reste)) {
    cache <- TRUE
    reste <- trimws(substring(reste, 6L))
  }
  list(nom = nom, cache = cache, titre = if (cache) reste else "")
}

md_box <- function(ouverture, box_buf, render) {
  box <- ouverture$nom
  if (ouverture$cache) {
    titre <- if (nzchar(ouverture$titre)) gsub("^<p>|</p>\\s*$", "", render(ouverture$titre))
      else esc(tr("encadre.afficher"))
    return(sprintf('<details class="callout callout-%s encadre-cache"><summary>%s</summary><div class="cache-contenu">%s</div></details>',
                   box, titre, render(box_buf)))
  }
  if (identical(box, "colonnes")) {
    sep <- grepl("^\\|\\|\\|\\s*$", box_buf)
    grp <- cumsum(sep)
    cols <- lapply(split(box_buf[!sep], grp[!sep]), function(x) sprintf('<div class="col-diapo">%s</div>', render(x)))
    return(sprintf('<div class="colonnes">%s</div>', paste(cols, collapse = "")))
  }
  titre <- if (identical(box, "notes")) sprintf('<div class="notes-titre">%s</div>', esc(tr("diapo.notes_titre"))) else ""
  sprintf('<div class="callout callout-%s">%s%s</div>', box, titre, render(box_buf))
}

# Images : « images/… » est cherché dans le dossier du module ; une image
# seule dans son paragraphe devient une figure, son titre une légende.
md_images <- function(html, module, lang) {
  if (!is.null(module)) {
    m <- gregexpr('src="images/[^"]+"', html)
    regmatches(html, m) <- lapply(regmatches(html, m), function(x) vapply(x, function(src) {
      f <- utils::URLdecode(sub('^src="images/(.*)"$', "\\1", src))
      sprintf('src="%s"', image_url(module, f, lang))
    }, "", USE.NAMES = FALSE))
  }
  # taille : ![…](images/x.png){width=300} (pixels) ou {width=50%}
  html <- gsub('(<img [^>]*?) ?/>\\{width=([0-9.]+)(px|%|em)?\\}', '\\1 style="width:\\2\\3" />', html, perl = TRUE)
  html <- gsub('style="width:([0-9.]+)" />', 'style="width:\\1px" />', html, fixed = FALSE)
  html <- gsub('<p>(<img [^>]*?) title="([^"]*)"([^>]*?) />\\s*</p>',
               '<figure class="md-figure">\\1\\3 /><figcaption>\\2</figcaption></figure>', html, perl = TRUE)
  gsub("<img ", '<img class="md-img" loading="lazy" ', html, fixed = TRUE)
}

md_to_html <- function(text, module = NULL, lang = langue()) {
  if (is.null(text) || !nzchar(trimws(text))) return(htmltools::HTML(""))
  lines <- strsplit(text, "\n", fixed = TRUE)[[1]]
  out <- character(); buf <- character(); box <- NULL; box_buf <- character()
  render <- function(x) commonmark::markdown_html(paste(x, collapse = "\n"),
                                                  extensions = TRUE)
  for (l in lines) {
    if (is.null(box) && grepl("^:::\\s*[a-z]+", l)) {
      out <- c(out, render(buf)); buf <- character()
      box <- md_box_ouverture(l)
    } else if (!is.null(box) && grepl("^:::\\s*$", l)) {
      out <- c(out, md_box(box, box_buf, render))
      box <- NULL; box_buf <- character()
    } else if (!is.null(box)) {
      box_buf <- c(box_buf, l)
    } else {
      buf <- c(buf, l)
    }
  }
  if (!is.null(box)) out <- c(out, md_box(box, box_buf, render))
  out <- c(out, render(buf))
  htmltools::HTML(md_images(paste(out, collapse = "\n"), module, lang))
}
