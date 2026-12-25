# Avisos do INMET (calor, chuva, granizo) que citam cidades da RMBH.
source("scripts/comum.R")
RSS <- "https://apiprevmet3.inmet.gov.br/avisos/rss"
ler_aviso <- function(arq, url) {
  x <- read_xml(arq); xml_ns_strip(x)
  v <- function(n) xml_text(xml_find_first(x, paste0("//", n)))
  muns <- xml_text(xml_find_first(x, "//parameter[valueName='Municipios']/value"))
  m <- stri_match_all_regex(muns, "([^,()]+?) - ([A-Z]{2}) \\((\\d{7})\\)")[[1]]
  m <- m[!is.na(m[, 3]) & m[, 3] == "MG" & norm(m[, 2]) %in% norm(MUN$municipio), , drop = FALSE]
  if (!nrow(m)) return(NULL)
  tibble(municipio = trimws(m[, 2]), ibge = m[, 4], evento = v("event"),
         nivel = c(Moderate = "amarelo", Severe = "laranja", Extreme = "vermelho")[v("severity")],
         inicio = v("onset"), fim = v("expires"), descricao = v("description"), link = url, coletado = agora())
}
if (sys.nframe() == 0) rodar("avisos_inmet", function() {
  links <- unique(xml_text(xml_find_all(read_xml(baixar(RSS)), "//item/link")))
  if (!length(links)) stop("lista de avisos vazia")
  arq <- "dados/avisos.csv"
  ja <- if (file.exists(arq)) read_csv(arq, col_types = cols(.default = "c"))$link else character()
  r <- lapply(setdiff(links, ja), function(u) { Sys.sleep(1); ler_aviso(baixar(u), u) })
  r <- bind_rows(r); if (nrow(r)) acumular(r, arq, c("link", "municipio")); nrow(r) })
