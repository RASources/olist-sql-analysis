# Análise — Brazilian E-Commerce Public Dataset by Olist

Análise exploratória em SQL do e-commerce brasileiro da Olist, com dados de
setembro de 2016 a outubro de 2018. Todas as consultas estão em `sql/` e podem
ser reproduzidas com o banco SQLite gerado por `scripts/load_data.py`.

## O dataset

| Tabela | Linhas | Descrição |
| --- | --- | --- |
| orders | 99.441 | Pedidos (status, datas de compra, aprovação e entrega) |
| order_items | 112.650 | Itens dos pedidos (produto, vendedor, preço, frete) |
| order_payments | 103.886 | Pagamentos (meio, parcelas, valor) |
| order_reviews | 99.224 | Avaliações dos clientes (nota de 1 a 5) |
| customers | 99.441 | Clientes (96.096 clientes únicos) |
| products | 32.951 | Produtos (categoria, peso, dimensões) |
| sellers | 3.095 | Vendedores do marketplace |
| geolocation | 1.000.163 | CEPs com latitude, longitude, cidade e estado |
| product_category_name_translation | 71 | Tradução PT → EN das categorias |

**Período dos pedidos:** 04/09/2016 a 17/10/2018.
**Pedidos entregues:** 96.478 (97,0% do total). Os demais: enviados (1.107),
cancelados (625), indisponíveis (609), faturados (314), em processamento (301),
aprovados (2) e criados (5).
**Receita total (preço dos itens, pedidos entregues):** R$ 13.221.498,11.
**Frete total (pedidos entregues):** R$ 2.202.965,54.
**Ticket médio (pedidos entregues):** R$ 137,04.

> Receita aqui é a soma do preço dos itens (`price`), sem o frete, e só conta
> pedidos com status `delivered`. Pedidos cancelados e não entregues não entram.

## 1. Receita por categoria (`01_receita_por_categoria.sql`)

| Categoria | Pedidos | Receita (R$) | Participação |
| --- | --- | --- | --- |
| beleza_saude | 8.647 | 1.233.131,72 | 9,33% |
| relogios_presentes | 5.495 | 1.166.176,98 | 8,82% |
| cama_mesa_banho | 9.272 | 1.023.434,76 | 7,74% |
| esporte_lazer | 7.530 | 954.852,55 | 7,22% |
| informatica_acessorios | 6.530 | 888.724,61 | 6,72% |
| moveis_decoracao | 6.307 | 711.927,69 | 5,38% |
| utilidades_domesticas | 5.743 | 615.628,69 | 4,66% |
| cool_stuff | 3.559 | 610.204,10 | 4,62% |
| automotivo | 3.810 | 578.966,65 | 4,38% |
| brinquedos | 3.804 | 471.286,48 | 3,56% |
| ferramentas_jardim | 3.448 | 470.495,28 | 3,56% |
| bebes | 2.809 | 400.421,84 | 3,03% |
| perfumaria | 3.086 | 390.144,65 | 2,95% |
| telefonia | 4.093 | 309.860,23 | 2,34% |
| moveis_escritorio | 1.254 | 268.154,31 | 2,03% |

**Interpretação:** beleza e saúde lidera a receita, e as 3 maiores categorias
concentram 25,89% de tudo — a receita é pulverizada, nenhuma categoria domina.

## 2. Receita por estado (`02_receita_por_estado.sql`)

| UF | Pedidos | Clientes | Receita (R$) | Ticket médio (R$) | Participação |
| --- | --- | --- | --- | --- | --- |
| SP | 40.501 | 39.156 | 5.067.633,16 | 125,12 | 38,33% |
| RJ | 12.350 | 11.917 | 1.759.651,13 | 142,48 | 13,31% |
| MG | 11.354 | 11.001 | 1.552.481,83 | 136,73 | 11,74% |
| RS | 5.345 | 5.168 | 728.897,47 | 136,37 | 5,51% |
| PR | 4.923 | 4.769 | 666.063,51 | 135,30 | 5,04% |
| SC | 3.546 | 3.449 | 507.012,13 | 142,98 | 3,83% |
| BA | 3.256 | 3.158 | 493.584,14 | 151,59 | 3,73% |
| DF | 2.080 | 2.019 | 296.498,41 | 142,55 | 2,24% |
| GO | 1.957 | 1.895 | 282.836,70 | 144,53 | 2,14% |
| ES | 1.995 | 1.928 | 268.643,45 | 134,66 | 2,03% |

**Interpretação:** SP, RJ e MG somam 63,38% da receita; a Bahia tem o maior
ticket médio entre os 10 maiores estados (R$ 151,59), acima de SP (R$ 125,12).

## 3. Top vendedores (`03_top_vendedores.sql`)

| Vendedor (id abreviado) | UF | Pedidos | Receita (R$) | Preço médio do item (R$) |
| --- | --- | --- | --- | --- |
| 4869f7a5… | SP | 1.124 | 226.987,93 | 197,72 |
| 53243585… | BA | 348 | 217.940,44 | 544,85 |
| 4a3ca931… | SP | 1.772 | 196.882,12 | 101,02 |
| fa1c13f2… | SP | 578 | 190.917,14 | 329,74 |
| 7c67e144… | SP | 973 | 186.570,05 | 137,69 |
| 7e93a43e… | SP | 319 | 165.981,49 | 515,47 |
| da8622b1… | SP | 1.311 | 159.816,87 | 103,24 |
| 7a67c85e… | SP | 1.145 | 139.658,69 | 120,92 |
| 1025f0e2… | SP | 910 | 138.208,56 | 97,33 |
| 955fee92… | SP | 1.261 | 131.836,71 | 89,56 |

**Interpretação:** os 10 maiores vendedores somam R$ 1.754.800,00, só 13,27% da
receita — o marketplace não depende de poucos vendedores. O 2º colocado (BA)
fatura quase o mesmo que o 1º com 3x menos pedidos, porque vende itens de
ticket alto (média de R$ 544,85 por item).

## 4. Prazo de entrega vs. prometido (`04_prazo_entrega_vs_prometido.sql`)

| Métrica | Valor |
| --- | --- |
| Pedidos entregues com data de entrega | 96.470 |
| Prazo real médio | 12,6 dias |
| Prazo estimado médio | 23,7 dias |
| Pedidos atrasados | 8,1% |
| Atraso médio de quem atrasou | 9,6 dias |

Estados com mais atraso (mín. 500 pedidos):

| UF | Pedidos entregues | Atrasados | Prazo real médio (dias) |
| --- | --- | --- | --- |
| MA | 717 | 19,7% | 21,6 |
| CE | 1.279 | 15,3% | 21,3 |
| BA | 3.256 | 14,0% | 19,3 |
| RJ | 12.350 | 13,5% | 15,3 |
| PA | 946 | 12,4% | 23,8 |

**Interpretação:** a Olist promete prazos longos (23,7 dias em média) e entrega
em 12,6 dias, então só 8,1% dos pedidos atrasam — mas o atraso se concentra no
Norte e Nordeste, onde o prazo real passa de 20 dias.

## 5. Meios de pagamento (`05_meios_pagamento.sql`)

| Meio | Pagamentos | Participação | Valor total (R$) | Valor médio (R$) | Parcelas médias |
| --- | --- | --- | --- | --- | --- |
| credit_card | 76.795 | 73,9% | 12.542.084,19 | 163,32 | 3,5 |
| boleto | 19.784 | 19,0% | 2.869.361,27 | 145,03 | 1,0 |
| voucher | 5.775 | 5,6% | 379.436,87 | 65,70 | 1,0 |
| debit_card | 1.529 | 1,5% | 217.989,79 | 142,57 | 1,0 |
| not_defined | 3 | 0,0% | 0,00 | 0,00 | 1,0 |

**Interpretação:** o cartão de crédito domina (73,9% dos pagamentos) e é o único
meio parcelado (3,5 parcelas em média); o boleto ainda responde por quase 1 em
cada 5 pagamentos, sempre à vista.

## 6. Avaliação vs. atraso (`06_avaliacao_vs_atraso.sql`)

| Faixa de atraso | Avaliações | Nota média | Notas 1–2 | Nota 5 |
| --- | --- | --- | --- | --- |
| No prazo | 88.653 | 4,29 | 9,2% | 62,4% |
| Atraso de 1 a 3 dias | 2.651 | 3,77 | 19,1% | 43,1% |
| Atraso de 4 a 7 dias | 1.777 | 2,32 | 61,3% | 18,1% |
| Atraso de 8 dias ou mais | 3.272 | 1,73 | 78,3% | 7,5% |

**Interpretação:** o atraso derruba a avaliação de forma direta — de 4,29 no
prazo para 1,73 com 8 ou mais dias de atraso; com 4+ dias de atraso, mais da
metade das avaliações já são nota 1 ou 2.

## 7. Clientes recorrentes (`07_clientes_recorrentes.sql`)

| Segmento | Clientes | % de clientes | Pedidos | Receita (R$) | % da receita |
| --- | --- | --- | --- | --- | --- |
| Comprou 1 vez | 90.557 | 97,0% | 90.557 | 12.493.089,36 | 94,5% |
| Recorrente (2+ pedidos) | 2.801 | 3,0% | 5.921 | 728.408,75 | 5,5% |

**Interpretação:** só 3,0% dos clientes voltaram a comprar no período — o
crescimento da Olist veio de clientes novos, não de recompra. (Cliente aqui é
`customer_unique_id`, porque a mesma pessoa pode ter mais de um `customer_id`.)

## 8. Evolução da receita mensal (`08_evolucao_receita_mensal.sql`)

| Mês | Pedidos | Receita (R$) | Frete (R$) | Ticket médio (R$) |
| --- | --- | --- | --- | --- |
| 2016-09 | 1 | 134,97 | 8,49 | 134,97 |
| 2016-10 | 265 | 40.325,11 | 6.165,55 | 152,17 |
| 2016-12 | 1 | 10,90 | 8,72 | 10,90 |
| 2017-01 | 750 | 111.798,36 | 15.684,01 | 149,06 |
| 2017-02 | 1.653 | 234.223,40 | 37.015,92 | 141,70 |
| 2017-03 | 2.546 | 359.198,85 | 55.132,10 | 141,08 |
| 2017-04 | 2.303 | 340.669,68 | 50.142,72 | 147,92 |
| 2017-05 | 3.546 | 489.338,25 | 77.513,15 | 138,00 |
| 2017-06 | 3.135 | 421.923,37 | 68.127,00 | 134,58 |
| 2017-07 | 3.872 | 481.604,52 | 84.694,56 | 124,38 |
| 2017-08 | 4.193 | 554.699,70 | 91.215,42 | 132,29 |
| 2017-09 | 4.150 | 607.399,67 | 93.677,82 | 146,36 |
| 2017-10 | 4.478 | 648.247,65 | 102.974,48 | 144,76 |
| 2017-11 | 7.289 | 987.765,37 | 166.794,16 | 135,51 |
| 2017-12 | 5.513 | 726.033,19 | 117.818,02 | 131,69 |
| 2018-01 | 7.069 | 924.645,00 | 153.797,72 | 130,80 |
| 2018-02 | 6.555 | 826.437,13 | 140.399,72 | 126,08 |
| 2018-03 | 7.003 | 953.356,25 | 167.370,45 | 136,14 |
| 2018-04 | 6.798 | 973.534,09 | 159.730,87 | 143,21 |
| 2018-05 | 6.749 | 977.544,69 | 151.701,43 | 144,84 |
| 2018-06 | 6.099 | 856.077,86 | 156.124,63 | 140,36 |
| 2018-07 | 6.159 | 867.953,46 | 159.887,08 | 140,92 |
| 2018-08 | 6.351 | 838.576,64 | 146.981,45 | 132,04 |

**Interpretação:** a receita saiu de R$ 111 mil em janeiro de 2017 para quase
R$ 1 milhão em novembro de 2017 (mês da Black Friday, com 7.289 pedidos) e se
estabilizou entre R$ 826 mil e R$ 977 mil por mês em 2018 — crescimento forte
em 2017 e patamar estável em 2018.

## Qualidade dos dados — ressalvas

- **Novembro de 2016 não tem nenhum pedido** e dezembro de 2016 tem só 1 pedido
  entregue: o começo da série é esparso e não representa a operação.
- **Setembro e outubro de 2018 têm só 20 pedidos e nenhum entregue**: o dataset
  termina em 17/10/2018, então os últimos meses estão incompletos e não entram
  na evolução mensal de entregues.
- **610 produtos (1,9%) não têm categoria informada**; eles caem em
  `sem_categoria` na consulta 01.
- **2.965 pedidos não têm data de entrega** (a maioria cancelada ou ainda em
  trânsito) e **8 pedidos com status `delivered` não têm data de entrega** —
  por isso a consulta 04 usa 96.470 pedidos, e não 96.478.
- **O arquivo de avaliações tem 104.720 linhas, mas 99.224 avaliações**: os
  comentários contêm quebras de linha dentro do campo, então a contagem por
  linhas do arquivo superestima o total. O carregamento via `csv` lê os
  registros corretamente.
- **3 pagamentos `not_defined` com valor R$ 0,00** — volume irrelevante.
- A tabela `geolocation` (1.000.163 linhas) foi carregada, mas não foi usada
  nas análises — ela serve para uma próxima análise geográfica por CEP.
