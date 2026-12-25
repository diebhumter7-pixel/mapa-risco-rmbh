# Mostra onde ha dado e onde ainda esta vazio.
source("scripts/comum.R")
conta <- function(arq, nome) { if (!file.exists(arq)) return(tibble(municipio = MUN$municipio, !!nome := 0L))
  d <- read_csv(arq, col_types = cols(.default = "c")); n <- table(factor(norm(d$municipio), norm(MUN$municipio)))
  tibble(municipio = MUN$municipio, !!nome := as.integer(n)) }
r <- Reduce(\(a, b) left_join(a, b, by = "municipio"), list(conta("dados/avisos.csv", "avisos"),
  conta("dados/temperatura.csv", "dias_temperatura"), conta("dados/noticias.csv", "noticias"), conta("dados/diarios.csv", "diarios"), conta("dados/pontos_automaticos.csv", "pontos_automaticos"), conta("dados/chuva_medida.csv", "leituras_chuva"), conta("dados/decretos.csv", "decretos"),
  conta("dados/redes_sociais.csv", "redes_sociais")))
write_csv(r, "dados/cobertura.csv")
