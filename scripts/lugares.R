# Tira a rua ou o bairro do titulo da noticia e acha a coordenada no OpenStreetMap.
# O ponto entra como automatico, para conferir.
source("scripts/comum.R")
RX <- "(?:\\b(Rua|Avenida|Av\\.|Praça|Viaduto|Túnel)\\s+|\\b[Bb]airros?\\s+)((?:\\p{Lu}[\\p{L}]*\\.?|d[aeo]s?)(?:\\s+(?:\\p{Lu}[\\p{L}]*|d[aeo]s?\\b|[IVX]+))*)"
achar_lugar <- function(t) { m <- stri_match_first_regex(t, RX); n <- stri_replace_last_regex(m[, 3], "(\\s+d[aeo]s?)+$", "")
  tipo <- stri_replace_first_fixed(m[, 2], "Av.", "Avenida"); r <- trimws(ifelse(is.na(tipo), n, paste(tipo, n)))
  # "bairros de Contagem" nao e nome de bairro.
  ifelse(is.na(n) | nchar(n) < 3 | norm(n) %in% norm(MUN$municipio) | grepl("^d[aeo]s? ", n), NA, r) }
geocodificar <- function(lugar, m) { Sys.sleep(1.2)
  j <- fromJSON(baixar(paste0("https://nominatim.openstreetmap.org/search?format=json&limit=3&countrycodes=br&addressdetails=1&q=", URLencode(paste0(lugar, ", ", m, ", Minas Gerais"), reserved = TRUE)), tentativas = 2))
  if (!length(j)) return(c(NA, NA)); a <- j$address
  cid <- Reduce(function(x, y) if (is.null(y)) x else coalesce(x, as.character(y)), list(rep(NA_character_, nrow(j)), a$city, a$town, a$municipality, a$village))
  i <- which(norm(cid) == norm(m)); if (length(i)) c(j$lat[i[1]], j$lon[i[1]]) else c(NA, NA) }
if (sys.nframe() == 0) rodar("lugares", function() {
  if (!file.exists("dados/noticias.csv")) stop("sem noticias")
  n <- read_csv("dados/noticias.csv", col_types = cols(.default = "c")) |> filter(previsao == "FALSE", tema %in% c("chuva", "deslizamento"), !is.na(data), stri_detect_regex(norm(titulo), "alaga|inunda|enchente|enxurrada|transbord|desliza|desab|soterr|ilhad"))
  # Se o titulo cita outra cidade da lista, vale a cidade do titulo.
  n <- mutate(n, municipio = coalesce(cidade_no_texto(titulo), municipio), lugar = achar_lugar(titulo)) |> filter(!is.na(lugar)) |> distinct(link, .keep_all = TRUE)
  arq <- "config/lugares_cache.csv"; ca <- if (file.exists(arq)) read_csv(arq, col_types = cols(.default = "c")) else tibble(k = character(), lat = character(), lon = character())
  n$k <- norm(paste0(n$lugar, ", ", n$municipio)); novo <- head(distinct(filter(n, !k %in% ca$k), k, .keep_all = TRUE), 500)
  for (i in seq_len(nrow(novo))) { g <- tryCatch(geocodificar(novo$lugar[i], novo$municipio[i]), error = function(e) NULL)
    if (!is.null(g)) ca <- bind_rows(ca, tibble(k = novo$k[i], lat = as.character(g[1]), lon = as.character(g[2]))) }
  write_csv(ca, arq, na = "")
  r <- inner_join(n, filter(ca, !is.na(lat)), by = "k") |> transmute(classe = "automatico", municipio, camada = fonte, nome = paste0(lugar, ", ", municipio, " - ", data), data, geometria = "ponto", lon, lat, link, veiculo, titulo)
  # Pontos conferidos e reprovados nao voltam.
  if (file.exists("dados/descartados.csv")) r <- filter(r, !link %in% read_csv("dados/descartados.csv", col_types = cols(.default = "c"))$link)
  write_csv(r, "dados/pontos_automaticos.csv", na = ""); nrow(r) })
