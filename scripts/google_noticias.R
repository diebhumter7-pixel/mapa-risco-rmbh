# Fonte: noticias do Google (RSS). Traz tambem posts de rede social que o Google indexa.
source("scripts/comum.R")
# O Google ignora as aspas e traz materia de outros estados. Fica so o titulo que cita a cidade, BH ou Minas.
relevante <- function(titulo, m) { t <- norm(titulo)
  (stri_detect_regex(t, paste0("\\b", norm(m), "\\b")) | stri_detect_regex(t, "\\b(bh|belo horizonte|rmbh|minas|mg|mineir[ao]s?)\\b")) &
    !stri_detect_regex(t, "\\bequador\\b") }
ler_rss <- function(arq, m) {
  it <- xml_find_all(read_xml(arq), "//item"); if (!length(it)) return(NULL)
  g <- function(n) xml_text(xml_find_first(it, n))
  tit <- g("title"); v <- g("source")
  tit <- ifelse(!is.na(v) & stri_endswith_fixed(tit, paste0(" - ", v)), stri_sub(tit, 1, -(nchar(v) + 4)), tit)
  Sys.setlocale("LC_TIME", "C")
  item("Google Noticias", m, as.Date(strptime(substr(g("pubDate"), 6, 16), "%d %b %Y")), tit, v, g("link")) |>
    filter(relevante(titulo, m)) |> distinct(titulo, veiculo, .keep_all = TRUE)
}
if (sys.nframe() == 0) rodar("google_noticias", function() {
  jan <- seq(DESDE, Sys.Date(), by = if (HISTORICO) "4 months" else "10 days"); fim <- c(jan[-1], Sys.Date() + 1)
  falhas <- 0; vistos <- 0; r <- list()
  for (m in MUN$municipio) for (i in seq_along(jan)) {
    q <- sprintf('"%s" (alagamento OR enchente OR inundação OR deslizamento OR temporal OR "onda de calor" OR "situação de emergência") after:%s before:%s', m, jan[i], fim[i])
    u <- paste0("https://news.google.com/rss/search?q=", URLencode(q, reserved = TRUE), "&hl=pt-BR&gl=BR&ceid=BR:pt-419")
    x <- tryCatch(ler_rss(baixar(u, tentativas = 2), m), error = function(e) { falhas <<- falhas + 1; NULL })
    if (!is.null(x)) vistos <- vistos + 1
    r[[length(r) + 1]] <- x; Sys.sleep(2)
  }
  n <- guardar(r, "google"); tot <- nrow(MUN) * length(jan)
  if (!vistos || falhas > tot / 2) stop("buscas com falha: ", falhas, " de ", tot, "; com resultado: ", vistos); n })
