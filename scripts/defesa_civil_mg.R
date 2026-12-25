# Fonte: Defesa Civil de Minas Gerais (noticias) e Agencia Minas nao entram como ponto sem local confirmado.
source("scripts/comum.R"); suppressPackageStartupMessages(library(rvest))
ler_dc <- function(h) { a <- html_elements(h, "a[href*='/defesacivil/noticias/']"); t <- stri_replace_all_regex(html_text2(a), "\\s+", " ")
  ok <- nchar(t) > 25; if (!any(ok)) return(NULL)
  tibble(titulo = t[ok], link = url_absolute(html_attr(a[ok], "href"), "https://www.mg.gov.br")) |> distinct(link, .keep_all = TRUE) }
if (sys.nframe() == 0) rodar("defesa_civil_mg", function() {
  p <- bind_rows(lapply(0:(if (HISTORICO) 25 else 1), function(i) { Sys.sleep(1.5); tryCatch(ler_dc(read_html(baixar(paste0("https://www.mg.gov.br/defesacivil/noticias?page=", i), tentativas = 2))), error = function(e) NULL) }))
  if (!nrow(p)) stop("pagina da Defesa Civil mudou ou nao respondeu")
  p <- mutate(p, cidade = cidade_no_texto(titulo)); write_csv(filter(p, is.na(cidade)) |> select(-cidade) |> mutate(coletado = agora()), "dados/defesa_civil_geral.csv")
  c1 <- filter(p, !is.na(cidade)); if (!nrow(c1)) return(0L)
  guardar(list(item("Defesa Civil MG", c1$cidade, NA, c1$titulo, "mg.gov.br", c1$link)), "dc") })
