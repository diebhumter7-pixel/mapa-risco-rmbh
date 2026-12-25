# Fonte: Cemaden, chuva acumulada em 24 h nas estacoes da regiao. Medicao real, em mm.
source("scripts/comum.R")
ler_cemaden <- function(txt) { j <- fromJSON(stri_replace_all_regex(txt, "^\\s*\\w+\\(|\\)\\s*;?\\s*$", ""))
  e <- as_tibble(if (is.data.frame(j)) j$estacao[[1]] else j$estacao); q <- if (is.data.frame(j)) j$atualizado[1] else j$atualizado
  e |> filter(uf == "MG", norm(cidade) %in% norm(MUN$municipio)) |>
    transmute(municipio = MUN$municipio[match(norm(cidade), norm(MUN$municipio))], estacao = trimws(nomeestacao), codigo = codestacao, chuva_24h = as.numeric(acumulado), lat = latitude, lon = longitude, lido_utc = q, data = substr(agora(), 1, 10)) }
if (sys.nframe() == 0) rodar("cemaden", function() {
  r <- ler_cemaden(read_file(baixar("https://resources.cemaden.gov.br/dados/311_24.json"))); if (!nrow(r)) stop("nenhuma estacao da regiao")
  acumular(filter(r, !is.na(chuva_24h)), "dados/chuva_medida.csv", c("codigo", "lido_utc")); nrow(r) })
