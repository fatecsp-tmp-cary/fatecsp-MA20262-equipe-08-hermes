# Hermes · Varejo | Etapa III · Power Pivot

Abra [Hermes_03_PowerPivot.xlsx](Hermes_03_PowerPivot.xlsx). As consultas leem as tabelas salvas de [Hermes_02_PowerQuery.xlsx](../02-powerquery/Hermes_02_PowerQuery.xlsx). Em outro computador, ajuste `pArquivoEtapa2` no Editor do Power Query e atualize a pasta de trabalho. As expressões individuais do Power Query estão em [scripts_m/](scripts_m/).

| Lado 1 | Lado N | Coluna |
| --- | --- | --- |
| Calendario | D_pedidos | data_compra |
| D_clientes | D_pedidos | id_cliente |
| D_pedidos | F_vendas | id_pedido |
| D_categorias | F_vendas | id_produto |
| D_pedidos | D_pagamentos | id_pedido |

`F_vendas` guarda uma linha por pedido e item. `D_pagamentos` guarda uma linha por pedido e pagamento. Categoria filtra apenas os itens. Data, status e localidade podem filtrar as duas tabelas de transações pelo pedido. A cidade é analisada com a UF para distinguir nomes iguais.

[Teste as medidas DAX](dax/medidas_preliminares.dax) na tabela dinâmica e confronte os resultados com as seguintes referências do SQLite.

| Recorte | Valor em produtos | Pedidos com itens |
| --- | ---: | ---: |
| Todos os status | R$ 13.591.643,70 | 98.666 |
| Entregue | R$ 13.221.498,11 | 96.478 |
| São Paulo (UF) | R$ 5.202.955,05 | 41.375 |
| Beleza e saúde, todas as UFs | R$ 1.258.681,34 | 8.836 |

O ticket médio geral é R$ 137,75. A aba **Validacao** executa os quatro recortes no modelo de dados com fórmulas de cubo. Os resultados nativos coincidiram com o SQLite e estão em [Validacao.csv](evidencias/Validacao.csv). Veja o [diagrama e grãos](docs/modelo_relacional.md) e as exportações nativas das abas [Validacao](evidencias/validacao.png) e [Conferencia](evidencias/conferencia.png).

Referência externa: Guia Prático da Etapa III, pp. 13–36.

A aba **Conferencia** contém uma tabela dinâmica sem filtros com 11 medidas explícitas. Os três controles de integridade retornaram zero no Excel. O calendário contínuo tem 774 datas e se relaciona com os pedidos pela data da compra. A tabela `Calendario` está marcada no Power Pivot como tabela de datas pela coluna `data_compra`. Consulte a [exibição do diagrama](evidencias/diagrama.png), as [relações ativas](evidencias/gerenciar_relacoes.png) e as [medidas do modelo](evidencias/gerenciar_medidas.png).
