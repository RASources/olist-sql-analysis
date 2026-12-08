-- 06_avaliacao_vs_atraso.sql
-- O atraso na entrega derruba a avaliação?
-- Divido os pedidos em faixas de atraso (entrega real menos data estimada)
-- e comparo a nota de cada faixa.
-- Só pedidos entregues com avaliação. O atraso é fracionado (julianday),
-- então 0,5 dia de atraso já cai em '1 a 3 dias'.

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
-- ordena da faixa menos atrasada para a mais atrasada (pelo menor atraso
-- de cada grupo), já que ordenar pelo nome da faixa sairia fora de ordem
ORDER BY MIN(julianday(o.order_delivered_customer_date) - julianday(o.order_estimated_delivery_date));
