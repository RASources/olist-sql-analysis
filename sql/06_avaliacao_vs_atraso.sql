-- 06_avaliacao_vs_atraso.sql
-- Pergunta: o atraso na entrega derruba a avaliação do cliente?
-- Mede: nota média de avaliação, percentual de notas 1-2 e percentual de
-- nota 5 por faixa de atraso na entrega (no prazo, 1-3, 4-7 e 8+ dias).
-- Só entram pedidos entregues que têm avaliação registrada.

SELECT
    CASE
        WHEN julianday(o.order_delivered_customer_date) - julianday(o.order_estimated_delivery_date) <= 0 THEN 'no_prazo'
        WHEN julianday(o.order_delivered_customer_date) - julianday(o.order_estimated_delivery_date) <= 3 THEN 'atraso_1_a_3_dias'
        WHEN julianday(o.order_delivered_customer_date) - julianday(o.order_estimated_delivery_date) <= 7 THEN 'atraso_4_a_7_dias'
        ELSE 'atraso_8_ou_mais_dias'
    END AS faixa_atraso,
    COUNT(*) AS avaliacoes,
    ROUND(AVG(r.review_score), 2) AS nota_media,
    ROUND(100.0 * SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_notas_1_2,
    ROUND(100.0 * SUM(CASE WHEN r.review_score = 5 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_nota_5
FROM order_reviews r
JOIN orders o ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
ORDER BY MIN(julianday(o.order_delivered_customer_date) - julianday(o.order_estimated_delivery_date));
