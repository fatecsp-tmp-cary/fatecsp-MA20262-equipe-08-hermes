# Etapa II · Power Query

Abra [Hermes_02_PowerQuery.xlsx](Hermes_02_PowerQuery.xlsx). Em **Dados > Consultas e Conexões > Editar**, ajuste o parâmetro de texto `pPastaDados` para o caminho absoluto de `../01-excel/Dados`, com barra ao final. Use **Dados > Atualizar Tudo**. Confira **Conferencia** e **Rejeitados** e salve o resultado para as etapas III e IV.

[Consultas.m](Consultas.m) é a versão legível das consultas M embutidas. Os valores decimais de origem usam ponto e são convertidos com localidade `en-US`. Compras e aprovações usam o tipo data. Cidades são padronizadas, CEPs ficam como texto de cinco posições e categorias ausentes recebem `Sem categoria`. As fontes já estão no formato longo. Cada chave repetida ou linha com campo obrigatório inválido fica na lista de rejeitados com o arquivo, a linha e o motivo.

| Tabela | Grão | Linhas esperadas |
| --- | --- | ---: |
| F_vendas | Pedido e sequência do item | 112.650 |
| D_pagamentos | Pedido e sequência do pagamento | 103.886 |
| D_pedidos | Pedido | 99.441 |
| D_clientes | Cliente cadastrado no pedido | 99.441 |
| D_categorias | Produto | 32.951 |
| Rejeitados | Ocorrência na origem | 0 |

Os itens somam R$ 13.591.643,70 em produtos e R$ 2.251.909,54 em frete. Os pagamentos somam R$ 16.008.872,12 no recorte completo da tabela de pagamentos. As sete conexões foram atualizadas pelo mecanismo do Power Query no Excel Desktop. A conferência reproduziu todas as contagens e valores acima, com zero rejeições.

[Guia individual da Etapa II, pp. 4–6 e 31–36](../04-documentacao/guias/FatecSP_MA_Guia_Etapa2_PowerQuery_CafeData.pdf#page=4)

As expressões por consulta estão em [scripts_m/](scripts_m/). As funções auxiliares e dependências estão no módulo completo `Consultas.m`. A [fato tratada](dados_limpos/F_vendas.csv) e a [conferência](evidencias/Conferencia.csv) foram exportadas das tabelas salvas no XLSX.
