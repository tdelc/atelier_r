# ============================================================================
# preparer_db_orignom.R : la base db_orignom du module statactivisme
#
# db_orignom est la base préparée dans la leçon D-03 « Construire ses
# indicateurs ». Ce script exécute le code de cette leçon et enregistre le
# résultat, pour que la base soit déjà chargée dans Découverte et Exercices.
#
# À relancer si db_nais ou le code de la leçon D-03 change, depuis le dossier
# de l'application :
#   Rscript data-raw/preparer_db_orignom.R
#
# Pensez aussi à mettre à jour le dictionnaire :
#   modules/statactivisme/dictionnaires/db_orignom.csv
# ============================================================================

suppressPackageStartupMessages({library(dplyr); library(tidyr)})
source("R/content.R", encoding = "UTF-8")

`%||%` <- function(x, y) if (is.null(x)) y else x

dossier <- "modules/statactivisme"
lecon   <- read_lesson(file.path(dossier, "cours/D-03-construire-ses-indicateurs.md"))

env <- new.env(parent = globalenv())
env$db_nais <- readRDS(file.path(dossier, "db_nais.rds"))

# capture.output() : sans les tableaux que la leçon affiche avec print()
invisible(capture.output(
  for (carte in lecon$cards)
    for (code in card_code(carte))
      eval(parse(text = code, encoding = "UTF-8"), envir = env)
))

saveRDS(env$db_orignom, file.path(dossier, "db_orignom.rds"))
cat("db_orignom :", nrow(env$db_orignom), "lignes x", ncol(env$db_orignom), "colonnes\n")
