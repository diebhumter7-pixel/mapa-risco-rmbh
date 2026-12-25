# Fonte: diarios oficiais das prefeituras, pelo Querido Diario (Open Knowledge Brasil).
# Aqui aparecem decretos de emergencia e calamidade, obras e planos de contingencia.
source("scripts/comum.R")
ler_diario <- function(j, m) { g <- j$gazettes; if (is.null(g) || !length(g)) return(NULL)
  tr <- vapply(g$excerpts, function(e) stri_replace_all_regex(paste(unlist(e), collapse = " "), "<[^>]+>|\\s+", " "), "")
  tibble(municipio = m, data = substr(g$date, 1, 10), link = g$url,
    emergencia = stri_detect_regex(norm(tr), "situacao de emergencia|calamidade publica"),
    calor = stri_detect_regex(norm(tr), "onda de calor|calor extremo|altas temperaturas"),
    chuva = stri_detect_regex(norm(tr), "alaga|inunda|enchente|desliza|chuva"), status = "conferir no diario", coletado = agora()) }
if (sys.nframe() == 0) rodar("diarios_oficiais", function() {
  co <- coords(); falhas <- 0; seguidas <- 0; r <- list()
  qs <- c('"situação de emergência" | "calamidade pública"', '"onda de calor" | alagamento | inundação')
  for (i in seq_len(nrow(co))) for (q in qs) {
    u <- paste0("https://api.queridodiario.ok.org.br/gazettes?territory_ids=", co$ibge[i], "&querystring=", URLencode(q, reserved = TRUE),
      "&published_since=", DESDE, "&size=100&excerpt_size=400&number_of_excerpts=2&sort_by=descending_date")
    tryCatch({ j <- fromJSON(baixar(u, tentativas = 2)); seguidas <- 0; r[[length(r) + 1]] <- ler_diario(j, co$municipio[i]) },
      error = function(e) { falhas <<- falhas + 1; seguidas <<- seguidas + 1 })
    if (seguidas >= 6) stop("Querido Diario fora do ar: 6 falhas seguidas")
    Sys.sleep(1.5)
  }
  if (falhas > nrow(co)) stop("muitas falhas: ", falhas)
  r <- bind_rows(r); if (nrow(r)) acumular(filter(r, emergencia | calor | chuva), "dados/diarios.csv", c("municipio", "link")); nrow(r) })
