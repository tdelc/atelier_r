# ============================================================================
# preparer_population.R : la base POPULATION du module statactivisme
#
# POPULATION est la base des leçons sur les sondages (partie E), créée au début
# de la leçon E-02 « Extrapoler » à partir de db_orignom. Ce script exécute le
# code de cette première carte et enregistre le résultat, pour que la base soit
# déjà chargée dans Découverte et Exercices.
#
# À relancer si db_orignom ou ce code change, depuis le dossier de
# l'application, après preparer_db_orignom.R :
#   Rscript data-raw/preparer_population.R
#
# Pensez aussi à mettre à jour le dictionnaire :
#   modules/statactivisme/dictionnaires/POPULATION.csv
# ============================================================================

suppressPackageStartupMessages(library(dplyr))
source("R/content.R", encoding = "UTF-8")

`%||%` <- function(x, y) if (is.null(x)) y else x

dossier <- "modules/statactivisme"
lecon   <- read_lesson(file.path(dossier, "cours/E-02-extrapoler.md"))

env <- new.env(parent = globalenv())
env$db_orignom <- readRDS(file.path(dossier, "db_orignom.rds"))

for (code in card_code(lecon$cards[[1]]))
  eval(parse(text = code, encoding = "UTF-8"), envir = env)

POPULATION <- env$POPULATION
# Sans les informations d'import du CSV d'origine
attr(POPULATION, "spec") <- NULL
attr(POPULATION, "problems") <- NULL

saveRDS(POPULATION, file.path(dossier, "POPULATION.rds"))
cat("POPULATION :", nrow(POPULATION), "lignes x", ncol(POPULATION), "colonnes\n")
