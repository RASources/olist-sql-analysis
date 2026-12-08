-- 05_meios_pagamento.sql
-- Como os clientes pagam?
-- Aqui não filtro por status do pedido: olho todos os pagamentos
-- registrados, inclusive de pedidos cancelados. A ideia é ver o
-- comportamento de pagamento, não a receita.
-- Parcelas médias só fazem sentido para cartão de crédito; nos outros
-- meios o valor é sempre 1.

SELECT
    payment_type AS meio_pagamento,
    COUNT(*) AS pagamentos,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM order_payments), 1) AS participacao_pct,
    ROUND(SUM(payment_value), 2) AS valor_total_brl,
    ROUND(AVG(payment_value), 2) AS valor_medio_brl,
    ROUND(AVG(payment_installments), 1) AS parcelas_medias
FROM order_payments
GROUP BY 1
ORDER BY pagamentos DESC;
