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

  # Empreintes comme dans le dépôt : sous Windows, git écrit les fichiers texte
  # avec des fins de ligne CRLF, mais les garde (et Connect les reçoit) en LF
  texte_lf <- tryCatch({
    eol <- system2("git", c("ls-files", "--eol"), stdout = TRUE, stderr = FALSE)
    sub("^\\S+\\s+\\S+\\s+\\S+\\s+", "", eol[startsWith(eol, "i/lf")])
  }, error = function(e) character())
  empreinte <- function(f) {
    b <- readBin(f, "raw", file.size(f))
    if (f %in% texte_lf && length(b) > 1) {
      cr <- which(b[-length(b)] == as.raw(13) & b[-1] == as.raw(10))
      if (length(cr)) b <- b[-cr]
    }
    tmp <- tempfile(); on.exit(unlink(tmp)); writeBin(b, tmp)
    unname(tools::md5sum(tmp))
  }

  cat("Modules :", paste(modules, collapse = ", "), "\n")
  cat("Fichiers :", length(fichiers), "\n")

  if ("--verifier" %in% commandArgs(TRUE)) {
    if (!file.exists("manifest.json")) stop("manifest.json absent : lancez Rscript deploiement/manifest.R")
    m <- jsonlite::read_json("manifest.json")
    listes <- names(m$files)
    manquants <- setdiff(fichiers, listes)
    en_trop <- setdiff(listes, fichiers)
    communs <- intersect(fichiers, listes)
    modifies <- communs[vapply(communs, empreinte, "") !=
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
    # empreintes recalculées sur les fichiers en LF (voir empreinte())
    txt <- readLines("manifest.json", encoding = "UTF-8")
    m <- jsonlite::read_json("manifest.json")
    for (f in intersect(names(m$files), texte_lf)) {
      avant <- m$files[[f]]$checksum; apres <- empreinte(f)
      if (!identical(avant, apres)) txt <- gsub(avant, apres, txt, fixed = TRUE)
    }
    writeLines(txt, "manifest.json", useBytes = TRUE)
    cat("manifest.json écrit.\n")
  }
})
