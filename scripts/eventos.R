# Registra os eventos climaticos novos, dia apos dia, nas 34 cidades.
# aviso    = o INMET previu (nao prova que aconteceu)
# medido   = estacao do Cemaden registrou
# estimado = o modelo indicou calor ou chuva forte no dia
# noticia  = 2 ou mais materias do mesmo tema na mesma cidade e no mesmo dia, para revisar
source("scripts/comum.R")
le <- function(a) if (file.exists(a)) read_csv(a, col_types = cols(.default = "c")) else NULL
CHUVA_FORTE <- 50   # mm no dia
CALOR <- 35         # graus. Criterio simples e igual para todas.
montar_eventos <- function(av, te, no, ch = NULL) {
  r <- list()
  if (!is.null(av) && nrow(av)) r$a <- av |> transmute(municipio, inicio = substr(inicio, 1, 10), fim = substr(fim, 1, 10),
    tipo = evento, origem = "aviso", detalhe = paste("INMET", nivel), link)
  if (!is.null(te) && nrow(te)) { te <- mutate(te, tmax = as.numeric(tmax), chuva_mm = as.numeric(chuva_mm))
    r$q <- te |> filter(tmax >= CALOR) |> transmute(municipio, inicio = data, fim = data, tipo = "Calor forte", origem = "estimado", detalhe = paste0("max ", tmax, " C"), link = "https://open-meteo.com")
    r$c <- te |> filter(chuva_mm >= CHUVA_FORTE) |> transmute(municipio, inicio = data, fim = data, tipo = "Chuva forte", origem = "estimado", detalhe = paste0(chuva_mm, " mm"), link = "https://open-meteo.com") }
  if (!is.null(ch) && nrow(ch)) r$m <- ch |> mutate(mm = as.numeric(chuva_24h)) |> filter(mm >= CHUVA_FORTE) |> group_by(municipio, data) |> slice_max(mm, n = 1, with_ties = FALSE) |> ungroup() |>
    transmute(municipio, inicio = data, fim = data, tipo = "Chuva forte medida", origem = "medido", detalhe = paste0(estacao, " ", mm, " mm"), link = "https://resources.cemaden.gov.br/dados/311_24.json")
  if (!is.null(no) && nrow(no)) r$n <- no |> filter(cita_cidade == "titulo", !is.na(data), previsao == "FALSE") |> group_by(municipio, tema, data) |>
    summarise(n = n_distinct(veiculo), link = first(link), .groups = "drop") |> filter(n >= 2) |>
    transmute(municipio, inicio = data, fim = data, tipo = paste("Noticia:", tema), origem = "noticia", detalhe = paste(n, "veiculos, revisar"), link)
  bind_rows(r)
}
if (sys.nframe() == 0) rodar("eventos", function() {
  e <- montar_eventos(le("dados/avisos.csv"), le("dados/temperatura.csv"), le("dados/noticias.csv"), le("dados/chuva_medida.csv"))
  if (nrow(e)) acumular(e, "dados/eventos.csv", c("municipio", "inicio", "tipo", "origem", "detalhe")); nrow(e) })
