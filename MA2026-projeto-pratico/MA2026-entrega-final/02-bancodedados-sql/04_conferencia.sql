PRAGMA integrity_check;
PRAGMA foreign_key_check;

SELECT 'registros' AS metrica, c.linhas_vendas AS fonte, count(*) AS banco,
       count(*) - c.linhas_vendas AS diferenca FROM carga c CROSS JOIN pbi_vendas
UNION ALL
SELECT 'valor_centavos', c.valor_centavos, sum(v.valor_centavos),
       sum(v.valor_centavos) - c.valor_centavos FROM carga c CROSS JOIN pbi_vendas v
UNION ALL
SELECT 'pedidos', c.pedidos_vendas, count(DISTINCT v.id_pedido),
       count(DISTINCT v.id_pedido) - c.pedidos_vendas FROM carga c CROSS JOIN pbi_vendas v;

SELECT count(*) AS registros_sem_data
FROM pbi_vendas v JOIN pbi_pedidos p USING (id_pedido)
WHERE p.data_aprovacao IS NULL;
