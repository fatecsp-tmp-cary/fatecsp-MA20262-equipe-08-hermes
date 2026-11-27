# Etapa III · Power Pivot

Use as tabelas de [Versao1_PowerQuery.xlsx](../02-powerquery/Versao1_PowerQuery.xlsx) como entrada do modelo. [Modelo.m](Modelo.m) define as consultas de entrada e o calendário. Configure o intervalo nomeado `ArquivoEtapa2` com o caminho da pasta de trabalho da Etapa II e carregue as tabelas como conexão no Modelo de Dados. Mantenha os filtros unidirecionais do lado 1 para o lado N. O calendário contínuo usa a data da compra e deve ser marcado como tabela de datas.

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

O ticket médio geral é R$ 137,75. Para conferir, mostre Valor dos produtos e Pedidos com itens na tabela dinâmica e aplique filtros de UF, categoria e status. O arquivo `Versao2_PowerPivot.xlsx` ainda contém o modelo anterior. A migração das relações e medidas e a execução no Excel permanecem pendentes.

Referência de modelagem e validação: Guia III, pp. 13–19 e 20–32.

Crie a aba **Conferencia** com uma tabela dinâmica sem filtros. Inclua as três medidas `Conf` de [dax/medidas_preliminares.dax](dax/medidas_preliminares.dax), que devem resultar em zero, e confira os indicadores gerais da tabela acima. O teste equivalente no SQLite retornou zero para as três relações.
