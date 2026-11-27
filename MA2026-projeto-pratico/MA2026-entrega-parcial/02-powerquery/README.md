# Etapa II · Power Query

Abra [Versao1_PowerQuery.xlsx](Versao1_PowerQuery.xlsx). Em **Configuracao**, B2 resolve a pasta `../01-excel/Dados` pela localização da pasta de trabalho. Altere B2 se os cinco arquivos de origem estiverem em outro local. Use **Dados > Atualizar Tudo**, confira as abas **Conferencia** e **Rejeitados** e salve a pasta de trabalho antes de carregar o SQLite.

[Consultas.m](Consultas.m) é a versão legível das consultas M embutidas. Os valores decimais de origem usam ponto e são convertidos com localidade `en-US`. Compras e aprovações usam o tipo data. Cidades são padronizadas, CEPs ficam como texto de cinco posições e categorias ausentes recebem `Sem categoria`. As fontes já estão no formato longo. Cada chave repetida ou linha com campo obrigatório inválido fica na lista de rejeitados com o arquivo, a linha e o motivo.

| Tabela | Grão | Linhas esperadas |
| --- | --- | ---: |
| F_vendas | Pedido e sequência do item | 112.650 |
| D_pagamentos | Pedido e sequência do pagamento | 103.886 |
| D_pedidos | Pedido | 99.441 |
| D_clientes | Cliente cadastrado no pedido | 99.441 |
| D_categorias | Produto | 32.951 |
| Rejeitados | Ocorrência na origem | 0 |

Os itens somam R$ 13.591.643,70 em produtos e R$ 2.251.909,54 em frete. Os pagamentos somam R$ 16.008.872,12 no recorte completo da tabela de pagamentos. As tabelas salvas foram materializadas a partir dos cinco XLSX e conferidas em SQLite. O Excel Desktop abriu a planilha corrigida sem reparo. A execução nativa do M em **Atualizar Tudo** ainda precisa ser conferida.

Referência de entrega e validação: Guia II, pp. 4–6 e 31–36.

As expressões por consulta estão em [scripts_m/](scripts_m/). As funções auxiliares e dependências estão no módulo completo `Consultas.m`. A [fato tratada](dados_limpos/F_vendas.csv) e a [conferência](evidencias/Conferencia.csv) foram exportadas das tabelas salvas no XLSX.
