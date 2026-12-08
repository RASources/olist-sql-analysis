# Análise de E-commerce em SQL — Dataset Olist

Análise exploratória do **Brazilian E-Commerce Public Dataset by Olist**
(100 mil pedidos de 2016 a 2018) usando **SQL puro no SQLite**. O objetivo é
responder perguntas de negócio de verdade: de onde vem a receita, quem são os
maiores vendedores, se a entrega cumpre o prazo, como os clientes pagam, o que
derruba a avaliação e se os clientes voltam a comprar.

## Principais achados

- **Receita de R$ 13,2 milhões** em 96.478 pedidos entregues, com ticket médio
  de R$ 137,04. Beleza e saúde é a maior categoria (9,33% da receita).
- **SP, RJ e MG concentram 63,38% da receita**; a Bahia tem o maior ticket
  médio entre os 10 maiores estados (R$ 151,59).
- **Atraso derruba a avaliação**: nota média de 4,29 nas entregas no prazo
  contra 1,73 com 8 ou mais dias de atraso — e 78,3% das avaliações desses
  pedidos são nota 1 ou 2.
- **Só 3,0% dos clientes voltaram a comprar** no período: o crescimento veio
  de clientes novos, não de recompra.
- **Cartão de crédito é 73,9% dos pagamentos** (média de 3,5 parcelas); o
  boleto ainda é 19,0%, sempre à vista.

Os resultados completos, com tabelas e interpretações, estão em
[ANALISE.md](ANALISE.md).

## O dataset

Fonte: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
(Kaggle) — espelho público usado aqui:
[olist/work-at-olist-data](https://github.com/olist/work-at-olist-data).

| Tabela | Linhas |
| --- | --- |
| orders | 99.441 |
| order_items | 112.650 |
| order_payments | 103.886 |
| order_reviews | 99.224 |
| customers | 99.441 (96.096 únicos) |
| products | 32.951 |
| sellers | 3.095 |
| geolocation | 1.000.163 |
| product_category_name_translation | 71 |

## Estrutura do projeto

```
olist-sql-analysis/
├── README.md            # este arquivo
├── ANALISE.md           # resultados e interpretações
├── .gitignore           # dados e banco ficam fora do repo
├── sql/                 # 8 consultas numeradas, uma por pergunta de negócio
│   ├── 01_receita_por_categoria.sql
│   ├── 02_receita_por_estado.sql
│   ├── 03_top_vendedores.sql
│   ├── 04_prazo_entrega_vs_prometido.sql
│   ├── 05_meios_pagamento.sql
│   ├── 06_avaliacao_vs_atraso.sql
│   ├── 07_clientes_recorrentes.sql
│   └── 08_evolucao_receita_mensal.sql
├── scripts/
│   └── load_data.py     # cria o banco SQLite e importa os CSVs
└── data/                # CSVs baixados (não versionados — ver .gitignore)
```

## Como reproduzir

Pré-requisitos: Python 3 e SQLite 3.

```bash
# 1. Baixar os 9 CSVs para data/ (espelho público da Olist, sem login)
#    https://github.com/olist/work-at-olist-data/tree/master/datasets

# 2. Criar o banco SQLite (olist.db) — apaga o banco anterior, se houver
python3 scripts/load_data.py

# 3. Rodar uma análise (exemplo: receita por categoria)
sqlite3 -header -column olist.db < sql/01_receita_por_categoria.sql

# Ou rodar todas de uma vez
for f in sql/*.sql; do sqlite3 -header -column olist.db < "$f"; done
```

## Tecnologias

- **SQLite** — banco local, zero configuração
- **SQL** — agregações, `JOIN`s, `CASE`, CTEs e funções de data
- **Python** — script de carga (`csv` + `sqlite3`, sem dependências externas)

## English summary

SQL analysis of the Olist Brazilian E-Commerce Public Dataset (100k orders,
2016–2018) in SQLite. It answers business questions on revenue by category
and state, top sellers, delivery vs. promised dates, payment methods, review
scores vs. delivery delay, repeat customers, and monthly revenue trend.
Key findings: R$ 13.2M revenue from 96,478 delivered orders (avg. ticket
R$ 137.04); SP/RJ/MG account for 63.38% of revenue; on-time deliveries average
a 4.29 review score vs. 1.73 when 8+ days late; only 3.0% of customers
repurchased. See [ANALISE.md](ANALISE.md) (in Portuguese) for full results.
