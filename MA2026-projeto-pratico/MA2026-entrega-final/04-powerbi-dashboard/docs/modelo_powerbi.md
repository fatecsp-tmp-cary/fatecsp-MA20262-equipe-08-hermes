# Modelo do Power BI

As cinco consultas importam views da Etapa IV por uma conexão ODBC. O [README](../README.md) documenta a configuração do banco na cópia local. Os valores monetários entram em centavos inteiros e as medidas convertem para reais.

```mermaid
erDiagram
    Calendario ||--o{ Pedidos : data_compra
    Pedidos ||--o{ Vendas : id_pedido
    Produtos ||--o{ Vendas : id_produto
    Pedidos ||--o{ Pagamentos : id_pedido
```

| Tabela | View | Grão |
| --- | --- | --- |
| Calendario | pbi_calendario | Data da compra |
| Pedidos | pbi_pedidos | Pedido, com status e localização |
| Produtos | pbi_produtos | Produto, com categoria |
| Vendas | pbi_vendas | Pedido e sequência do item |
| Pagamentos | pbi_pagamentos | Pedido e sequência do pagamento |

A filtragem parte do lado 1 das relações. Categoria filtra a fato de itens. A análise de pagamentos usa dimensões de pedido, data e localidade. Os filtros de UF, status, mês, categoria, região e cidade sincronizam as páginas que contêm o respectivo campo. A página de conferência fica fora desses grupos.

[Medidas finais](../dax/medidas_finais.dax) · [Consultas de validação](../evidencias/validacao.dax)

![Relacionamentos do modelo](diagrama_modelo.png)
