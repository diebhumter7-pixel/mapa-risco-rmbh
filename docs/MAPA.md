# Documentação do mapa

Leitura direta do Google My Maps em 25/12/2026. Total: 1.606 itens, 334 pontos e 1.272 manchas. Todos têm link de fonte.

## O que há em cada camada
| Camada | Itens | O que é |
|---|---|---|
| Camada sem título | 1 | ocorrência |
| importar-mymaps-rmbh.csv | 22 | ocorrências |
| RMBH alagamentos expandido privado | 57 | ocorrências, 37 pontos e 20 manchas |
| RMBH API e relato privado | 31 | ocorrências, 29 pontos e 2 manchas |
| RMBH 34 nova rodada privado | 123 | ocorrências |
| listas_oficiais privado | 99 | pontos críticos de prefeitura e Defesa Civil |
| IBGE BATER 2018 | 507 | exposição histórica, não é ocorrência |
| contagem_risco_hidrologico_modelado | 675 | risco modelado ou mapeado, inclui setores do SGB |
| cemaden_estacoes_chuva | 87 | estações de chuva |
| inmet_estacoes_chuva | 4 | estações do INMET |

Ocorrências e listas oficiais somam 333 itens. Os outros 1.273 são contexto e não podem ser contados como alagamento.

## Cobertura das 333 marcações
| Município | Total | De rede social |
|---|---|---|
| Baldim | 2 | 0 |
| Belo Horizonte | 37 | 4 |
| Betim | 5 | 0 |
| Brumadinho | 71 | 6 |
| Caeté | 3 | 2 |
| Capim Branco | 10 | 1 |
| Confins | 1 | 0 |
| Contagem | 28 | 1 |
| Esmeraldas | 5 | 5 |
| Florestal | 0 | 0 |
| Ibirité | 9 | 0 |
| Igarapé | 0 | 0 |
| Itaguara | 6 | 0 |
| Itatiaiuçu | 0 | 0 |
| Jaboticatubas | 6 | 0 |
| Juatuba | 26 | 0 |
| Lagoa Santa | 13 | 2 |
| Mário Campos | 2 | 1 |
| Mateus Leme | 7 | 1 |
| Matozinhos | 2 | 0 |
| Nova Lima | 9 | 0 |
| Nova União | 0 | 0 |
| Pedro Leopoldo | 8 | 6 |
| Raposos | 8 | 1 |
| Ribeirão das Neves | 2 | 1 |
| Rio Acima | 14 | 1 |
| Rio Manso | 0 | 0 |
| Sabará | 13 | 5 |
| Santa Luzia | 29 | 2 |
| São Joaquim de Bicas | 2 | 2 |
| São José da Lapa | 1 | 1 |
| Sarzedo | 3 | 0 |
| Taquaraçu de Minas | 0 | 0 |
| Vespasiano | 10 | 9 |
| Fora da RMBH (Sete Lagoas) | 1 | 0 |

A cidade foi lida pelo nome do ponto. Zero quer dizer "não encontrado", não "nunca alagou".

## Problemas encontrados
1. O mesmo evento pode aparecer em mais de uma camada com a mesma fonte. Isso não aumenta a criticidade. Fontes ou datas diferentes aumentam.
2. 39 pontos têm link de redirecionamento do Google Notícias.
3. Há um ponto de Sete Lagoas, que não faz parte da RMBH.
4. A escrita de tipo, data e precisão muda entre camadas.
5. Alguns pontos citam nome de perfil de morador. O robô não copia esse texto.
6. O risco hidrológico de Contagem usa 3 metros de cheia, valor que o próprio serviço diz ser arbitrário.
7. A camada de Contagem mistura setores de risco do SGB de outras cidades.
8. O mapa já usa as 10 camadas que o Google permite.

## Melhorias, em ordem
1. Separar ocorrência, lista oficial, risco e estação.
2. Manter as marcações repetidas e usar datas e fontes diferentes para medir a criticidade.
3. Buscar as 6 cidades sem marcação e as 16 sem rede social.
4. Somar calor: aviso do INMET, temperatura diária e decretos.
5. Trocar os links de redirecionamento pelo link da matéria.
6. Fazer o mapa novo fora do limite de 10 camadas.
7. Separar o recorte de Vespasiano.

## Locais com mais documentação
Regra igual para as 34 cidades. São 299 locais: 11 recorrentes, 6 confirmados e 282 com uma fonte.

**Recorrentes:** Morro Alto e Rua Francisco Lima (Vespasiano); avenidas Francisco Sá, Bernardo Vasconcelos, Prudente de Morais e Cristiano Machado (Belo Horizonte); Vila Bela e Matadouro (Raposos); Honório Bicalho (Nova Lima); Jardim das Rosas (Ibirité); Rua Aninha Marçal, 282 (Rio Acima).

**Confirmados:** Borba Gato (Sabará); Avenida Silviano Brandão (Belo Horizonte); Centro, Progresso, Progresso II e Pires (Brumadinho).

Avenida longa conta como um local só. Mais documentação também pode significar mais imprensa na cidade.

## Primeira coleta completa (25/12/2026)

Período pedido: 25/12/2023 a 25/12/2026. Tudo abaixo é coleta automática e ainda não foi conferido um a um.

| Fonte | Situação | O que trouxe |
|---|---|---|
| Mapa do My Maps | funcionou | 1.606 itens |
| Temperatura (Open-Meteo) | funcionou | dia a dia, 34 cidades, 3 anos |
| Google Notícias | funcionou | 1.767 notícias no filtro; 461 citam a cidade no título |
| Cemaden | funcionou | só as últimas 24 horas |
| Defesa Civil MG | funcionou | notícias gerais; quase nada cita cidade da RMBH |
| Prefeituras | quase vazio | 1 item; 10 sites sem resposta |
| INMET | falhou | o servidor recusa a conexão vinda do GitHub |
| Diários oficiais (Querido Diário) | falhou | serviço com erro no dia; decretos não foram conferidos por robô |
| Redes sociais | sem robô | só o que o Google indexa; o resto é preenchido à mão |

Critérios dos eventos estimados: calor a partir de 35 °C e chuva a partir de 50 mm no dia, iguais para as 34 cidades. São valores de modelo, não de termômetro ou pluviômetro.

O site da prefeitura de Vespasiano respondeu ao teste com a página "Serviço suspenso".
