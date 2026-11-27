-- Execute com o sqlite3 a partir de 05-sql, após hermes_ddl.sql.
.bail on
PRAGMA foreign_keys = ON;
BEGIN IMMEDIATE;
.import --csv --schema temp csv/cliente.csv stg_cliente
.import --csv --schema temp csv/pedido.csv stg_pedido
.import --csv --schema temp csv/produto.csv stg_produto
.import --csv --schema temp csv/item_pedido.csv stg_item_pedido
.import --csv --schema temp csv/pagamento.csv stg_pagamento
.import --csv --schema temp csv/carga.csv stg_carga

INSERT INTO cliente (id_cliente, cep, cidade, uf)
SELECT id_cliente, NULLIF(cep, ''), NULLIF(cidade, ''), NULLIF(uf, '') FROM temp.stg_cliente;

INSERT INTO pedido (id_pedido, id_cliente, status_pedido, data_compra, data_aprovacao)
SELECT id_pedido, id_cliente, status_pedido, data_compra, NULLIF(data_aprovacao, '')
FROM temp.stg_pedido;

INSERT INTO produto (id_produto, categoria)
SELECT id_produto, categoria FROM temp.stg_produto;

INSERT INTO item_pedido (id_pedido, id_item, id_produto, id_vendedor, valor_centavos, frete_centavos, linha_origem)
SELECT id_pedido, id_item, id_produto, NULLIF(id_vendedor, ''), valor_centavos, frete_centavos, linha_origem
FROM temp.stg_item_pedido;

INSERT INTO pagamento (id_pedido, id_pagamento, forma_pagamento, parcelas, valor_pago_centavos, linha_origem)
SELECT id_pedido, id_pagamento, forma_pagamento, NULLIF(parcelas, ''), valor_pago_centavos, linha_origem
FROM temp.stg_pagamento;

INSERT INTO carga (fonte_sha256, itens, valor_centavos, frete_centavos, pedidos_com_itens, pagamentos, valor_pago_centavos)
SELECT fonte_sha256, itens, valor_centavos, frete_centavos, pedidos_com_itens, pagamentos, valor_pago_centavos
FROM temp.stg_carga;

DROP TABLE temp.stg_cliente;
DROP TABLE temp.stg_pedido;
DROP TABLE temp.stg_produto;
DROP TABLE temp.stg_item_pedido;
DROP TABLE temp.stg_pagamento;
DROP TABLE temp.stg_carga;
COMMIT;
