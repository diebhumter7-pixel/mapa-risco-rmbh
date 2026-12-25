# Mapa de Risco RMBH

Junta alagamento, deslizamento, calor, chuva, notícias e decretos dos 34 municípios da Região Metropolitana de Belo Horizonte.

| Robô | O que traz | Fonte |
|---|---|---|
| `mapa.R` | pontos e manchas do mapa atual | Google My Maps |
| `avisos_inmet.R` | avisos amarelo, laranja e vermelho por cidade | INMET |
| `temperatura.R` | máxima, mínima e chuva por dia | Open-Meteo, com coordenadas do IBGE |
| `cemaden.R` | chuva medida em 24 horas | estações do Cemaden |
| `google_noticias.R` | notícias por cidade | Google Notícias |
| `diarios_oficiais.R` | decretos, obras e planos | Querido Diário |
| `prefeituras.R` | notícias dos sites das 34 prefeituras | prefeituras |
| `defesa_civil_mg.R` | notícias da Defesa Civil estadual | mg.gov.br |
| `lugares.R` | rua ou bairro citado no título vira ponto automático | OpenStreetMap |
| `criticidade.R` | nível de cada local, com a mesma regra para todas as cidades | mapa |
| `eventos.R` | eventos novos: aviso, calor de 35 °C ou mais, chuva de 50 mm ou mais, notícia | arquivos acima |
| `gerar_mapa.R` | mapas `rmbh`, `vespasiano` e `agora` (últimos 7 dias) | arquivos acima |
| `cobertura.R` | onde ainda falta dado | arquivos acima |

Inventário, limites e melhorias do mapa: [docs/MAPA.md](docs/MAPA.md).

## Quando roda
Todo dia às 7h23. De outubro a março, também às 18h23. O GitHub pode atrasar alguns minutos.

## Criticidade
1. **Recorrente:** dois ou mais eventos, com mais de 3 dias entre eles.
2. **Confirmado:** um evento com duas ou mais fontes, ou ocorrência que também está em lista oficial.
3. **Uma fonte:** registrado uma vez. Não quer dizer que é menos grave. Pode só faltar documentação.

## Regras
- Ponto só com rua ou bairro confirmado, data, fonte e link. Sem rua, fica mancha do bairro.
- Notícia nova entra como "revisar". Para virar ponto, precisa de rua ou bairro em `dados/revisados.csv`.
- Aviso do INMET não é decreto da prefeitura. Decreto só entra em `dados/decretos.csv` com o link do ato oficial.
- Célula vazia quer dizer "não encontrado", nunca "não aconteceu".
- O texto das descrições não é copiado, porque pode ter nome de morador. Fica o link.
- Redes sociais entram por revisão em `dados/redes_sociais.csv`, sem nome de morador.

## Automático e conferido
`nivel_conferido` usa só o que foi conferido. `nivel_sugerido` soma as notícias automáticas. A data da notícia pode ser depois do evento, então ponto automático precisa de revisão.

## Limites
- Temperatura é estimativa de modelo no centro da cidade, não medição no bairro.
- O INMET recusa a conexão vinda do GitHub (teste de 25/12/2026). Os avisos dele não entram pela coleta automática.
- O Querido Diário (diários oficiais) estava fora do ar no teste de 25/12/2026.
- Das notícias do Google só fica o título que cita a cidade, Belo Horizonte ou Minas. Pode sobrar matéria de outro lugar, por isso o status é "revisar".
- As faixas de calor são do protocolo de Belo Horizonte. Nas outras cidades servem só para comparar.
