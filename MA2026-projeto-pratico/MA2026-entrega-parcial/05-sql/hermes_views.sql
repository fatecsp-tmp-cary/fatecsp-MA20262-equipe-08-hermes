CREATE VIEW pbi_pedidos AS
SELECT p.id_pedido, p.data_compra, p.status_pedido,
       COALESCE(c.uf, 'Sem UF') AS uf, COALESCE(c.cidade, 'Sem cidade') AS cidade,
       CASE
         WHEN c.uf IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'Norte'
         WHEN c.uf IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
         WHEN c.uf IN ('DF','GO','MT','MS') THEN 'Centro-Oeste'
         WHEN c.uf IN ('ES','MG','RJ','SP') THEN 'Sudeste'
         WHEN c.uf IN ('PR','RS','SC') THEN 'Sul'
         ELSE 'Sem região'
       END AS regiao,
       COALESCE(c.uf || ' / ' || c.cidade, 'Sem cidade') AS cidade_uf
FROM pedido p
JOIN cliente c USING (id_cliente);

CREATE VIEW pbi_produtos AS SELECT id_produto, categoria FROM produto;

CREATE VIEW pbi_vendas AS
SELECT id_pedido, id_item, id_produto, valor_centavos, frete_centavos
FROM item_pedido;

CREATE VIEW pbi_pagamentos AS
SELECT id_pedido, id_pagamento, forma_pagamento, parcelas, valor_pago_centavos
FROM pagamento;

CREATE VIEW pbi_calendario AS
WITH RECURSIVE dias(dia, fim) AS (
    SELECT min(data_compra), max(data_compra) FROM pedido
    UNION ALL
    SELECT date(dia, '+1 day'), fim FROM dias WHERE dia < fim
)
SELECT dia AS data_compra, CAST(strftime('%Y', dia) AS INTEGER) AS ano,
       strftime('%Y-%m', dia) AS ano_mes
FROM dias WHERE dia IS NOT NULL;

CREATE VIEW resumo_uf_categoria AS
SELECT ped.uf, prod.categoria, ped.status_pedido, count(*) AS itens,
       count(DISTINCT v.id_pedido) AS pedidos,
       sum(v.valor_centavos) AS valor_centavos
FROM pbi_vendas v JOIN pbi_pedidos ped USING (id_pedido)
JOIN pbi_produtos prod USING (id_produto)
GROUP BY ped.uf, prod.categoria, ped.status_pedido;
