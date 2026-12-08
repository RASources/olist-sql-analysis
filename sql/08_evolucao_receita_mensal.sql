-- 08_evolucao_receita_mensal.sql
-- Pergunta: como a receita evoluiu mês a mês?
-- Mede: receita, frete, número de pedidos e ticket médio por mês de compra,
-- considerando apenas pedidos entregues.

SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS mes,
    COUNT(DISTINCT o.order_id) AS pedidos,
    ROUND(SUM(i.price), 2) AS receita_brl,
    ROUND(SUM(i.freight_value), 2) AS frete_brl,
    ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio_brl
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;
