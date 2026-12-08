-- 07_clientes_recorrentes.sql
-- Pergunta: os clientes voltam a comprar?
-- Mede: quantos clientes fizeram mais de um pedido e quanto da receita vem
-- deles. Cliente = customer_unique_id (a mesma pessoa pode ter mais de um
-- customer_id). Só entram pedidos entregues.
-- A primeira consulta mostra a divisão de clientes e pedidos por segmento;
-- a segunda, a divisão da receita.

-- Clientes e pedidos por segmento
WITH pedidos_por_cliente AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS n_pedidos
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT
    CASE WHEN n_pedidos = 1 THEN 'comprou_1_vez' ELSE 'recorrente_2_ou_mais' END AS segmento,
    COUNT(*) AS clientes,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM pedidos_por_cliente), 1) AS pct_clientes,
    SUM(n_pedidos) AS pedidos
FROM pedidos_por_cliente
GROUP BY 1;

-- Receita por segmento
WITH receita_por_cliente AS (
    SELECT
        c.customer_unique_id,
        SUM(i.price) AS receita,
        COUNT(DISTINCT o.order_id) AS n_pedidos
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    JOIN order_items i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT
    CASE WHEN n_pedidos = 1 THEN 'comprou_1_vez' ELSE 'recorrente_2_ou_mais' END AS segmento,
    COUNT(*) AS clientes,
    ROUND(SUM(receita), 2) AS receita_brl,
    ROUND(100.0 * SUM(receita) / (SELECT SUM(receita) FROM receita_por_cliente), 1) AS pct_receita
FROM receita_por_cliente
GROUP BY 1;
