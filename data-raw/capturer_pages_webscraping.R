# ============================================================================
# Copies des pages web du module « webscraping » : le bac à sable n'a pas
# accès à Internet, read_html() y lit ces copies (R/sandbox.R).
#   Rscript data-raw/capturer_pages_webscraping.R
# Une requête par seconde au plus. Les scripts, styles et images sont
# retirés : la structure HTML, elle, est intacte.
# ============================================================================

library(xml2)
library(rvest)

dossier <- "modules/webscraping/pages"
dir.create(dossier, showWarnings = FALSE, recursive = TRUE)
index <- data.frame(url = character(), fichier = character(), capture = character())

# Retirés : ce que le cours n'utilise pas (menus, références et boîtes de
# navigation de Wikipédia, appels de note hors de l'encadré, attributs
# techniques, images)
nettoyer <- function(doc) {
  xml_remove(xml_find_all(doc, paste(
    "//script | //style | //noscript | //svg | //link | //iframe | //nav | //comment()",
    "//div[contains(@class, 'reflist') or contains(@class, 'references') or contains(@class, 'navbox')]",
    "//ol[contains(@class, 'references')] | //table[contains(@class, 'navbox')]",
    "//div[@id = 'mw-navigation' or @id = 'catlinks' or contains(@class, 'vector-header')]",
    "//@*[starts-with(name(), 'data-')] | //img/@srcset | //a/@title",
    "//@typeof | //@about | //@rel | //@role | //@aria-hidden | //@aria-label | //@tabindex",
    "//sup[contains(@class, 'reference')][not(ancestor::div[contains(@class, 'infobox_v3')])]",
    "//div[contains(@class, 'bandeau')] | //table[contains(@class, 'bandeau')]", sep = " | ")))
  for (img in xml_find_all(doc, "//img")) xml_set_attr(img, "src", NULL)
  doc
}

capturer <- function(url, fichier) {
  Sys.sleep(1)
  doc <- nettoyer(read_html(url))
  write_html(doc, file.path(dossier, fichier), options = c("format", "no_declaration"))
  index[nrow(index) + 1, ] <<- list(url, fichier, format(Sys.time(), "%Y-%m-%d %H:%M"))
  cat(fichier, round(file.size(file.path(dossier, fichier)) / 1e3), "ko\n")
  doc
}

# --- Statbel : trois pages d'actualités et leurs trente articles ---------------
for (p in 0:2) {
  url <- if (p == 0) "https://statbel.fgov.be/fr/nouvelles" else
    paste0("https://statbel.fgov.be/fr/nouvelles?page=", p)
  page <- capturer(url, sprintf("statbel_nouvelles_%d.html", p))
  if (p == 0) index[nrow(index) + 1, ] <- list("https://statbel.fgov.be/fr/nouvelles?page=0",
                                               "statbel_nouvelles_0.html", index$capture[nrow(index)])
  liens <- page %>% html_elements("div.view-news-list div.views-row h3 a") %>% html_attr("href")
  liens <- url_absolute(liens, "https://statbel.fgov.be")
  for (i in seq_along(liens))
    capturer(liens[i], sprintf("statbel_article_%d_%02d.html", p, i))
}

# --- Wikipédia : six pays -----------------------------------------------------
for (pays in c("France", "Belgique", "Allemagne", "Espagne", "Italie", "Danemark"))
  capturer(paste0("https://fr.wikipedia.org/wiki/", pays), paste0("wikipedia_", tolower(pays), ".html"))

write.csv(index, file.path(dossier, "index.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat(nrow(index), "adresses ->", length(unique(index$fichier)), "fichiers,",
    round(sum(file.size(file.path(dossier, unique(index$fichier)))) / 1e6, 1), "Mo\n")
