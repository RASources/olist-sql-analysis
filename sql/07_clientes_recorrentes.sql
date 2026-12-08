-- 07_clientes_recorrentes.sql
-- Os clientes voltam a comprar?
-- Cliente = customer_unique_id. O customer_id muda a cada pedido, então
-- contar por ele faria todo mundo parecer cliente de uma compra só.
-- Só pedidos entregues. Segmento: comprou 1 vez ou recorrente (2+ pedidos).
-- Faço em duas consultas: primeiro quantos clientes e pedidos há em cada
-- segmento, depois quanto da receita vem de cada um.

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
