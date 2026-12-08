-- 01_receita_por_categoria.sql
-- Pergunta: quais categorias de produto geram mais receita?
-- Mede: receita (soma do preço dos itens) de pedidos entregues, por categoria
-- de produto, com tradução para inglês e participação no total.
-- Observação: 610 produtos não têm categoria informada e caem em "sem_categoria".

SELECT
    COALESCE(t.product_category_name_english, 'sem_categoria') AS categoria_en,
    COALESCE(p.product_category_name, 'sem_categoria') AS categoria_pt,
    COUNT(DISTINCT i.order_id) AS pedidos,
    COUNT(*) AS itens_vendidos,
    ROUND(SUM(i.price), 2) AS receita_brl,
    ROUND(100.0 * SUM(i.price) / (
        SELECT SUM(i2.price)
        FROM order_items i2
        JOIN orders o2 ON o2.order_id = i2.order_id
        WHERE o2.order_status = 'delivered'
    ), 2) AS participacao_pct
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
JOIN products p ON p.product_id = i.product_id
LEFT JOIN product_category_name_translation t
    ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY 1, 2
ORDER BY receita_brl DESC
LIMIT 15;
