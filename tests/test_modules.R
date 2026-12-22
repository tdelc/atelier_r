# ============================================================================
# Tests du chargement des modules (dossier modules/) :
#  - chaque module a une description valide, ses données et son contenu
#  - chaque tableau de bord se construit
#  - un nouveau module minimal (module.txt + un CSV) est reconnue
#   Rscript tests/test_modules.R
# ============================================================================
suppressPackageStartupMessages({
  library(shiny); library(dplyr); library(tidyr); library(ggplot2); library(lubridate)
})
for (f in list.files("R", full.names = TRUE)) source(f, encoding = "UTF-8")
ok <- 0; ko <- 0
expect <- function(desc, cond) if (isTRUE(cond)) ok <<- ok + 1 else { ko <<- ko + 1; cat("ÉCHEC :", desc, "\n") }

sandbox_init(); load_modules(); load_dashboards()
load_cours(); load_pistes(); load_exercices()
cat("Modules trouvés :", paste(names(MODULES), collapse = ", "), "\n")
expect("au moins un module", length(MODULES) >= 1)
expect("modules inactifs non chargés", !any(c("naissances", "meteo") %in% names(MODULES)) ||
         all(vapply(file.path("modules", intersect(c("naissances", "meteo"), names(MODULES))), module_actif, TRUE)))
for (b in names(MODULES)) {
  B <- MODULES[[b]]
  expect(paste(b, ": données = tableau"), is.data.frame(B$data) && nrow(B$data) > 0)
  expect(paste(b, ": dictionnaire"), is.data.frame(B$dico) && "variable" %in% names(B$dico))
  expect(paste(b, ": objet dans le bac à sable"), B$objet %in% names(module_datasets(b)))
  if (est_python(b)) {
    expect(paste(b, ": dossier Python"), dir.exists(module_path(b, B$dossier_python)))
    expect(paste(b, ": leçons en Python"), all(vapply(unlist(lapply(cours_de(b, "fr"), function(L)
      Filter(function(s) s$type == "code", unlist(lapply(L$cards, `[[`, "segments"), recursive = FALSE))),
      recursive = FALSE), function(s) s$lang == "python", TRUE)))
  }
  if (!est_python(b)) expect(paste(b, ": code libre exécutable"),
         { r <- sandbox_run(B$code_libre, sandbox_new_env(module_datasets(b))); isTRUE(r$ok) && !length(r$blocked) })
  if (!is.null(B$dash_env)) {
    ui <- tryCatch(B$dash_env$dashboard_ui(b), error = function(e) e)
    expect(paste(b, ": interface du dashboard"), !inherits(ui, "error"))
    if (exists("DASH_CODE", envir = B$dash_env, inherits = FALSE))
      cat(sprintf("  %s : dashboard, %d graphiques\n", b, length(B$dash_env$DASH_CODE)))
  }
  cat(sprintf("  %s : %d leçons, %d pistes, %d exercices\n", b, length(cours_de(b, "fr")),
              length(pistes_de(b, "fr")), length(exercices_de(b, "fr"))))
}
# Chaque image citée (« images/… ») existe dans le module ou sa traduction
for (b in names(MODULES)) {
  dir <- MODULES[[b]]$dir
  for (f in list.files(dir, pattern = "\\.md$", recursive = TRUE, full.names = TRUE)) {
    txt <- paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n")
    cites <- unique(sub('^(\\]\\(|src=")images/', "", regmatches(txt, gregexpr('(\\]\\(|src=")images/[^)" ]+', txt))[[1]]))
    lang <- sub("/.*", "", sub(paste0("^", dir, "/"), "", f))
    for (img in utils::URLdecode(cites))
      expect(paste(b, ":", basename(f), "cite", img),
             file.exists(file.path(dir, "images", img)) ||
             (lang %in% names(LANGUES) && file.exists(file.path(dir, lang, "images", img))))
  }
}
# Chaque langue traduite s'affiche (première leçon de chaque module Python)
for (b in Filter(est_python, names(MODULES))) for (l in setdiff(names(MODULES[[b]]$langs), LANGUE_SOURCE)) {
  L <- cours_de(b, l)[[1]]
  expect(paste(b, ": leçon affichée en", l),
         !inherits(tryCatch(render_lesson(b, L, l), error = function(e) e), "error"))
}

# Syllabus : document complet ; pour Python, un bloc par leçon, piste et correction
if ("communes_py" %in% names(MODULES)) {
  doc <- syllabus_document("communes_py", "fr")
  n_ex <- length(exercices_de("communes_py", "fr")); n_pi <- length(pistes_de("communes_py", "fr"))
  expect("syllabus Python : leçons, exercices, pistes, annexes",
         all(vapply(c("sy-lecon", "sy-exercice", "sy-piste", 'id="corrections"', 'id="dictionnaire"', "dico-table"),
                    grepl, TRUE, doc$html, fixed = TRUE)))
  expect("syllabus Python : code à exécuter dans le navigateur",
         length(doc$py) == length(cours_de("communes_py", "fr")) + n_ex + n_pi)
  expect("syllabus : nom du fichier", identical(doc$fichier, "syllabus_communes_py_fr.html"))
}
if (a_des_dashboards()) expect("interface de l'onglet Dashboard", !inherits(tryCatch(mod_dashboard_ui("dashboard"), error = function(e) e), "error"))
expect("configuration Python", is.list(py_config("fr")) && is.list(py_config("nl")))
expect("textes d'interface", nzchar(tr("cours.suivante", lang = "nl")) && tr("cours.n_cartes", n = 3, lang = "en") == "3 cards")
# Encadrés masqués jusqu'au clic : « ::: cache Titre », « ::: piege cache Titre »
cache <- function(...) as.character(md_to_html(paste(c(...), collapse = "\n"), lang = "fr"))
expect("encadré masqué avec titre",
       grepl('<details class="callout callout-piege encadre-cache"><summary>Et <code>NA</code> ?</summary>',
             cache("::: piege cache Et `NA` ?", "Réponse", ":::"), fixed = TRUE))
expect("encadré masqué sans titre",
       grepl('callout-cache encadre-cache"><summary>Cliquer pour afficher</summary>',
             cache("::: cache", "Réponse", ":::"), fixed = TRUE))
expect("encadré ordinaire inchangé",
       grepl('<div class="callout callout-note"><p>Texte</p>', cache("::: note", "Texte", ":::"), fixed = TRUE))
expect("texte avec un argument nommé c", identical(tr("objets.tableau", l = "3", c = 2L, lang = "fr"), "tableau : 3 × 2"))
expect("panneau des objets avec un tableau", !inherits(tryCatch(env_objects_ui(list2env(list(T1 = data.frame(a = 1)))),
                                                                error = function(e) e), "error"))
# Listes latérales : un thème rétractable par groupe
liste <- as.character(side_list("x", data.frame(id = c("a", "b", "c"), num = "", label = c("A", "B", "C"), sub = "",
                                                group = c("T1", "T2", "T3")), active = "b", ouverts = "T3"))
expect("thèmes : seuls celui de l'entrée active et ceux demandés sont ouverts",
       identical(regmatches(liste, gregexpr('data-groupe="T[123]"( open)?', liste))[[1]],
                 c('data-groupe="T1"', 'data-groupe="T2" open', 'data-groupe="T3" open')))
expect("liste sans thème : pas de groupe rétractable",
       !grepl("<details", as.character(side_list("x", data.frame(id = "a", num = "", label = "A", sub = "", group = ""))), fixed = TRUE))
f_pistes <- tempfile(fileext = ".md")
writeLines(c("# Une", "groupe: Mon thème", "", "Texte.", "", "```r", "1", "```", "", "# Deux", "", "Texte."), f_pistes)
expect("thème d'une piste : clé groupe, sinon « Pistes guidées »",
       identical(vapply(read_pistes(f_pistes), piste_groupe, ""), c("Mon thème", tr("dec.pistes_guidees"))) &&
         identical(trimws(read_pistes(f_pistes)[[1]]$description), "Texte."))
expect("sélecteur de module", !inherits(tryCatch(module_selector("module"), error = function(e) e), "error"))

# --- Un nouveau module minimal, dans un dossier temporaire ---------------------
app <- file.path(tempdir(), "app_test"); unlink(app, recursive = TRUE)
dir.create(file.path(app, "modules", "fruits"), recursive = TRUE)
dir.create(file.path(app, "data"))
writeLines(c("# un module de test", "objet: BDD_FRUITS", "fichier: fruits.csv",
             "titre: Des fruits", "ordre: 1"),
           file.path(app, "modules", "fruits", "module.txt"))
writeLines(c("nom;couleur;prix", "pomme;rouge;2,5", "banane;jaune;1,2", "fraise;rouge;4"),
           file.path(app, "modules", "fruits", "fruits.csv"))
# un second module sans module.txt : ignorée
dir.create(file.path(app, "modules", "brouillon"))
# une troisième, désactivée (« actif: non ») : ignorée, sauf si on demande tout
dir.create(file.path(app, "modules", "archive"))
writeLines(c("objet: BDD_ARCHIVE", "fichier: archive.csv", "actif: non"), file.path(app, "modules", "archive", "module.txt"))
writeLines(c("a;b", "1;2"), file.path(app, "modules", "archive", "archive.csv"))
expect("module inactif listé sur demande", setequal(basename(list_modules(app, inactifs = TRUE)), c("archive", "fruits")))
BASES_SAUVE <- MODULES
load_modules(app)
expect("nouveau module trouvé", identical(names(MODULES), "fruits"))
expect("CSV lu avec le bon séparateur", identical(MODULES$fruits$data$prix, c(2.5, 1.2, 4)))
expect("dictionnaire automatique", identical(MODULES$fruits$dico$variable, c("nom", "couleur", "prix")))
expect("libellé par défaut", identical(MODULES$fruits$libelle, "fruits"))
expect("code libre par défaut", grepl("BDD_FRUITS", MODULES$fruits$code_libre))
r <- sandbox_run('BDD_FRUITS |> filter(couleur == "rouge") |> summarise(m = mean(prix))',
                 sandbox_new_env(module_datasets("fruits")))
expect("nouveau module utilisable dans le bac à sable", isTRUE(r$ok) && abs(r$value$m - 3.25) < 1e-9)
expect("message read_csv cite les données", any(grepl("BDD_FRUITS", sandbox_check('read_csv("x.csv")'))))
dir.create(file.path(app, "modules", "fruits", "images"))
dir.create(file.path(app, "modules", "fruits", "nl", "images"), recursive = TRUE)
writeBin(as.raw(1:4), file.path(app, "modules", "fruits", "images", "pomme.png"))
writeBin(as.raw(1:4), file.path(app, "modules", "fruits", "nl", "images", "pomme.png"))
writeBin(as.raw(1:4), file.path(app, "modules", "fruits", "images", "poire.png"))
h <- as.character(md_to_html('![Une pomme](images/pomme.png "Source : le verger")', "fruits", "fr"))
expect("image du module servie", grepl('src="images-fruits/pomme.png"', h, fixed = TRUE))
expect("titre de l'image en légende", grepl("<figcaption>Source : le verger</figcaption>", h, fixed = TRUE))
expect("image traduite si elle existe",
       grepl('src="images-fruits-nl/pomme.png"', as.character(md_to_html("![](images/pomme.png)", "fruits", "nl")), fixed = TRUE))
expect("sinon image française",
       grepl('src="images-fruits/poire.png"', as.character(md_to_html("![](images/poire.png)", "fruits", "nl")), fixed = TRUE))
expect("texte sans image, en néerlandais",
       identical(as.character(md_to_html("Gewoon tekst.", "fruits", "nl")), "<p>Gewoon tekst.</p>\n"))
h2 <- as.character(md_to_html("![](images/pomme.png) et ![](images/poire.png)", "fruits", "nl"))
expect("deux images dans un paragraphe, en néerlandais",
       grepl("images-fruits-nl/pomme.png", h2, fixed = TRUE) && grepl("images-fruits/poire.png", h2, fixed = TRUE))
h3 <- as.character(md_to_html('![Une pomme](images/pomme.png "Le verger"){width=50%}', "fruits", "fr"))
expect("taille d'une image, avec sa légende", grepl('style="width:50%"', h3, fixed = TRUE) && grepl("<figcaption>Le verger</figcaption>", h3, fixed = TRUE))
expect("taille en pixels par défaut", grepl('style="width:300px"', as.character(md_to_html("![](images/poire.png){width=300}", "fruits", "fr")), fixed = TRUE))
expect("image dans le texte sans légende",
       !grepl("figure", as.character(md_to_html("Voir ![](images/poire.png) ici", "fruits", "fr"))))
expect("réglages par défaut sans atelier.txt", identical(atelier_reglages(app)$titre, "Atelier R"))
writeLines(c("titre: Mon atelier", "icone: python"), file.path(app, "atelier.txt"))
expect("réglages lus dans atelier.txt", identical(atelier_reglages(app)[c("titre", "icone")], list(titre = "Mon atelier", icone = "python")))
expect("tous les langages par défaut", length(atelier_reglages(app)$langages) == 0)
dir.create(file.path(app, "modules", "serpent"))
writeLines(c("objet: serpent", "fichier: serpent.csv", "langage: python"), file.path(app, "modules", "serpent", "module.txt"))
writeLines(c("a;b", "1;2"), file.path(app, "modules", "serpent", "serpent.csv"))
expect("sans « langages: », R et Python chargés", setequal(basename(list_modules(app)), c("fruits", "serpent")))
writeLines(c("titre: Mon atelier", "langages: python"), file.path(app, "atelier.txt"))
expect("« langages: python » ne charge que Python", identical(basename(list_modules(app)), "serpent"))
writeLines(c("titre: Mon atelier", "langages: R, python"), file.path(app, "atelier.txt"))
expect("« langages: R, python » charge les deux", setequal(basename(list_modules(app)), c("fruits", "serpent")))
expect("les tests chargent tout", setequal(basename(list_modules(app, inactifs = TRUE)), c("archive", "fruits", "serpent")))
dir.create(file.path(app, "modules", "fruits", "dictionnaires"))
writeLines(c("# Une ligne par couleur.", "# Source : le verger.", "variable,libelle,type,modalites",
             "couleur,Couleur du fruit,Texte,\"rouge, jaune\""),
           file.path(app, "modules", "fruits", "dictionnaires", "couleurs.csv"))
dir.create(file.path(app, "modules", "fruits", "nl", "dictionnaires"), recursive = TRUE)
writeLines(c("variable,libelle,type,modalites", "kleur,Kleur,Tekst,"),
           file.path(app, "modules", "fruits", "nl", "dictionnaires", "kleuren.csv"))
load_modules(app)
ds <- module_dicos("fruits", "fr")
expect("plusieurs dictionnaires : la table principale d'abord", identical(names(ds), c("BDD_FRUITS", "couleurs")))
expect("description lue dans les lignes « # »", identical(ds$couleurs$description, "Une ligne par couleur. Source : le verger."))
expect("dictionnaire d'une table complémentaire lu", identical(ds$couleurs$dico$modalites, "rouge, jaune"))
expect("dictionnaires traduits : le dossier de la langue remplace le français",
       identical(names(module_dicos("fruits", "nl")), c("BDD_FRUITS", "kleuren")))
expect("fenêtre à onglets", grepl("nav-pills", as.character(dico_modal("fruits")), fixed = TRUE))
doc <- syllabus_document("fruits", "fr")
expect("syllabus R : résultats calculés, sans code Python", length(doc$py) == 0 && grepl("Des fruits", doc$html, fixed = TRUE))
expect("syllabus : un dictionnaire par table", grepl("<code>couleurs</code>", doc$html, fixed = TRUE))
MODULES <- BASES_SAUVE

cat(sprintf("\n%d tests réussis, %d échecs\n", ok, ko)); if (ko) quit(status = 1)
