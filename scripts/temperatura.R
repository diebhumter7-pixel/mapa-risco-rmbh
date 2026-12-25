# Temperatura diaria estimada (modelo Open-Meteo) no centro de cada municipio.
# Nao e medicao de termometro. Faixas: Protocolo de Calor da PBH, calibrado so para BH.
source("scripts/comum.R")
faixa <- function(t) as.character(cut(t, c(-Inf, 29.3, 32, 33.2, 34.7, 35.8, Inf), right = TRUE,
  labels = c("normal", "atencao", "faixa 1", "faixa 2", "faixa 3", "faixa 4")))
ler_clima <- function(j, m) tibble(municipio = m, data = j$daily$time, tmax = j$daily$temperature_2m_max,
  tmin = j$daily$temperature_2m_min, chuva_mm = j$daily$precipitation_sum, faixa_bh = faixa(tmax))
# Historico: o arquivo do Open-Meteo cobre os anos passados; a previsao cobre os ultimos dias.
pedir <- function(base, lat, lon, extra) fromJSON(baixar(paste0(base, "?latitude=", lat, "&longitude=", lon,
  "&daily=temperature_2m_max,temperature_2m_min,precipitation_sum&timezone=America%2FSao_Paulo", extra), tentativas = 5))
if (sys.nframe() == 0) rodar("temperatura", function() {
  co <- coords()
  r <- bind_rows(lapply(seq_len(nrow(co)), function(i) { Sys.sleep(0.5)
    d <- ler_clima(pedir("https://api.open-meteo.com/v1/forecast", co$lat[i], co$lon[i], "&past_days=7&forecast_days=1"), co$municipio[i])
    if (HISTORICO) { Sys.sleep(10) # respeita o limite gratuito por minuto
      h <- ler_clima(pedir("https://archive-api.open-meteo.com/v1/archive", co$lat[i], co$lon[i], paste0("&start_date=", DESDE, "&end_date=", Sys.Date() - 7)), co$municipio[i])
      d <- bind_rows(d, filter(h, !is.na(tmax))) }
    d }))
  r <- filter(r, data < as.character(as.Date(agora()))) # so dias fechados
  acumular(r, "dados/temperatura.csv", c("municipio", "data")); nrow(r) })
