# ============================================================================
# Tables du module « webscraping », extraites des copies des pages
# (data-raw/capturer_pages_webscraping.R) avec le code même du cours.
#   Rscript data-raw/preparer_webscraping.R
# ============================================================================

suppressPackageStartupMessages({ library(tidyverse); library(rvest) })
dossier <- "modules/webscraping"
index <- read.csv(file.path(dossier, "pages", "index.csv"), stringsAsFactors = FALSE)
copie <- function(url) read_html(file.path(dossier, "pages", index$fichier[index$url == url][1]))

mois <- c(janvier = 1, "février" = 2, mars = 3, avril = 4, mai = 5, juin = 6, juillet = 7,
          "août" = 8, septembre = 9, octobre = 10, novembre = 11, "décembre" = 12)
date_fr <- function(x) {
  m <- str_match(x, "(\\d+) (\\S+) (\\d{4})")
  make_date(as.integer(m[, 4]), mois[m[, 3]], as.integer(m[, 2]))
}

# --- Actualités de Statbel : une ligne par actualité ---------------------------
actu_to_table <- function(actu) {
  url_article <- actu %>% html_element("h3 a") %>% html_attr("href")
  tibble(
    TX_TITRE     = actu %>% html_element("h3") %>% html_text() %>% str_squish(),
    TX_DATE      = actu %>% html_element("time") %>% html_text() %>% str_squish(),
    TX_CATEGORIE = actu %>% html_element("div.views-field-field-theme") %>% html_text() %>% str_squish(),
    TX_RESUME    = actu %>% html_element("div.views-field-body") %>% html_text() %>% str_squish(),
    TX_TEXTE     = copie(url_article) %>% html_element("div.field--name-body") %>% html_text() %>% str_squish(),
    TX_URL       = url_article
  )
}
pages <- c("https://statbel.fgov.be/fr/nouvelles", paste0("https://statbel.fgov.be/fr/nouvelles?page=", 1:2))
actus <- map_df(pages, function(u) copie(u) %>%
                  html_elements("div.view-news-list div.views-row") %>% map_df(actu_to_table)) %>%
  mutate(DT_PUBLICATION = date_fr(TX_DATE), NB_MOTS = str_count(TX_TEXTE, "\\S+"))
write_csv2(actus, file.path(dossier, "actus_statbel.csv"))

# --- Encadrés de Wikipédia : une ligne par information, pays et encadré ---------
encadre_to_table <- function(encadre) {
  titre <- encadre %>% html_element("caption") %>% html_text() %>% str_squish()
  html_table(encadre) %>% select(X1, X2) %>%
    mutate(across(everything(), as.character)) %>%
    rename(TX_CATEGORIE = X1, TX_INFO = X2) %>%
    mutate(TX_ENCADRE = if_else(is.na(titre) | titre == "", "(sans titre)", titre))
}
pays <- c("France", "Belgique", "Allemagne", "Espagne", "Italie", "Danemark")
encadres <- map_df(pays, function(p) {
  page <- copie(paste0("https://fr.wikipedia.org/wiki/", p))
  page %>% html_elements("div.infobox_v3 > table") %>% map_df(encadre_to_table) %>%
    mutate(TX_PAGE = page %>% html_element("span.mw-page-title-main") %>% html_text())
}) %>%
  mutate(across(starts_with("TX_"), str_squish)) %>%
  select(TX_PAGE, TX_ENCADRE, TX_CATEGORIE, TX_INFO)
write_csv2(encadres, file.path(dossier, "encadres_pays.csv"))

cat(nrow(actus), "actualités ;", nrow(encadres), "lignes d'encadrés\n")
print(count(actus, TX_CATEGORIE, sort = TRUE))
print(count(encadres, TX_PAGE))
