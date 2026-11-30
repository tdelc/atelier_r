# ============================================================================
# manifest.json pour Posit Connect (déploiement depuis une branche GitHub).
# Connect ne déploie que les fichiers listés dans le manifest : on n'y met que
# ceux des modules chargés selon atelier.txt (« langages: »), sans les tests
# ni la documentation. Les paquets R et leurs versions sont ceux de votre
# poste : lancez ce script là où l'application tourne correctement.
#
#   Rscript deploiement/manifest.R             écrit manifest.json
#   Rscript deploiement/manifest.R --verifier  vérifie qu'il est à jour (CI)
#
# Depuis RStudio : source("deploiement/manifest.R"), à la racine du projet.
# Un paquet jamais chargé par library() ni appelé par paquet::fonction()
# se déclare dans un fichier dependances.R du module (ex. statactivisme).
# ============================================================================

local({
  suppressPackageStartupMessages(library(shiny))
  env <- new.env()
  for (f in list.files("R", full.names = TRUE)) sys.source(f, envir = env, keep.source = FALSE)

  # Fichiers suivis par git (ceux que Connect récupère), sinon ceux du disque
  suivis <- tryCatch(system2("git", "ls-files", stdout = TRUE, stderr = FALSE), error = function(e) character())
  if (!length(suivis))
    suivis <- list.files(".", recursive = TRUE, all.files = FALSE)
  suivis <- suivis[file.exists(suivis)]
  suivis <- suivis[!grepl("(^|/)(__pycache__|sortie)/|\\.pyc$", suivis)]

  modules <- basename(env$list_modules("."))
  langages <- unique(vapply(file.path("modules", modules), env$module_langage, ""))
  dans <- function(dossier) startsWith(suivis, paste0(dossier, "/"))

  garder <- suivis %in% c("app.R", "atelier.txt") |
    dans("R") | dans("i18n") | dans("content") |
    (dans("www") & !(dans("www/python") & !"python" %in% langages)) |
    (dans("data") & "r" %in% langages) |
    Reduce(`|`, lapply(file.path("modules", modules), dans), FALSE)
  fichiers <- sort(suivis[garder])

  cat("Modules :", paste(modules, collapse = ", "), "\n")
  cat("Fichiers :", length(fichiers), "\n")

  if ("--verifier" %in% commandArgs(TRUE)) {
    if (!file.exists("manifest.json")) stop("manifest.json absent : lancez Rscript deploiement/manifest.R")
    m <- jsonlite::read_json("manifest.json")
    listes <- names(m$files)
    manquants <- setdiff(fichiers, listes)
    en_trop <- setdiff(listes, fichiers)
    communs <- intersect(fichiers, listes)
    modifies <- communs[unname(tools::md5sum(communs)) !=
                          vapply(m$files[communs], function(x) x$checksum, "")]
    for (x in list(list("absents du manifest", manquants), list("listés mais inutiles", en_trop),
                   list("modifiés depuis le manifest", modifies)))
      if (length(x[[2]])) cat("\n", length(x[[2]]), " fichier(s) ", x[[1]], " :\n  ",
                              paste(utils::head(x[[2]], 15), collapse = "\n  "), "\n", sep = "")
    if (length(manquants) || length(en_trop) || length(modifies)) {
      cat("\nmanifest.json n'est plus à jour : relancez Rscript deploiement/manifest.R\n")
      quit(status = 1)
    }
    cat("manifest.json à jour.\n")
  } else {
    rsconnect::writeManifest(appDir = ".", appFiles = fichiers)
    cat("manifest.json écrit.\n")
  }
})
