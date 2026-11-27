-- Q1. Regiões e UFs com maior valor em produtos.
SELECT p.regiao, p.uf, count(DISTINCT v.id_pedido) AS pedidos,
       count(*) AS itens, sum(v.valor_centavos) / 100.0 AS valor
FROM pbi_pedidos p JOIN pbi_vendas v USING (id_pedido)
GROUP BY p.regiao, p.uf ORDER BY valor DESC, p.uf;

-- Q2. Cidades com maior valor em produtos, identificadas pelo par UF e cidade.
SELECT p.uf, p.cidade, count(DISTINCT v.id_pedido) AS pedidos,
       sum(v.valor_centavos) / 100.0 AS valor
FROM pbi_pedidos p JOIN pbi_vendas v USING (id_pedido)
GROUP BY p.uf, p.cidade ORDER BY valor DESC, p.uf, p.cidade LIMIT 20;

-- Q3. Valor em produtos e pedidos por UF e categoria.
SELECT p.uf, pr.categoria, count(*) AS itens,
       count(DISTINCT v.id_pedido) AS pedidos, sum(v.valor_centavos) / 100.0 AS valor
FROM pbi_vendas v JOIN pbi_pedidos p USING (id_pedido)
JOIN pbi_produtos pr USING (id_produto)
GROUP BY p.uf, pr.categoria ORDER BY valor DESC, p.uf, pr.categoria;

-- Q4. Frequência e valor por meio de pagamento. Um pedido pode usar vários meios.
SELECT forma_pagamento, count(*) AS pagamentos, count(DISTINCT id_pedido) AS pedidos,
       sum(valor_pago_centavos) / 100.0 AS valor_pago
FROM pagamento GROUP BY forma_pagamento ORDER BY valor_pago DESC, forma_pagamento;

-- Q5. Quantidade de itens e valor por status, inclusive cancelados com itens.
SELECT p.status_pedido, count(DISTINCT v.id_pedido) AS pedidos, count(*) AS itens,
       sum(v.valor_centavos) / 100.0 AS valor
FROM pbi_pedidos p JOIN pbi_vendas v USING (id_pedido)
GROUP BY p.status_pedido ORDER BY valor DESC, p.status_pedido;
