# Fonte: sites das 34 prefeituras. Tenta a busca do WordPress; se nao houver, le a pagina de noticias.
source("scripts/comum.R"); suppressPackageStartupMessages(library(rvest))
TERMOS <- c("alagamento", "chuva", "defesa civil", "calor")
ler_wp <- function(j, m, site) { if (!is.data.frame(j) || !nrow(j)) return(NULL)
  item("Prefeitura", m, substr(j$date, 1, 10), html_text2(read_html(paste0("<p>", paste(j$title$rendered, collapse = "</p><p>"), "</p>")) |> html_elements("p")), site, j$link) }
ler_pagina <- function(h, m, url) { a <- html_elements(h, "a[href]"); t <- html_text2(a)
  ok <- nchar(t) > 25 & nchar(t) < 260; if (!any(ok)) return(NULL)
  l <- url_absolute(html_attr(a[ok], "href"), url)
  item("Prefeitura", m, NA, stri_replace_all_regex(t[ok], "\\s+", " "), stri_extract_first_regex(url, "(?<=//)[^/]+"), l) |> distinct(link, .keep_all = TRUE) }
if (sys.nframe() == 0) rodar("prefeituras", function() {
  s <- read_csv("config/prefeituras.csv", show_col_types = FALSE); sit <- list(); r <- list()
  for (i in seq_len(nrow(s))) { b <- s$site[i]; m <- s$municipio[i]; via <- "sem resposta"; achou <- list()
    for (t in TERMOS) { x <- tryCatch(fromJSON(baixar(paste0(b, "/wp-json/wp/v2/posts?per_page=50&_fields=date,link,title&search=", URLencode(t), "&after=", DESDE, "T00:00:00"), tentativas = 1)), error = function(e) "erro")
      if (is.character(x)) break
      via <- "busca do site"; achou[[t]] <- ler_wp(x, m, stri_extract_first_regex(b, "(?<=//)[^/]+")); Sys.sleep(1) }
    if (via == "sem resposta") for (u in unique(c(b, s$noticias[i]))) if (!is.na(u)) {
      h <- tryCatch(read_html(baixar(u, tentativas = 1)), error = function(e) NULL)
      if (!is.null(h)) { via <- "pagina atual"; achou[[u]] <- ler_pagina(h, m, u) }; Sys.sleep(1) }
    a <- bind_rows(achou); sit[[i]] <- tibble(municipio = m, site = b, leitura = via, itens = nrow(a), quando = agora()); r[[i]] <- a }
  sit <- bind_rows(sit); write_csv(sit, "dados/situacao_prefeituras.csv")
  if (sum(sit$leitura != "sem resposta") < 10) stop("menos de 10 prefeituras responderam")
  guardar(r, "prefeituras") })
