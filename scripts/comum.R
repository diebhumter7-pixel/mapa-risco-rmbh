# Funcoes usadas por todos os robos.
suppressPackageStartupMessages({library(xml2); library(jsonlite); library(dplyr); library(readr); library(stringi)})
options(HTTPUserAgent = "mapa-risco-rmbh/1.0 (+https://github.com/diebhumter7-pixel/mapa-risco-rmbh)", timeout = 60)
norm <- function(x) stri_trans_tolower(stri_trans_general(trimws(x), "Latin-ASCII"))
MUN <- read_csv("config/municipios.csv", show_col_types = FALSE)
agora <- function() format(Sys.time(), "%Y-%m-%d %H:%M:%S", tz = "America/Sao_Paulo")
baixar <- function(url, destino = tempfile(), tentativas = 3) {
  for (i in seq_len(tentativas)) {
    ok <- tryCatch(download.file(url, destino, quiet = TRUE, mode = "wb") == 0, error = function(e) FALSE, warning = function(w) FALSE)
    if (ok) return(destino)
    Sys.sleep(6 * i)
  }
  stop("fonte nao respondeu: ", sub("^https?://([^/]+).*", "\\1", url))
}
# Junta o novo ao antigo sem repetir a chave. O registro antigo fica.
acumular <- function(novo, arq, chave) {
  novo <- mutate(novo, across(everything(), as.character))
  if (file.exists(arq)) novo <- bind_rows(read_csv(arq, col_types = cols(.default = "c")), novo)
  novo <- distinct(novo, across(all_of(chave)), .keep_all = TRUE)
  write_csv(novo, arq, na = ""); invisible(novo)
}
registrar <- function(robo, status, linhas, obs = "") {
  l <- tibble(quando = agora(), robo = robo, status = status, linhas = as.character(linhas), obs = obs)
  write_csv(l, "dados/execucoes.csv", append = file.exists("dados/execucoes.csv"))
}
# Falha fica registrada e derruba a execucao, para o GitHub avisar.
rodar <- function(robo, f) tryCatch({ n <- f(); registrar(robo, "ok", n) },
  error = function(e) { registrar(robo, "falha", 0, conditionMessage(e)); message(conditionMessage(e)); quit(status = 1) })

# Codigo do IBGE e centro de cada municipio. Busca uma vez e guarda.
coords <- function() {
  arq <- "config/coordenadas.csv"
  if (file.exists(arq)) return(read_csv(arq, show_col_types = FALSE))
  ib <- fromJSON(baixar("https://servicodados.ibge.gov.br/api/v1/localidades/estados/31/municipios"))
  k <- match(norm(MUN$municipio), norm(ib$nome)); if (anyNA(k)) stop("municipio sem codigo IBGE")
  r <- bind_rows(lapply(k, function(i) { Sys.sleep(0.5)
    c0 <- fromJSON(baixar(paste0("https://servicodados.ibge.gov.br/api/v3/malhas/municipios/", ib$id[i], "/metadados")))$centroide
    tibble(municipio = ib$nome[i], ibge = ib$id[i], lat = as.numeric(c0$latitude), lon = as.numeric(c0$longitude)) }))
  write_csv(r, arq); r
}
# HISTORICO=1 busca os ultimos 3 anos. Sem isso, so os ultimos 5 dias.
HISTORICO <- Sys.getenv("HISTORICO") %in% c("1", "true")
DESDE <- if (HISTORICO) seq(Sys.Date(), length.out = 2, by = "-3 years")[2] else Sys.Date() - 5
OCORRE <- "alaga|inunda|enchente|enxurrada|transbord|desliza|desab|soterr|ilhad|temporal|chuva|granizo|calor|falta de agua|calamidade|situacao de emergencia"
PREVE <- "alerta|previs|pode |podem |deve |risco de|aviso|como se proteger|confira"
qual_tema <- function(t) { t <- norm(t); case_when(stri_detect_regex(t, "calamidade|situacao de emergencia") ~ "decreto",
  stri_detect_regex(t, "calor|falta de agua") ~ "calor", stri_detect_regex(t, "desliza|soterr|desab") ~ "deslizamento",
  stri_detect_regex(t, OCORRE) ~ "chuva", TRUE ~ NA_character_) }
# Formato unico de toda noticia ou ato coletado.
item <- function(fonte, municipio, data, titulo, veiculo, link) {
  tibble(fonte, municipio, tema = qual_tema(titulo), data = as.character(data), veiculo, titulo = trimws(titulo), link,
    cita_cidade = ifelse(stri_detect_fixed(norm(titulo), norm(municipio)), "titulo", "conferir no texto"),
    previsao = stri_detect_regex(norm(titulo), PREVE), status = "revisar", coletado = agora()) |>
    filter(!is.na(tema), !stri_detect_regex(norm(titulo), "vespasiano correa"))
}
# Cidade da lista citada no texto (NA se nenhuma). Nome mais longo primeiro.
cidade_no_texto <- function(t) { m <- MUN$municipio[order(-nchar(MUN$municipio))]
  vapply(norm(t), function(x) { i <- which(stri_detect_regex(x, paste0("\\b", norm(m), "\\b"))); if (length(i)) m[i[1]] else NA_character_ }, "", USE.NAMES = FALSE) }
guardar <- function(r, nome) { r <- bind_rows(r); if (is.null(r) || !nrow(r)) return(0L); acumular(r, "dados/noticias.csv", c("municipio", "link")); nrow(r) }
