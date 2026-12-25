# Classifica cada local pelo mesmo criterio nas 34 cidades.
# Nivel 1 recorrente: 2 ou mais eventos, com mais de 3 dias entre eles.
# Nivel 2 confirmado: 1 evento com 2 ou mais fontes, ou ocorrencia que tambem esta em lista oficial.
# Nivel 3 uma fonte: registrado uma vez. Nao quer dizer que e menos grave.
source("scripts/comum.R")
achar_data <- function(nome, desc) {
  x <- coalesce(stri_match_first_regex(desc, "Data(?:/base da fonte)?: ?(\\d{4}-\\d{2}-\\d{2}|\\d{2}/\\d{2}/\\d{4})")[, 2],
                stri_extract_first_regex(nome, "\\d{4}-\\d{2}-\\d{2}"))
  br <- !is.na(x) & stri_detect_fixed(x, "/")
  x[br] <- format(as.Date(x[br], "%d/%m/%Y"), "%Y-%m-%d"); x
}
n_eventos <- function(d) { d <- sort(unique(as.Date(na.omit(d)))); if (!length(d)) 0L else 1L + sum(diff(d) > 3) }
classificar <- function(p, classes = c("ocorrencia", "lista_oficial")) p |> filter(classe %in% classes) |>
  mutate(local = trimws(stri_replace_first_regex(nome, " [\u2014-] .*$", "")), chave = norm(local)) |>
  group_by(chave) |> summarise(municipio = first(municipio), local = first(local), marcacoes = n(), eventos = n_eventos(data),
    fontes = n_distinct(link, na.rm = TRUE), lista_oficial = any(classe == "lista_oficial"), ocorrencia = any(classe %in% c("ocorrencia", "automatico")),
    datas = paste(sort(unique(na.omit(data))), collapse = "; "), .groups = "drop") |>
  mutate(nivel = case_when(eventos >= 2 ~ "1 recorrente", fontes >= 2 | (lista_oficial & ocorrencia) ~ "2 confirmado", TRUE ~ "3 uma fonte")) |>
  select(-chave) |> arrange(nivel, desc(eventos), desc(fontes))
# nivel usa so o que foi conferido. nivel_sugerido soma as noticias automaticas.
juntar <- function(p, au) {
  a <- classificar(p); t <- classificar(bind_rows(p, au), c("ocorrencia", "lista_oficial", "automatico"))
  t$nivel_conferido <- a$nivel[match(norm(t$local), norm(a$local))]
  t |> rename(nivel_sugerido = nivel) |> mutate(nivel_conferido = coalesce(nivel_conferido, "so automatico"))
}
if (sys.nframe() == 0) rodar("criticidade", function() {
  le <- function(f) if (file.exists(f)) read_csv(f, col_types = cols(.default = "c")) else NULL
  p <- le("dados/pontos.csv"); if (is.null(p)) stop("sem pontos.csv"); au <- le("dados/pontos_automaticos.csv")
  r <- juntar(p, au); write_csv(r, "dados/criticidade.csv", na = ""); nrow(r) })
