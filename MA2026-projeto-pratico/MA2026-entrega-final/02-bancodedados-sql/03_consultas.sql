-- Quais regiões e UFs concentram maior valor na base?
SELECT p.regiao, p.uf, count(DISTINCT v.id_pedido) AS pedidos,
       count(*) AS registros, sum(v.valor_centavos) / 100.0 AS valor
FROM pbi_pedidos p JOIN pbi_vendas v USING (id_pedido)
GROUP BY p.regiao, p.uf ORDER BY valor DESC, p.uf;

-- Quais cidades concentram maior valor?
SELECT p.uf, p.cidade, count(DISTINCT v.id_pedido) AS pedidos,
       sum(v.valor_centavos) / 100.0 AS valor
FROM pbi_pedidos p JOIN pbi_vendas v USING (id_pedido)
GROUP BY p.uf, p.cidade ORDER BY valor DESC, p.uf, p.cidade LIMIT 20;

-- Onde cada categoria tem maior valor?
SELECT uf, categoria, registros, pedidos, valor_centavos / 100.0 AS valor
FROM resumo_uf_categoria ORDER BY valor DESC, uf, categoria;

-- Meio único gravado na consulta. Valor dos registros de venda agrupados por meio.
SELECT p.pagamento, count(DISTINCT v.id_pedido) AS pedidos,
       sum(v.valor_centavos) / 100.0 AS valor_vendas
FROM pbi_pedidos p JOIN pbi_vendas v USING (id_pedido)
GROUP BY p.pagamento ORDER BY pedidos DESC, p.pagamento;
