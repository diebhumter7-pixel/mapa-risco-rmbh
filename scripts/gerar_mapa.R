# Gera o mapa novo em GeoJSON. O GitHub mostra esse arquivo como mapa.
# O Google My Maps nao tem entrada automatica, por isso o mapa vivo fica aqui.
source("scripts/comum.R")
le <- function(a) if (file.exists(a)) read_csv(a, col_types = cols(.default = "c")) else tibble()
feicao <- function(lon, lat, props) list(type = "Feature", geometry = list(type = "Point", coordinates = c(as.numeric(lon), as.numeric(lat))), properties = as.list(props))
salvar <- function(f, arq) write_json(list(type = "FeatureCollection", features = f), arq, auto_unbox = TRUE, digits = 6, na = "null")
COR <- c("1 recorrente" = "#c0392b", "2 confirmado" = "#e67e22", "3 uma fonte" = "#2e86c1")
mapa_locais <- function(p, cr, rv = tibble()) {
  p <- p |> filter(classe %in% c("ocorrencia", "lista_oficial", "automatico"), !is.na(lat)) |>
    mutate(local = trimws(stri_replace_first_regex(nome, " [\u2014-] .*$", "")), k = norm(local)) |> distinct(k, .keep_all = TRUE) |>
    left_join(transmute(cr, k = norm(local), nivel = nivel_sugerido, conferido = nivel_conferido, eventos, fontes, datas), by = "k")
  f <- lapply(seq_len(nrow(p)), function(i) feicao(p$lon[i], p$lat[i], c(local = p$local[i], nivel = p$nivel[i], conferido = p$conferido[i], eventos = p$eventos[i], fontes = p$fontes[i], datas = p$datas[i], link = p$link[i], "marker-color" = unname(COR[p$nivel[i]]))))
  if (nrow(rv)) f <- c(f, lapply(seq_len(nrow(rv)), function(i) feicao(rv$lon[i], rv$lat[i], c(local = rv$local[i], tipo = rv$tipo[i], datas = rv$data[i], link = rv$link[i], "marker-color" = "#2e86c1"))))
  f
}
# Eventos dos ultimos 7 dias, no centro de cada cidade. Nao indica rua.
mapa_agora <- function(e, co, hoje) { e <- filter(e, fim >= as.character(as.Date(hoje) - 7)) |> inner_join(transmute(co, municipio, lat, lon), by = "municipio") |>
    group_by(municipio, lat, lon) |> summarise(eventos = paste(unique(paste(tipo, detalhe, inicio)), collapse = " | "), calor = any(stri_detect_regex(tipo, "[Cc]alor")), .groups = "drop")
  lapply(seq_len(nrow(e)), function(i) feicao(e$lon[i], e$lat[i], c(municipio = e$municipio[i], eventos = e$eventos[i], aviso = "centro da cidade, nao e o local exato", "marker-color" = if (e$calor[i]) "#c0392b" else "#1f618d"))) }
if (sys.nframe() == 0) rodar("gerar_mapa", function() {
  dir.create("mapa", showWarnings = FALSE)
  a <- mapa_locais(bind_rows(le("dados/pontos.csv"), le("dados/pontos_automaticos.csv")), le("dados/criticidade.csv"), le("dados/revisados.csv")); salvar(a, "mapa/rmbh.geojson")
  if (!length(a)) stop("mapa sem pontos")
  salvar(Filter(\(f) grepl("Vespasiano", f$properties$local), a), "mapa/vespasiano.geojson")
  if (file.exists("dados/eventos.csv") && file.exists("config/coordenadas.csv")) salvar(mapa_agora(le("dados/eventos.csv"), le("config/coordenadas.csv"), substr(agora(), 1, 10)), "mapa/agora.geojson")
  length(a) })
