PRAGMA integrity_check;
PRAGMA foreign_key_check;

WITH vendas AS (
    SELECT count(*) AS itens, count(DISTINCT id_pedido) AS pedidos,
           sum(valor_centavos) AS valor, sum(frete_centavos) AS frete
    FROM pbi_vendas JOIN pbi_pedidos USING (id_pedido) JOIN pbi_produtos USING (id_produto)
), pagamentos AS (
    SELECT count(*) AS registros, sum(valor_pago_centavos) AS valor
    FROM pbi_pagamentos JOIN pbi_pedidos USING (id_pedido)
), conferencia(metrica, fonte, banco) AS (
    SELECT 'itens', c.itens, v.itens FROM carga c, vendas v
    UNION ALL SELECT 'pedidos_com_itens', c.pedidos_com_itens, v.pedidos FROM carga c, vendas v
    UNION ALL SELECT 'valor_produtos_centavos', c.valor_centavos, v.valor FROM carga c, vendas v
    UNION ALL SELECT 'frete_centavos', c.frete_centavos, v.frete FROM carga c, vendas v
    UNION ALL SELECT 'pagamentos', c.pagamentos, p.registros FROM carga c, pagamentos p
    UNION ALL SELECT 'valor_pago_centavos', c.valor_pago_centavos, p.valor FROM carga c, pagamentos p
)
SELECT *, banco - fonte AS diferenca FROM conferencia;

SELECT min(data_compra) AS inicio, max(data_compra) AS fim, count(*) AS dias,
       CAST(julianday(max(data_compra)) - julianday(min(data_compra)) AS INTEGER) + 1 - count(*) AS dias_faltantes
FROM pbi_calendario;
