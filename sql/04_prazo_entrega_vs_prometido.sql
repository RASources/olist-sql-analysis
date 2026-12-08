-- 04_prazo_entrega_vs_prometido.sql
-- A Olist entrega no prazo que promete?
-- Atraso = entrega ao cliente depois da data estimada.
-- Só pedidos entregues e com data de entrega preenchida (8 pedidos
-- 'delivered' estão sem data, por isso o total aqui é 96.470 e não 96.478).

-- Visão geral
SELECT
    COUNT(*) AS pedidos_entregues,
    ROUND(AVG(julianday(o.order_delivered_customer_date)
            - julianday(o.order_purchase_timestamp)), 1) AS prazo_real_medio_dias,
    ROUND(AVG(julianday(o.order_estimated_delivery_date)
            - julianday(o.order_purchase_timestamp)), 1) AS prazo_estimado_medio_dias,
    ROUND(100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
                           THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_atrasados,
    -- o CASE sem ELSE devolve NULL para quem não atrasou, e o AVG ignora NULL
    ROUND(AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
                   THEN julianday(o.order_delivered_customer_date)
                      - julianday(o.order_estimated_delivery_date) END), 1) AS atraso_medio_dias_quando_atrasa
FROM orders o
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

-- Atraso por estado do cliente
-- Corto em 500 pedidos para não ranquear estado pequeno por causa de
-- meia dúzia de entregas atrasadas.
SELECT
    c.customer_state AS uf,
    COUNT(*) AS pedidos_entregues,
    ROUND(100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
                           THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_atrasados,
    ROUND(AVG(julianday(o.order_delivered_customer_date)
            - julianday(o.order_purchase_timestamp)), 1) AS prazo_real_medio_dias
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
HAVING COUNT(*) >= 500
ORDER BY pct_atrasados DESC
LIMIT 5;
