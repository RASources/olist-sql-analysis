-- 02_receita_por_estado.sql
-- Pergunta: de quais estados vem a receita?
-- Mede: receita de pedidos entregues por estado (UF) do cliente, com número
-- de pedidos, número de clientes, ticket médio e participação no total.

SELECT
    c.customer_state AS uf,
    COUNT(DISTINCT o.order_id) AS pedidos,
    COUNT(DISTINCT c.customer_unique_id) AS clientes,
    ROUND(SUM(i.price), 2) AS receita_brl,
    ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio_brl,
    ROUND(100.0 * SUM(i.price) / (
        SELECT SUM(i2.price)
        FROM order_items i2
        JOIN orders o2 ON o2.order_id = i2.order_id
        WHERE o2.order_status = 'delivered'
    ), 2) AS participacao_pct
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY receita_brl DESC
LIMIT 10;
