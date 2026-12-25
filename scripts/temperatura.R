# Temperatura diaria estimada (modelo Open-Meteo) no centro de cada municipio.
# Nao e medicao de termometro. Faixas: Protocolo de Calor da PBH, calibrado so para BH.
source("scripts/comum.R")
faixa <- function(t) as.character(cut(t, c(-Inf, 29.3, 32, 33.2, 34.7, 35.8, Inf), right = TRUE,
  labels = c("normal", "atencao", "faixa 1", "faixa 2", "faixa 3", "faixa 4")))
ler_clima <- function(j, m) tibble(municipio = m, data = j$daily$time, tmax = j$daily$temperature_2m_max,
  tmin = j$daily$temperature_2m_min, chuva_mm = j$daily$precipitation_sum, faixa_bh = faixa(tmax))
if (sys.nframe() == 0) rodar("temperatura", function() {
  co <- coords()
  r <- bind_rows(lapply(seq_len(nrow(co)), function(i) { Sys.sleep(0.5)
    ler_clima(fromJSON(baixar(sprintf("https://api.open-meteo.com/v1/forecast?latitude=%s&longitude=%s&daily=temperature_2m_max,temperature_2m_min,precipitation_sum&past_days=7&forecast_days=1&timezone=America%%2FSao_Paulo", co$lat[i], co$lon[i]))), co$municipio[i]) }))
  r <- filter(r, data < as.character(as.Date(agora()))) # so dias fechados
  acumular(r, "dados/temperatura.csv", c("municipio", "data")); nrow(r) })
