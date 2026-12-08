-- 08_evolucao_receita_mensal.sql
-- Como a receita evoluiu mês a mês?
-- Agrupo pelo mês da compra (não da entrega), só pedidos entregues.
-- Cuidado ao ler os extremos: o começo da série (2016) tem quase nenhum
-- pedido, e os últimos meses de 2018 não aparecem porque o dataset
-- termina em 17/10/2018 e esses pedidos ainda não tinham sido entregues.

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
