-- 04_prazo_entrega_vs_prometido.sql
-- Pergunta: a Olist entrega no prazo prometido?
-- Mede: prazo real médio e prazo estimado médio de entrega (em dias), percentual
-- de pedidos entregues com atraso e atraso médio de quem atrasou.
-- Atraso = data de entrega ao cliente depois da data estimada de entrega.
-- A segunda consulta mostra o percentual de atrasos por estado (mín. 500 pedidos).

-- Visão geral
SELECT
    COUNT(*) AS pedidos_entregues,
    ROUND(AVG(julianday(o.order_delivered_customer_date) - julianday(o.order_purchase_timestamp)), 1) AS prazo_real_medio_dias,
    ROUND(AVG(julianday(o.order_estimated_delivery_date) - julianday(o.order_purchase_timestamp)), 1) AS prazo_estimado_medio_dias,
    ROUND(100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_atrasados,
    ROUND(AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
        THEN julianday(o.order_delivered_customer_date) - julianday(o.order_estimated_delivery_date) END), 1) AS atraso_medio_dias_quando_atrasa
FROM orders o
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

-- Atraso por estado do cliente
SELECT
    c.customer_state AS uf,
    COUNT(*) AS pedidos_entregues,
    ROUND(100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_atrasados,
    ROUND(AVG(julianday(o.order_delivered_customer_date) - julianday(o.order_purchase_timestamp)), 1) AS prazo_real_medio_dias
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
HAVING COUNT(*) >= 500
ORDER BY pct_atrasados DESC
LIMIT 5;
