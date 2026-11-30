# ============================================================================
# viewer.R — le « Viewer » : les résultats HTML (tableaux gt), affichés comme
# dans RStudio, dans un cadre isolé (iframe sans script ni ressource externe).
# Nouveau type d'objet : une entrée « classe R = fonction -> HTML » dans
# VIEWER_TYPES (sans JavaScript : les htmlwidgets ne s'y affichent pas).
# ============================================================================

VIEWER_TYPES <- list(
  gt_tbl = function(x) as.character(gt::as_raw_html(x, inline_css = FALSE))
)

# HTML d'un objet à afficher dans le Viewer, ou NULL si ce n'en est pas un
viewer_html <- function(x) {
  for (cl in names(VIEWER_TYPES)) {
    if (inherits(x, cl)) return(VIEWER_TYPES[[cl]](x))
  }
  NULL
}

# Page de l'iframe : la CSP n'autorise que les styles et les images data:
viewer_page <- function(html) {
  paste0(
    '<!DOCTYPE html><html><head><meta charset="utf-8">',
    '<meta http-equiv="Content-Security-Policy" content="default-src \'none\'; ',
    'style-src \'unsafe-inline\'; img-src data:; font-src data:">',
    '<style>html,body{margin:0;padding:0;background:#fff;}',
    'body{padding:.4rem .6rem;font-family:system-ui,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;}</style>',
    '</head><body>', html, '</body></html>'
  )
}

# sandbox sans allow-scripts ; allow-same-origin pour que atelier.js mesure
# la hauteur du tableau
viewer_frame <- function(html) {
  htmltools::div(
    class = "code-viewer",
    htmltools::tags$iframe(
      class = "viewer-frame", title = "Viewer",
      sandbox = "allow-same-origin", referrerpolicy = "no-referrer",
      srcdoc = viewer_page(html)
    )
  )
}
