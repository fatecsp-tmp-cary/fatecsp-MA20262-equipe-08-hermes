# Hermes · Varejo | Modelo relacional SQLite

![Diagrama entidade-relacionamento](diagrama_er.png)


```mermaid
erDiagram
    CLIENTE ||--o{ PEDIDO : identifica
    PEDIDO ||--o{ ITEM_PEDIDO : contem
    PRODUTO ||--o{ ITEM_PEDIDO : descreve
    PEDIDO ||--o{ PAGAMENTO : recebe
```

| Tabela | Chave primária | Chaves estrangeiras |
| --- | --- | --- |
| cliente | id_cliente | |
| pedido | id_pedido | id_cliente |
| produto | id_produto | |
| item_pedido | id_pedido, id_item | id_pedido, id_produto |
| pagamento | id_pedido, id_pagamento | id_pedido |

As views `pbi_*` fornecem pedidos com localidade, itens, pagamentos, produtos e calendário da compra. Consulte [DDL](../hermes_ddl.sql), [views](../hermes_views.sql), [consultas analíticas](../hermes_consultas.sql) e [batimento](../hermes_conferencia.sql). A tabela `carga` guarda o SHA-256 da origem e os totais esperados.
