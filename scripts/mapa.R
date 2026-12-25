# Copia os pontos do Google My Maps para dados/pontos.csv.
source("scripts/comum.R"); source("scripts/criticidade.R")
# O endereco do mapa fica no segredo MAPA_ID do GitHub, porque o mapa original cita perfis de moradores.
MAPA_ID <- Sys.getenv("MAPA_ID")
URL <- paste0("https://www.google.com/maps/d/kml?mid=", MAPA_ID, "&forcekml=1")
ler_kml <- function(arq) {
  x <- read_xml(arq); xml_ns_strip(x)
  pm <- xml_find_all(x, "//Placemark")
  t1 <- function(p) xml_text(xml_find_first(pm, p))
  geo <- case_when(!is.na(t1(".//Point")) ~ "ponto", !is.na(t1(".//Polygon")) ~ "mancha", TRUE ~ "linha")
  co <- strsplit(ifelse(geo == "ponto", trimws(t1(".//Point/coordinates")), NA), ",")
  d <- t1("./description"); cam <- t1("./ancestor::Folder[1]/name"); nm <- t1("./name")
  classe <- case_when(stri_detect_fixed(cam, "estacoes") ~ "estacao", stri_detect_fixed(cam, "BATER") ~ "exposicao_historica",
    stri_detect_fixed(cam, "modelado") ~ "risco_mapeado", stri_detect_fixed(cam, "listas_oficiais") ~ "lista_oficial", TRUE ~ "ocorrencia")
  # Cidade: a ultima citada no nome do ponto.
  cid <- vapply(norm(nm), function(x) { q <- vapply(norm(MUN$municipio), function(m) { l <- stri_locate_last_fixed(x, m)[1]; if (is.na(l)) -1L else l }, 1L)
    if (max(q) < 0) NA_character_ else MUN$municipio[which.max(q)] }, "", USE.NAMES = FALSE)
  # A descricao fica de fora: pode ter nome de morador. O link leva a fonte.
  tibble(classe, municipio = cid, camada = cam, nome = nm, data = achar_data(nm, d), geometria = geo,
         lon = sapply(co, `[`, 1), lat = sapply(co, `[`, 2),
         link = stri_extract_first_regex(d, "https?://[^\\s<\"\\]]+"))
}
if (sys.nframe() == 0) rodar("mapa", function() {
  if (MAPA_ID == "") stop("falta o segredo MAPA_ID")
  p <- ler_kml(baixar(URL)); if (nrow(p) < 100) stop("mapa veio com poucos pontos: ", nrow(p))
  write_csv(p, "dados/pontos.csv", na = "")
  write_csv(p |> count(classe, camada, geometria, com_link = !is.na(link)), "dados/contagem_mapa.csv"); nrow(p) })
