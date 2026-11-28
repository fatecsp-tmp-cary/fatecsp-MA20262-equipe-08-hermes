# Modelo relacional do Power Pivot

A [Etapa II](../../02-powerquery/README.md) fornece as cinco tabelas tratadas. O calendário contém todos os dias entre a menor e a maior data de compra.

```mermaid
erDiagram
    Calendario ||--o{ D_pedidos : data_compra
    D_clientes ||--o{ D_pedidos : id_cliente
    D_pedidos ||--o{ F_vendas : id_pedido
    D_categorias ||--o{ F_vendas : id_produto
    D_pedidos ||--o{ D_pagamentos : id_pedido
```

| Tabela | Chave no grão | Linhas |
| --- | --- | ---: |
| Calendario | Data de compra | 774 |
| D_clientes | ID do cliente | 99.441 |
| D_pedidos | ID do pedido | 99.441 |
| D_categorias | ID do produto | 32.951 |
| F_vendas | Pedido e sequência do item | 112.650 |
| D_pagamentos | Pedido e sequência do pagamento | 103.886 |

Data, UF e status filtram as duas tabelas de transações. Categoria filtra os itens. O ticket é o valor dos produtos dividido pela contagem distinta de pedidos com itens no recorte. As [medidas explícitas](../dax/medidas_preliminares.dax) incluem três verificações de integridade.

![Relações e cardinalidades](diagrama_modelo.png)
