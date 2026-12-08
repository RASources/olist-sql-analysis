-- 03_top_vendedores.sql
-- Quem são os 10 maiores vendedores do marketplace?
-- Ranking por receita, só pedidos entregues. Incluo o preço médio do item
-- porque receita sozinha esconde a diferença entre quem vende muito barato
-- e quem vende pouco e caro.

SELECT
    i.seller_id AS vendedor,
    s.seller_state AS uf_vendedor,
    COUNT(DISTINCT i.order_id) AS pedidos,
    COUNT(*) AS itens_vendidos,
    ROUND(SUM(i.price), 2) AS receita_brl,
    ROUND(AVG(i.price), 2) AS preco_medio_item_brl
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
LEFT JOIN sellers s ON s.seller_id = i.seller_id
WHERE o.order_status = 'delivered'
GROUP BY 1, 2
ORDER BY receita_brl DESC
LIMIT 10;
