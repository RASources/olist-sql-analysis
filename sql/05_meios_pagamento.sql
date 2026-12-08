-- 05_meios_pagamento.sql
-- Pergunta: como os clientes pagam?
-- Mede: número de pagamentos, participação no total, valor total, valor médio
-- e parcelamento médio por meio de pagamento.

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
